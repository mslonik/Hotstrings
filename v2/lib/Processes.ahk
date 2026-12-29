/*
	Purpose:	Finds another AutoHotkey script and restarts it after this one.
	Notes:	Keyboard hook of the program which was started later is called first. ShiftFunctions takes over each key and sends it again,
			so if it was started before Hotstrings, Hotstrings gets each character twice, e.g. "aappii" instead of "api", and no hotstring works.
*/
#Requires AutoHotkey v2.0

T_Hidden(Fn)	;runs Fn with hidden windows detected
{
	local Old := A_DetectHiddenWindows
	DetectHiddenWindows(true)
	try
		return Fn()
	finally
		DetectHiddenWindows(Old)
}

F_FindScript(Name)	;Name without extension, .exe or .ahk. Returns {PID, Hwnd, Folder, Started} or ""
{
	return T_Hidden(Find)
	Find()
	{
		local Hwnd, M
		for Hwnd in WinGetList("ahk_class AutoHotkey")
			try
				if (RegExMatch(WinGetTitle(Hwnd), "i)^(.*)\\\Q" Name "\E\.(ahk|exe)\b", &M))
					return {PID: WinGetPID(Hwnd), Hwnd: Hwnd, Folder: M[1], Started: F_ProcessStarted(WinGetPID(Hwnd))}
		return ""
	}
}

F_IsAnotherExe(Name)	;Name with .exe. InputHookManager which was started from the same executable file does not count
{
	return T_Hidden(Find)
	Find()
	{
		local Hwnd
		for Hwnd in WinGetList("ahk_class AutoHotkey ahk_exe " Name)
			try
				if (WinGetPID(Hwnd) != DllCall("GetCurrentProcessId") and !InStr(WinGetTitle(Hwnd), "InputHookManager"))
					return true
		return false
	}
}

F_ProcessStarted(PID)	;time of start, 0 if unknown
{
	local h := DllCall("OpenProcess", "UInt", 0x1000, "Int", 0, "UInt", PID, "Ptr"), Started := 0, x := 0
	if (h)
	{
		DllCall("GetProcessTimes", "Ptr", h, "Int64*", &Started, "Int64*", &x, "Int64*", &x, "Int64*", &x)
		DllCall("CloseHandle", "Ptr", h)
	}
	return Started
}

F_StartedBeforeMe(Script) => Script.Started < F_ProcessStarted(DllCall("GetCurrentProcessId"))

F_RestartScript(Script)	;with the same parameters. Returns false if it was not possible
{
	local Line := "", P
	try
		for P in ComObjGet("winmgmts:").ExecQuery("Select CommandLine from Win32_Process where ProcessId=" Script.PID)
			Line := P.CommandLine
	if (Line = "")
		return false
	try
	{
		T_Hidden(() => PostMessage(0x10, 0, 0, , Script.Hwnd))	;WM_CLOSE: the script may finish its work
		if (ProcessWaitClose(Script.PID, 3))
			ProcessClose(Script.PID), ProcessWaitClose(Script.PID, 2)
		Run(Line, Script.Folder)
		return true
	}
	return false
}
