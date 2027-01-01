#Requires AutoHotkey v2.0
#Include TestCommon.ahk
#Include ..\lib\Updater.ahk
/*
	Purpose:	Automatic update, without Internet: a small "release" is packed here and an "installed application" is updated in a temporary folder.
*/
global T_Folder := A_Temp "\hotstrings test update ą " ProcessExist(), T_App := T_Folder "\app"
OnExit((*) => DirExist(T_Folder) ? DirDelete(T_Folder, true) : 0)
T_RunAll()

T_Write(File, Text)
{
	local Dir := RegExReplace(File, "\\[^\\]+$")
	DirCreate(Dir), FileExist(File) ? FileDelete(File) : 0, FileAppend(Text, File, "UTF-8")
}
T_Code(Version, Rest := "") => "#Requires AutoHotkey v2.0`nglobal AppVersion := `"" Version "`"`n#Include src\A.ahk`n" Rest
T_Install()	;version 1.0.0 with files of the user
{
	local Name
	DirExist(T_App) ? DirDelete(T_App, true) : 0
	T_Write(T_App "\HotstringsV2.ahk", T_Code("1.0.0")), T_Write(T_App "\src\A.ahk", ";old A"), T_Write(T_App "\src\Obsolete.ahk", ";old"), T_Write(T_App "\lib\L.ahk", ";old L")
	for Name in ["Config.ini", "Hotstrings.db", "Hotstrings_backup.db", "Libraries\My.csv", "Languages\Polski.txt", "Log\x.txt", "Sounds\1.wav", "HotstringsV2.exe", "my own file.txt"]
		T_Write(T_App "\" Name, "mine")
}
T_Release(Version, Main := "", Change := "")	;makes a .zip file as GitHub does, and gives it instead of the download
{
	local Root := T_Folder "\Hotstrings-" Version, Zip := T_Folder "\release.zip"
	DirExist(Root) ? DirDelete(Root, true) : 0, FileExist(Zip) ? FileDelete(Zip) : 0
	T_Write(Root "\README.md", "x"), T_Write(Root "\v1\Hotstrings.ahk", "x"), T_Write(Root "\v2\HotstringsV2.ahk", Main = "" ? T_Code(Version) : Main), T_Write(Root "\v2\src\A.ahk", ";new A"), T_Write(Root "\v2\lib\L.ahk", ";new L"), T_Write(Root "\v2\help\new.txt", "new folder"), T_Write(Root "\v2\Config.ini", "must not be used"), T_Write(Root "\v2\Libraries\Public.csv", "must not be used")
	if (Change)
		Change(Root)
	T_Equal(RunWait('"' A_WinDir '\System32\tar.exe" -a -cf "' Zip '" -C "' T_Folder '" "Hotstrings-' Version '"', , "Hide"), 0, "zip")
	T_Updater.DefineProp("Download", {Call: (This, Address, File) => (T_Equal(Address, "https://github.com/mslonik/Hotstrings/archive/refs/tags/v" Version ".zip"), FileCopy(Zip, File), "")})
}
T_Read(Name) => FileExist(T_App "\" Name) ? FileRead(T_App "\" Name, "UTF-8") : "-"
T_All()	;all files with their content
{
	local Text := ""
	loop files, T_App "\*", "FR"
		Text .= SubStr(A_LoopFilePath, StrLen(T_App) + 2) "=" FileRead(A_LoopFilePath, "UTF-8") "`n"
	return Sort(Text)
}
T_Leftovers()
{
	local n := 0
	loop files, A_Temp "\HotstringsUpdate_" ProcessExist() "_*", "D"
		n++
	return n
}

Test_AnswerOfGitHub()
{
	T_Equal(T_Updater.Latest('{"url":"x","tag_name": "v4.1.1","name":"Hotstrings 4.1.1","draft":false}'), "4.1.1"), T_Equal(T_Updater.Latest('{"tag_name":"4.2.0"}'), "4.2.0"), T_Equal(T_Updater.Latest('{"message":"Not Found"}'), ""), T_Equal(T_Updater.Latest(""), "")
}

Test_CopyMadeWithGit()
{
	T_Install(), T_Equal(T_Updater.IsGit(T_App), false), T_Write(T_Folder "\repo\.git\config", "x"), DirCreate(T_Folder "\repo\v2"), T_Equal(T_Updater.IsGit(T_Folder "\repo\v2"), true), DirDelete(T_Folder "\repo", true)
}

Test_Update()
{
	local Name
	T_Install(), T_Release("2.0.0"), T_Equal(T_Updater.Update("2.0.0", T_App, "HotstringsV2.ahk"), "")
	T_Equal(InStr(T_Read("HotstringsV2.ahk"), "2.0.0") > 0, 1), T_Equal(T_Read("src\A.ahk"), ";new A"), T_Equal(T_Read("lib\L.ahk"), ";new L"), T_Equal(T_Read("help\new.txt"), "new folder"), T_Equal(T_Read("src\Obsolete.ahk"), "-", "a file which the new version does not need")
	for Name in ["Config.ini", "Hotstrings.db", "Hotstrings_backup.db", "Libraries\My.csv", "Languages\Polski.txt", "Log\x.txt", "Sounds\1.wav", "HotstringsV2.exe", "my own file.txt"]
		T_Equal(T_Read(Name), "mine", Name)
	T_Equal(T_Read("Libraries\Public.csv"), "-"), T_Equal(InStr(T_Read("Previous version\HotstringsV2.ahk"), "1.0.0") > 0, 1, "previous version"), T_Equal(T_Read("Previous version\src\Obsolete.ahk"), ";old"), T_Equal(T_Leftovers(), 0)
}

Test_SecondUpdate()	;only the last previous version is kept
{
	T_Release("3.0.0"), T_Equal(T_Updater.Update("3.0.0", T_App, "HotstringsV2.ahk"), ""), T_Equal(InStr(T_Read("Previous version\HotstringsV2.ahk"), "2.0.0") > 0, 1), T_Equal(T_Read("Previous version\src\Obsolete.ahk"), "-"), T_Equal(DirExist(T_App "\Previous version\Previous version"), "")
}

Test_ScriptWithAnotherName()
{
	T_Install(), FileMove(T_App "\HotstringsV2.ahk", T_App "\My Hotstrings.ahk"), T_Release("2.0.0"), T_Equal(T_Updater.Update("2.0.0", T_App, "My Hotstrings.ahk"), ""), T_Equal(InStr(T_Read("My Hotstrings.ahk"), "2.0.0") > 0, 1), T_Equal(T_Read("HotstringsV2.ahk"), "-")
}

T_Refused(What, Text, Version := "2.0.0")	;nothing may be changed
{
	local Before := T_All(), Problem := T_Updater.Update(Version, T_App, "HotstringsV2.ahk")
	T_Equal(InStr(Problem, Text) > 0, 1, What ": " Problem), T_Equal(T_All() == Before, 1, What ": files were changed"), T_Equal(T_Leftovers(), 0, What)
}

Test_ErrorInTheNewVersion()
{
	T_Install(), T_Release("2.0.0", T_Code("2.0.0", "this is not a code (")), T_Refused("syntax", "does not work"), T_Release("2.0.0", , (Root) => FileDelete(Root "\v2\src\A.ahk")), T_Refused("missing file", "does not work"), T_Release("2.0.0", StrReplace(T_Code("2.0.0"), "v2.0", "v2.99")), T_Refused("newer AutoHotkey is necessary", "does not work")
}

Test_OtherVersionInTheFile()
{
	T_Install(), T_Release("2.0.0", T_Code("1.5.0")), T_Refused("version", "another version: 1.5.0")
}

Test_DamagedFile()
{
	T_Install(), T_Updater.DefineProp("Download", {Call: (This, Address, File) => (T_Write(File, "this is not a zip file"), "")}), T_Refused("damaged", "damaged")
	T_Updater.DefineProp("Download", {Call: (This, Address, File) => "no connection"}), T_Refused("no Internet", "no connection")
}

Test_FileIsLocked()	;in the middle of the replacement: everything has to come back
{
	local Name, Locked
	T_Install(), T_Release("2.0.0")
	for Name in ["HotstringsV2.ahk", "lib\L.ahk", "src\A.ahk"]
	{
		Locked := FileOpen(T_App "\" Name, "r-d"), T_Refused("locked " Name, "present version stays"), Locked.Close()	;it can be read, but not moved
	}
	T_Equal(T_Updater.Update("2.0.0", T_App, "HotstringsV2.ahk"), "", "later it works")
}
