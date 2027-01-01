/*
	Purpose:	Runs a test on its own desktop of Windows, which is not visible. Windows of tests cannot take the active window away from the user, who may be just typing.
	Usage:	AutoHotkey64.exe OnOwnDesktop.ahk <limit of time in seconds> <script> [parameters]. Output and exit code are the same as of the script; 3 = limit of time.
*/
#Requires AutoHotkey v2.0
#NoTrayIcon
#SingleInstance Off
ExitApp(Main())

Main()
{
	local Name := "HotstringsTest" DllCall("GetCurrentProcessId"), Desktop, Info := Buffer(104, 0), Process := Buffer(24, 0), Line := '"' A_AhkPath '" /ErrorStdOut=utf-8', i, P, Code := 0
	for i, P in A_Args
		if (i > 1)
			Line .= ' "' P '"'
	if (!Desktop := DllCall("CreateDesktopW", "Str", Name, "Ptr", 0, "Ptr", 0, "UInt", 0, "UInt", 0x10000000, "Ptr", 0, "Ptr"))	;GENERIC_ALL. Each test has its own one: windows of tests which run at the same time would slow each other down
		return Problem("CreateDesktop")
	NumPut("UInt", 104, Info), NumPut("Ptr", StrPtr(Name), Info, 16), NumPut("UInt", 0x100, Info, 60)	;STARTUPINFOW: lpDesktop, STARTF_USESTDHANDLES
	loop 3
		NumPut("Ptr", DllCall("GetStdHandle", "Int", -9 - A_Index, "Ptr"), Info, 72 + 8 * A_Index)
	if (!DllCall("CreateProcessW", "Ptr", 0, "Str", Line, "Ptr", 0, "Ptr", 0, "Int", 1, "UInt", 0, "Ptr", 0, "Ptr", 0, "Ptr", Info, "Ptr", Process))
		return Problem("CreateProcess")
	OnExit((*) => (DllCall("TerminateProcess", "Ptr", NumGet(Process, "Ptr"), "UInt", 3), 0))	;also if this script is closed; nothing happens if the test has already ended
	if (DllCall("WaitForSingleObject", "Ptr", NumGet(Process, "Ptr"), "UInt", 1000 * Integer(A_Args[1]), "UInt"))
		return 3
	DllCall("GetExitCodeProcess", "Ptr", NumGet(Process, "Ptr"), "UInt*", &Code)
	return Code
}

Problem(What)
{
	FileAppend("FAIL  " What ": error " A_LastError "`n", "*", "UTF-8")
	return 2
}
