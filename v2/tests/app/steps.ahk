Step(Name, Fn)	;each step in its own thread without a default window, as events, hotkeys and menus are run in reality
{
	global T_Steps, T_IsRunning := true
	T_Steps++
	SetTimer(T_RunStep.Bind(Name, Fn), -1)
	while (T_IsRunning)
		Sleep(1)
}
T_RunStep(Name, Fn)
{
	global T_Errors, T_IsRunning
	T_V1.Default := "1"
	T_Try(Name, Fn), T_IsRunning := false
}
T_Try(Name, Fn)
{
	global T_Errors
	try
	{
		local r := Fn()
		T_Log("ok    " Name (r = "" ? "" : "  -> " r))
	}
	catch as e
		T_Errors++, T_Log("FAIL  " Name ": " e.Message " | " e.Extra " | " RegExReplace(e.File, ".*\\") ":" e.Line " " RegExReplace(StrReplace(RegExReplace(e.Stack, "m)^.*\\"), "`n", " <- "), "\s+", " "))
}
Expect(Actual, Expected, What := "")
{
	if (!(String(Actual) == String(Expected)))
		throw Error((What = "" ? "" : What ": ") "expected [" Expected "], got [" Actual "]", -1)
}
global T_Steps := 0
T_Log("started, definitions: " v_TotalHotstringCnt)
Critical("Off")
if (InStr(ini_HADL, A_ScriptDir "\") != 1 or InStr(ini_HADConfig, "\..") or InStr(ini_HADConfig, A_ScriptDir "\") != 1)	;the second protection of the real libraries
{
	T_Log("FAIL  test is not isolated, nothing was done: " ini_HADL)
	ExitApp(4)
}
#Include steps_list.ahk
T_Log("STEPS " T_Steps ", ERRORS " T_Errors)
ExitApp(T_Errors ? 1 : 0)
