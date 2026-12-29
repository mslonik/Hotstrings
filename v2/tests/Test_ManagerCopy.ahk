#Requires AutoHotkey v2.0
#Include TestCommon.ahk
/*
	Purpose:	v2\InputHookManager contains a copy of two files from the repository https://github.com/mslonik/InputHookManager. They must not be changed only here.
	Notes:	The repository is expected next to the repository Hotstrings. If it is not there, only versions are compared.
*/
T_RunAll()

T_Read(File) => StrReplace(FileRead(File, "UTF-8"), "`r")

T_Version(Text) => (RegExMatch(Text, 'static Version := "([\d.]+)"', &M), M[1])

Test_BothFilesHaveTheSameVersion()
{
	T_Equal(T_Version(T_Read(A_ScriptDir "\..\InputHookManager\InputHookClient.ahk")), T_Version(T_Read(A_ScriptDir "\..\InputHookManager\InputHookManager.ahk")))
}

Test_CopyIsTheSameAsInTheRepository()
{
	local Name, Repository := A_ScriptDir "\..\..\..\InputHookManager\"
	if (!FileExist(Repository "InputHookManager.ahk"))
		return T_Out("      repository InputHookManager not found, files were not compared")
	for Name in ["InputHookManager.ahk", "InputHookClient.ahk"]
		T_Equal(T_Read(A_ScriptDir "\..\InputHookManager\" Name) == T_Read(Repository Name), 1, Name)
}
