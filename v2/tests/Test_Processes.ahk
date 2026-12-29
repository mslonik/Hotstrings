#Requires AutoHotkey v2.0
#Include TestCommon.ahk
#Include ..\lib\Processes.ahk
global T_Name := "HotstringsDummy" DllCall("GetCurrentProcessId"), T_Path := A_Temp "\" T_Name ".ahk", T_Log := A_Temp "\" T_Name ".txt"
T_RunAll()

T_StartDummy()	;stands for ShiftFunctions, the real one is not touched
{
	local F := FileOpen(T_Path, "w", "UTF-8")
	F.Write('#Requires AutoHotkey v2.0`n#NoTrayIcon`n#SingleInstance Force`nPersistent()`nFileAppend((A_Args.Length ? A_Args[1] : "none") "|" A_WorkingDir "``n", "' T_Log '")`nSetTimer(() => ExitApp(), -15000)`n'), F.Close()
	Run('"' A_AhkPath '" "' T_Path '" Polish.ini', A_Temp)
	loop 40
	{
		Sleep(50)
		if (F_FindScript(T_Name))
			return
	}
	throw Error("dummy script did not start")
}

T_Clean()
{
	local S := F_FindScript(T_Name), F
	if (S)
		ProcessClose(S.PID), ProcessWaitClose(S.PID, 2)
	for F in [T_Path, T_Log]
		if (FileExist(F))
			FileDelete(F)
}

Test_MissingScript()
{
	T_Equal(F_FindScript("HotstringsNoSuchScript"), ""), T_Equal(F_ProcessStarted(0), 0)
}

Test_AnotherExecutableFile()	;the test itself and the dummy script are both run by AutoHotkey64.exe
{
	local Name := RegExReplace(A_AhkPath, ".*\\")
	T_Equal(F_IsAnotherExe("HotstringsNoSuchProgram.exe"), 0)
	try
	{
		T_StartDummy(), T_Equal(F_IsAnotherExe(Name), 1)
	}
	finally
		T_Clean()
}

Test_OrderIsRecognizedAndScriptIsRestartedWithParameters()
{
	try
	{
		T_StartDummy()
		local First := F_FindScript(T_Name), Second := ""
		T_Equal(F_StartedBeforeMe(First), 0), T_Equal(First.Folder, A_Temp)
		First.Started := 1, T_Equal(F_StartedBeforeMe(First), 1)
		T_Equal(F_RestartScript(First), 1), T_Equal(ProcessExist(First.PID), 0)
		loop 40
			if (!Second := F_FindScript(T_Name))
				Sleep(50)
		T_Equal(Second.PID != First.PID, 1)
		Sleep(200), T_Equal(FileRead(T_Log), "Polish.ini|" A_Temp "`nPolish.ini|" A_Temp "`n")
	}
	finally
		T_Clean()
}
