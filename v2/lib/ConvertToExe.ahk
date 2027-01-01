/*
	ConvertToExe 1.0.0
	Purpose:	Position "Convert to executable (.exe)" of a menu: makes an .exe file (64-bit, not compressed) out of the running script, next to it. It works also on computers without AutoHotkey.
	How to use:	MyMenu.Add("Convert to executable (.exe)", (*) => T_ConvertToExe.Start())
			if (A_IsCompiled)	;it is an .exe file already
				MyMenu.Disable("Convert to executable (.exe)")
	Parameters:	Start(Say, Options). Say(Text, Kind): displays messages and returns the answer, by default message boxes; Kind: Question, Progress, Information, Problem.
			Options: {Icon: "ddores.dll", IconNumber: 26, Note: "text at the end", Translate: function}. An icon from a library of Windows is read at the moment of conversion, so it does not have to be distributed.
	Notes:	The compiler writes to the temporary folder, and this program moves the file to its place: Windows may protect the folder from unknown programs (Controlled folder access).
			This file belongs to the repository Hotstrings (v2\lib), ShiftFunctions and KeyboardAndMouseStats have copies. Save it as UTF-8 with BOM.
	License:	MIT
*/
#Requires AutoHotkey v2.0

class T_ConvertToExe
{
	static Version := "1.0.0", IsRunning := false, TimeLimit := 90	;s

	static Start(Say := "", Options := {})
	{
		local T := Options.HasProp("Translate") ? Options.Translate : (Text) => Text, Exe := RegExReplace(A_ScriptFullPath, "\.[^.\\]+$") ".exe", Problem := ""
		if (!Say)
			Say := ObjBindMethod(this, "Say")
		if (this.IsRunning or A_IsCompiled)
			return
		if (this.Compiler() = "")
			return Say(T("The compiler Ahk2Exe is not installed.") "`n`n" T("Open AutoHotkey Dash from the Start menu, choose Compile and agree to download it. Then try again."), "Problem")
		if (Say(T("An executable file will be created (64-bit). It works also on computers without AutoHotkey.") "`n`n" Exe (FileExist(Exe) ? "`n" T("The present file will be replaced.") : "") "`n`n" T("It takes several seconds. Antivirus programs sometimes take such files for a virus by mistake.") "`n`n" T("Do you want to continue?"), "Question") != "Yes")
			return
		this.IsRunning := true, Say(T("The executable file is being created…"), "Progress")
		try
			Problem := this.Convert(A_ScriptFullPath, Exe, Options)
		catch as ConversionError	;a name which is not used as a global variable by any of the programs, otherwise #Warn would display a message
			Problem := ConversionError.Message
		this.IsRunning := false
		if (Problem = "")
			Say(T("The executable file has been created:") "`n`n" Exe (Options.HasProp("Note") ? "`n`n" Options.Note : ""), "Information")
		else
			Say(T("The executable file could not be created.") "`n`n" Problem, "Problem")
	}

	static Say(Text, Kind)
	{
		if (Kind = "Progress")
			return TrayTip(Text, A_ScriptName, "Iconi")
		return MsgBox(Text, A_ScriptName, Kind = "Question" ? "YesNo Icon?" : Kind = "Problem" ? "Iconx" : "Iconi")
	}

	static Compiler(Ahk := A_AhkPath, IsRegistry := true)	;path of Ahk2Exe.exe, "" if it is not installed
	{
		local Dir := RegExReplace(Ahk, "\\[^\\]+$"), Path := "", Key := "", Dirs := [RegExReplace(Dir, "\\[^\\]+$"), Dir]
		if (IsRegistry)
			for Key in ["HKLM", "HKCU"]
				Dirs.Push(RegRead(Key "\SOFTWARE\AutoHotkey", "InstallDir", ""))
		for Path in Dirs
			if (Path != "" and FileExist(Path "\Compiler\Ahk2Exe.exe"))
				return Path "\Compiler\Ahk2Exe.exe"
		return ""
	}

	static Base(Ahk := A_AhkPath)	;the program which becomes a part of the .exe file
	{
		local Path := RegExReplace(Ahk, "\\[^\\]+$") "\AutoHotkey64.exe"
		return FileExist(Path) ? Path : Ahk
	}

	static Convert(Script, Exe, Options)	;returns "" or a description of the problem
	{
		local Name := A_Temp "\ConvertToExe_" ProcessExist() "_" A_TickCount, Icon := "", Pid := 0, Log := "", M := ""
		if (Options.HasProp("Icon") and this.IconFromDll(Options.Icon, Options.IconNumber, Name ".ico"))
			Icon := ' /icon "' Name '.ico"'
		try
		{
			Run(A_ComSpec ' /c ""' this.Compiler() '" /in "' Script '" /out "' Name '.exe" /base "' this.Base() '"' Icon ' /silent verbose > "' Name '.txt" 2>&1"', RegExReplace(Script, "\\[^\\]+$"), "Hide", &Pid)
			if (ProcessWaitClose(Pid, this.TimeLimit))	;e.g. a warning of AutoHotkey is displayed in an invisible window
			{
				RunWait(A_ComSpec " /c taskkill /F /T /PID " Pid, , "Hide")
				return "The compiler does not answer."
			}
			if (FileExist(Name ".txt"))
				Log := FileRead(Name ".txt", "UTF-8")
			if (!FileExist(Name ".exe"))
				return RegExMatch(Log, "s)Ahk2Exe Error:\s*(.+)", &M) ? RegExReplace(Trim(M[1], "`r`n "), "(\R\s*){2,}", "`n") : Trim(SubStr(Log, -500))
			try
				FileMove(Name ".exe", Exe, 1)
			catch
				return Exe "`n`nThe file cannot be written. Maybe it is running now."
			Sleep(300)	;an antivirus program needs a moment
			return FileExist(Exe) ? "" : Exe "`n`nThe file has disappeared. Probably it was removed by the antivirus program."
		}
		finally
			loop parse, "ico,txt,exe", ","
				try FileDelete(Name "." A_LoopField)
	}

	static IconFromDll(Dll, Number, File)	;saves the group of icons with this number (as in TraySetIcon) as a file .ico
	{
		local h := 0, n := 0, Name := 0, Path := "", Fn := CallbackCreate(OnName, , 4), Group := 0, Out := "", Count := 0, Place := 0, Entry := 0, Data := 0, Size := 0, Parts := []
		for Path in [A_WinDir "\SystemResources\" Dll ".mun", A_WinDir "\System32\" Dll]	;new versions of Windows keep icons in the first one
			if (!Name and FileExist(Path))
			{
				if (h)
					DllCall("FreeLibrary", "Ptr", h)
				n := 0, h := DllCall("LoadLibraryExW", "Str", Path, "Ptr", 0, "UInt", 0x22, "Ptr")	;only as data
				if (h)
					DllCall("EnumResourceNamesW", "Ptr", h, "Ptr", 14, "Ptr", Fn, "Ptr", 0)	;14 = RT_GROUP_ICON
			}
		CallbackFree(Fn)
		if (Name and Group := Resource(Name, 14, &Size))
		{
			Count := NumGet(Group, 4, "UShort"), Place := 6 + 16 * Count
			loop Count
				Entry := Group + 6 + 14 * (A_Index - 1), Data := Resource(NumGet(Entry, 12, "UShort"), 3, &Size), Parts.Push([Entry, Data, Size])	;3 = RT_ICON
			Out := FileOpen(File, "w"), Out.RawWrite(Group, 6)
			for Entry in Parts	;list of icons: the number of the resource is replaced with the place in the file
				Out.RawWrite(Entry[1], 8), Out.WriteUInt(Entry[3]), Out.WriteUInt(Place), Place += Entry[3]
			for Entry in Parts
				Out.RawWrite(Entry[2], Entry[3])
			Out.Close()
		}
		if (h)
			DllCall("FreeLibrary", "Ptr", h)
		return Out != ""

		OnName(Module, Type, ResName, Param)
		{
			if (++n < Number)
				return 1
			if (ResName >> 16 = 0)	;a number, as in all libraries of Windows
				Name := ResName
			return 0
		}
		Resource(Id, Type, &Size)	;address of the data
		{
			local r := DllCall("FindResourceW", "Ptr", h, "Ptr", Id, "Ptr", Type, "Ptr")
			Size := r ? DllCall("SizeofResource", "Ptr", h, "Ptr", r, "UInt") : 0
			return r ? DllCall("LockResource", "Ptr", DllCall("LoadResource", "Ptr", h, "Ptr", r, "Ptr"), "Ptr") : 0
		}
	}
}
