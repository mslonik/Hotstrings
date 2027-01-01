#Requires AutoHotkey v2.0
#Include TestCommon.ahk
#Include ..\lib\ClipboardPicture.ahk
/*
	Purpose:	Pictures in the clipboard. Independent source: the pictures are drawn here pixel by pixel, and the clipboard is read again as another program does it.
	Notes:	The test has its own clipboard (window station), the one of the user is not touched.
*/
global T_Folder := A_Temp "\hotstrings_test_picture_" ProcessExist()
OnExit((*) => DirExist(T_Folder) ? DirDelete(T_Folder, true) : 0)
DirCreate(T_Folder)
T_RunAll()

T_OwnClipboard()
{
	static Station := 0
	if (!Station)
		Station := DllCall("CreateWindowStationW", "Ptr", 0, "UInt", 0, "UInt", 0x10000000, "Ptr", 0, "Ptr"), T_Equal(Station != 0 and DllCall("SetProcessWindowStation", "Ptr", Station), 1, "own clipboard")
}

T_Draw(Name, Pixels, Width, Type := "png")	;Pixels: ARGB, row by row
{
	local Input := Buffer(24, 0), Token := 0, Picture := 0, Encoder := Buffer(16), i, Colour, File := T_Folder "\" Name "." Type
	DllCall("LoadLibraryW", "Str", "gdiplus"), NumPut("UInt", 1, Input), DllCall("gdiplus\GdiplusStartup", "Ptr*", &Token, "Ptr", Input, "Ptr", 0)
	DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", Width, "Int", Pixels.Length // Width, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", &Picture)	;32 bits ARGB
	for i, Colour in Pixels
		DllCall("gdiplus\GdipBitmapSetPixel", "Ptr", Picture, "Int", Mod(i - 1, Width), "Int", (i - 1) // Width, "UInt", Colour)
	DllCall("ole32\CLSIDFromString", "WStr", Type = "png" ? "{557CF406-1A04-11D3-9A73-0000F81EF32E}" : Type = "bmp" ? "{557CF400-1A04-11D3-9A73-0000F81EF32E}" : "{557CF402-1A04-11D3-9A73-0000F81EF32E}", "Ptr", Encoder)
	T_Equal(DllCall("gdiplus\GdipSaveImageToFile", "Ptr", Picture, "WStr", File, "Ptr", Encoder, "Ptr", 0), 0, "test picture " Type), DllCall("gdiplus\GdipDisposeImage", "Ptr", Picture), DllCall("gdiplus\GdiplusShutdown", "Ptr", Token)
	return File
}

T_Pasted()	;what another program gets: "width x height: colours, row by row"
{
	local Handle, Out, W, H, dc, x, y, Info := Buffer(32, 0), c
	T_Equal(DllCall("OpenClipboard", "Ptr", 0), 1, "clipboard can be opened"), Handle := DllCall("GetClipboardData", "UInt", 2, "Ptr")	;CF_BITMAP is made by Windows from CF_DIB
	T_Equal(Handle != 0, 1, "there is a picture"), DllCall("GetObjectW", "Ptr", Handle, "Int", 32, "Ptr", Info), W := NumGet(Info, 4, "Int"), H := NumGet(Info, 8, "Int"), Out := W "x" H ":"
	dc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr"), DllCall("SelectObject", "Ptr", dc, "Ptr", Handle)
	loop Min(H, 4)
	{
		y := A_Index - 1
		loop Min(W, 4)
			c := DllCall("GetPixel", "Ptr", dc, "Int", A_Index - 1, "Int", y, "UInt"), Out .= Format(" {:02X}{:02X}{:02X}", c & 255, c >> 8 & 255, c >> 16 & 255)
	}
	DllCall("DeleteDC", "Ptr", dc), DllCall("CloseClipboard")
	return Out
}

T_PngInClipboard()	;size of the format PNG, and whether it begins as a .png file
{
	local h, Size := 0, IsPng := 0
	DllCall("OpenClipboard", "Ptr", 0)
	if (h := DllCall("GetClipboardData", "UInt", DllCall("RegisterClipboardFormatW", "Str", "PNG", "UInt"), "Ptr"))
		Size := DllCall("GlobalSize", "Ptr", h, "UPtr"), IsPng := NumGet(DllCall("GlobalLock", "Ptr", h, "Ptr"), 0, "UInt") = 0x474E5089, DllCall("GlobalUnlock", "Ptr", h)
	DllCall("CloseClipboard")
	return Size > 50 and IsPng
}

Test_PictureCanBePasted()
{
	T_OwnClipboard(), T_Equal(T_ClipboardPicture.Copy(T_Draw("colours", [0xFFFF0000, 0xFF00FF00, 0xFF0000FF, 0xFF102030, 0xFFFFFFFF, 0xFF000000], 3)), "")
	T_Equal(T_Pasted(), "3x2: FF0000 00FF00 0000FF 102030 FFFFFF 000000"), T_Equal(T_PngInClipboard(), 1)
}

Test_TransparentPlacesAreWhite()
{
	T_OwnClipboard(), T_Equal(T_ClipboardPicture.Copy(T_Draw("transparent", [0x00000000, 0xFF0000FF], 2)), ""), T_Equal(T_Pasted(), "2x1: FFFFFF 0000FF"), T_Equal(T_PngInClipboard(), 1, "transparency is kept in the second format")
}

Test_OtherTypes()
{
	local Type
	T_OwnClipboard()
	for Type in ["bmp", "gif"]
		T_Equal(T_ClipboardPicture.Copy(T_Draw("other", [0xFF000000, 0xFFFFFFFF], 2, Type)), "", Type), T_Equal(T_Pasted(), "2x1: 000000 FFFFFF", Type)
}

Test_LargePictureAndPolishName()
{
	local Pixels := [], Start
	T_OwnClipboard()
	loop 300 * 200
		Pixels.Push(0xFF336699)
	Start := A_TickCount, T_Equal(T_ClipboardPicture.Copy(T_Draw("zażółć gęślą jaźń", Pixels, 300)), ""), T_Equal(T_Pasted(), "300x200:" StrReplace(Format("{:16}", ""), " ", " 336699"))
}

Test_OldContentIsReplaced()
{
	T_OwnClipboard(), A_Clipboard := "old text", T_Equal(A_Clipboard, "old text"), T_ClipboardPicture.Copy(T_Draw("one", [0xFF000000], 1)), T_Equal(A_Clipboard, "", "no text any more")
}

Test_Problems()
{
	local File := T_Folder "\text.png"
	T_OwnClipboard(), A_Clipboard := "keep", FileAppend("this is not a picture", File)
	T_Equal(T_ClipboardPicture.Copy(T_Folder "\nothing.png"), "missing"), T_Equal(T_ClipboardPicture.Copy(File), "unreadable"), T_Equal(A_Clipboard, "keep", "the clipboard is not changed")
}
