#Requires AutoHotkey v2.0
#Include TestCommon.ahk
#Include ..\lib\ConvertToExe.ahk
/*
	Purpose:	Position "Convert to executable (.exe)" of menus. A small script is really converted and the result is run.
	Notes:	If the compiler (Ahk2Exe) is not installed, conversion is not tested. ShiftFunctions and KeyboardAndMouseStats use copies of the same library: they are compared if the repositories are next to this one.
*/
global T_Folder := A_Temp "\hotstrings test exe ą " ProcessExist(), T_Said := []
OnExit((*) => DirExist(T_Folder) ? DirDelete(T_Folder, true) : 0)
T_RunAll()

T_Script(Text, Name := "My script")	;returns path
{
	DirCreate(T_Folder), FileExist(T_Folder "\" Name ".ahk") ? FileDelete(T_Folder "\" Name ".ahk") : 0
	FileAppend("#Requires AutoHotkey v2.0`n#SingleInstance Off`n#NoTrayIcon`n" Text, T_Folder "\" Name ".ahk", "UTF-8")
	return T_Folder "\" Name ".ahk"
}

T_Files()
{
	local Text := ""
	loop files, T_Folder "\*.*"
		Text .= A_LoopFileName "|"
	return Text
}

T_Say(Text, Kind)	;stands for message boxes
{
	T_Said.Push(Kind ": " Text)
	return "Yes"
}

T_Icons(File)	;number of groups of icons in a file
{
	local n := 0, h := DllCall("LoadLibraryExW", "Str", File, "Ptr", 0, "UInt", 2, "Ptr"), Fn := CallbackCreate((*) => (n++, 1), , 4)
	DllCall("EnumResourceNamesW", "Ptr", h, "Ptr", 14, "Ptr", Fn, "Ptr", 0), DllCall("FreeLibrary", "Ptr", h), CallbackFree(Fn)
	return n
}

Test_CompilerIsFound()
{
	T_Equal(T_ConvertToExe.Compiler("C:\no\such\folder\v2\AutoHotkey64.exe", false), ""), T_Out("      compiler: " T_ConvertToExe.Compiler())
}

Test_BaseFileIs64Bit()	;also if the script is run by another AutoHotkey of the same folder
{
	local Dir := RegExReplace(A_AhkPath, "\\[^\\]+$")
	T_Equal(T_ConvertToExe.Base(Dir "\AutoHotkey32.exe"), Dir "\AutoHotkey64.exe"), T_Equal(T_ConvertToExe.Base(Dir "\AutoHotkey64_UIA.exe"), Dir "\AutoHotkey64.exe")
}

Test_IconFromWindows()	;the same one as TraySetIcon displays; it belongs to Microsoft, so it is not a part of the repository
{
	local File := T_Folder "\x.ico", Pair, W := 0, h := 0
	DirCreate(T_Folder)
	for Pair in [["imageres.dll", 123], ["ddores.dll", 26]]
	{
		T_Equal(T_ConvertToExe.IconFromDll(Pair[1], Pair[2], File), true, Pair[1]), T_Equal(FileGetSize(File) > 1000, 1)
		h := LoadPicture(File, "w32 h32", &W), T_Equal(h != 0 and W = 1, 1, "it is an icon: " Pair[1]), DllCall("DestroyIcon", "Ptr", h), FileDelete(File)
	}
	T_Equal(T_ConvertToExe.IconFromDll("imageres.dll", 99999, File), false), T_Equal(FileExist(File), "")
}

Test_Conversion()
{
	local Script, Exe := T_Folder "\My script.exe", Problem, Start
	if (T_ConvertToExe.Compiler() = "")
		return T_Out("      compiler is not installed, not tested")
	Script := T_Script("FileAppend(`"ok `" A_IsCompiled A_PtrSize, A_ScriptDir `"\result.txt`"), ExitApp(7)"), Start := A_TickCount
	Problem := T_ConvertToExe.Convert(Script, Exe, {Icon: "ddores.dll", IconNumber: 26}), T_Out("      " A_TickCount - Start " ms"), T_Equal(Problem, "")
	T_Equal(RunWait('"' Exe '"'), 7, "the .exe file works"), T_Equal(FileRead(T_Folder "\result.txt"), "ok 18", "64-bit"), T_Equal(T_Icons(Exe) > 0, 1), FileDelete(T_Folder "\result.txt"), T_Equal(T_Files(), "My script.ahk|My script.exe|", "nothing else is left")
	T_Equal(T_ConvertToExe.Convert(Script, Exe, {}), "", "once more: the old file is replaced")
}

Test_ErrorInTheScript()	;reason is told, the old .exe file stays
{
	local Script, Exe := T_Folder "\Bad.exe", Problem
	if (T_ConvertToExe.Compiler() = "")
		return
	Script := T_Script("#Include nothing.ahk", "Bad"), FileAppend("old", Exe), Problem := T_ConvertToExe.Convert(Script, Exe, {})
	T_Equal(InStr(Problem, "nothing.ahk") > 0, 1, Problem), T_Equal(FileRead(Exe), "old"), FileDelete(Exe)
}

Test_FileIsInUse()	;the .exe file is just running
{
	local Exe := T_Folder "\My script.exe", Locked, Problem
	if (T_ConvertToExe.Compiler() = "")
		return
	DirCreate(T_Folder), Locked := FileOpen(Exe, "a-rwd"), Problem := T_ConvertToExe.Convert(T_Script("ExitApp()"), Exe, {}), Locked.Close()
	T_Equal(InStr(Problem, "is running") > 0, 1, Problem)
}

Test_CompilerDoesNotAnswer()	;found with ShiftFunctions: a warning (#Warn) waited for a click in an invisible window
{
	local Exe := T_Folder "\Warning.exe", Problem, Time := T_ConvertToExe.TimeLimit
	if (T_ConvertToExe.Compiler() = "")
		return
	T_ConvertToExe.TimeLimit := 3, Problem := T_ConvertToExe.Convert(T_Script("#Warn`nx := 1`nF() {`nx := 2`nreturn x`n}", "Warning"), Exe, {}), T_ConvertToExe.TimeLimit := Time
	T_Equal(InStr(Problem, "does not answer") > 0, 1, Problem), T_Equal(FileExist(Exe), "")
}

Test_Messages()	;what the user sees
{
	local Old := T_ConvertToExe.GetOwnPropDesc("Convert"), Found := T_ConvertToExe.GetOwnPropDesc("Compiler"), Done := ""
	T_ConvertToExe.DefineProp("Convert", {Call: (This, Script, Exe, *) => (Done .= Exe "|", "")}), T_ConvertToExe.DefineProp("Compiler", {Call: (*) => "C:\x.exe"}), T_Said.Length := 0
	T_ConvertToExe.Start(T_Say, {Note: "Copy the folder abc, too."}), T_Equal(T_Said.Length, 3), T_Equal(InStr(T_Said[1], "Question: ") = 1 and InStr(T_Said[1], "Test_ConvertToExe.exe") > 0, 1, T_Said[1]), T_Equal(InStr(T_Said[2], "Progress: "), 1), T_Equal(InStr(T_Said[3], "Information: ") = 1 and InStr(T_Said[3], "Copy the folder abc, too.") > 0, 1, T_Said[3]), T_Equal(Done, RegExReplace(A_ScriptFullPath, "ahk$", "exe") "|")
	T_Said.Length := 0, Done := "", T_ConvertToExe.Start((Text, Kind) => (T_Say(Text, Kind), "No"), {}), T_Equal(T_Said.Length, 1, "answer No"), T_Equal(Done, "")
	T_ConvertToExe.DefineProp("Convert", {Call: (*) => "reason"}), T_Said.Length := 0, T_ConvertToExe.Start(T_Say, {}), T_Equal(InStr(T_Said[3], "Problem: ") = 1 and InStr(T_Said[3], "reason") > 0, 1)
	T_ConvertToExe.DefineProp("Compiler", {Call: (*) => ""}), T_Said.Length := 0, T_ConvertToExe.Start(T_Say, {}), T_Equal(T_Said.Length, 1), T_Equal(InStr(T_Said[1], "Problem: ") = 1 and InStr(T_Said[1], "AutoHotkey Dash") > 0, 1)
	T_ConvertToExe.DefineProp("Convert", Old), T_ConvertToExe.DefineProp("Compiler", Found)
}

Test_TextsCanBeTranslated()
{
	local Old := T_ConvertToExe.GetOwnPropDesc("Compiler")
	T_ConvertToExe.DefineProp("Compiler", {Call: (*) => ""}), T_Said.Length := 0, T_ConvertToExe.Start(T_Say, {Translate: (Text) => "[" Text "]"}), T_Equal(InStr(T_Said[1], "Problem: ["), 1), T_ConvertToExe.DefineProp("Compiler", Old)
}

Test_CopiesAreTheSame()
{
	local Source := StrReplace(FileRead(A_ScriptDir "\..\lib\ConvertToExe.ahk", "UTF-8"), "`r"), Path, n := 0
	for Path in ["ShiftFunctions\ConvertToExe.ahk", "KeyboardAndMouseStats\Lib\ConvertToExe.ahk"]
		if (FileExist(A_ScriptDir "\..\..\..\" Path))
			n++, T_Equal(StrReplace(FileRead(A_ScriptDir "\..\..\..\" Path, "UTF-8"), "`r") == Source, 1, Path)
	T_Out("      compared copies: " n)
}
