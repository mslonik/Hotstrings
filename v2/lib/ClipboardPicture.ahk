/*
	Purpose:	Copies a picture file to the clipboard, so it can be pasted with Ctrl + V. Used by the output function Picture (P).
	Notes:	Two formats are placed in the clipboard: an ordinary bitmap, which each program understands (transparent places are white), and PNG, which keeps transparency (e.g. Microsoft Office, web browsers).
			GDI+ is a part of Windows, no other library is necessary. It reads .png, .jpg, .bmp, .gif, .tif and .ico.
			Save this file as UTF-8 with BOM.
*/
#Requires AutoHotkey v2.0

class T_ClipboardPicture
{
	static Copy(File)	;returns "" or a description of the problem
	{
		local Data := ""
		if (!FileExist(File))
			return "missing"
		if (!Data := this.Read(File))
			return "unreadable"
		return this.Put(Data) ? "" : "clipboard"
	}

	static Read(File)	;{Dib, Png}: buffers in the formats of the clipboard; "" if it is not a picture
	{
		local Input := Buffer(24, 0), Token := 0, Picture := 0, Handle := 0, Info := Buffer(104, 0), Result := "", Size := 0, Dib := "", Png := ""
		DllCall("LoadLibraryW", "Str", "gdiplus"), NumPut("UInt", 1, Input)
		if (DllCall("gdiplus\GdiplusStartup", "Ptr*", &Token, "Ptr", Input, "Ptr", 0))
			return ""
		if (!DllCall("gdiplus\GdipCreateBitmapFromFile", "WStr", File, "Ptr*", &Picture) and !DllCall("gdiplus\GdipCreateHBITMAPFromBitmap", "Ptr", Picture, "Ptr*", &Handle, "UInt", 0xFFFFFFFF))	;white instead of transparent
		{
			DllCall("GetObjectW", "Ptr", Handle, "Int", 104, "Ptr", Info)	;DIBSECTION: bits at 24, BITMAPINFOHEADER at 32 (its size of bits at 52)
			if (Size := NumGet(Info, 52, "UInt"))
			{
				Dib := Buffer(40 + Size), Png := this.Encode(Picture)
				DllCall("RtlMoveMemory", "Ptr", Dib, "Ptr", Info.Ptr + 32, "UPtr", 40), DllCall("RtlMoveMemory", "Ptr", Dib.Ptr + 40, "Ptr", NumGet(Info, 24, "Ptr"), "UPtr", Size)
				NumPut("UInt", 0, Dib, 16), Result := {Dib: Dib, Png: Png}	;BI_RGB
			}
			DllCall("DeleteObject", "Ptr", Handle)
		}
		if (Picture)
			DllCall("gdiplus\GdipDisposeImage", "Ptr", Picture)
		DllCall("gdiplus\GdiplusShutdown", "Ptr", Token)
		return Result
	}

	static Encode(Picture)	;as a .png file in memory, "" if it is not possible
	{
		local Encoder := Buffer(16), Stream := 0, Memory := 0, Size := 0, Out := ""
		DllCall("ole32\CLSIDFromString", "WStr", "{557CF406-1A04-11D3-9A73-0000F81EF32E}", "Ptr", Encoder), DllCall("ole32\CreateStreamOnHGlobal", "Ptr", 0, "Int", true, "Ptr*", &Stream)
		if (!DllCall("gdiplus\GdipSaveImageToStream", "Ptr", Picture, "Ptr", Stream, "Ptr", Encoder, "Ptr", 0))
		{
			DllCall("ole32\GetHGlobalFromStream", "Ptr", Stream, "Ptr*", &Memory), ComCall(5, Stream, "Int64", 0, "UInt", 1, "Int64*", &Size)	;Seek: present position = size
			Out := Buffer(Size), DllCall("RtlMoveMemory", "Ptr", Out, "Ptr", DllCall("GlobalLock", "Ptr", Memory, "Ptr"), "UPtr", Size), DllCall("GlobalUnlock", "Ptr", Memory)
		}
		ObjRelease(Stream)
		return Out
	}

	static Put(Data)	;returns false if another program keeps the clipboard open
	{
		loop 20
		{
			if (DllCall("OpenClipboard", "Ptr", A_ScriptHwnd))
			{
				DllCall("EmptyClipboard"), this.Set(8, Data.Dib)	;CF_DIB
				if (Data.Png)
					this.Set(DllCall("RegisterClipboardFormatW", "Str", "PNG", "UInt"), Data.Png)
				DllCall("CloseClipboard")
				return true
			}
			Sleep(25)
		}
		return false
	}

	static Set(Format, Data)
	{
		local Memory := DllCall("GlobalAlloc", "UInt", 2, "UPtr", Data.Size, "Ptr")
		DllCall("RtlMoveMemory", "Ptr", DllCall("GlobalLock", "Ptr", Memory, "Ptr"), "Ptr", Data, "UPtr", Data.Size), DllCall("GlobalUnlock", "Ptr", Memory)
		DllCall("SetClipboardData", "UInt", Format, "Ptr", Memory)	;the memory belongs to Windows now
	}
}
