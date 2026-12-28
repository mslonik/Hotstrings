/*
	Purpose:	Runner of unit tests. Each test file defines functions Test_*. Results go to standard output, exit code = number of failed tests.
*/
#Requires AutoHotkey v2.0
#SingleInstance Off
#NoTrayIcon
OnError(T_OnError)	;without it an error displays a window and the test never ends

T_Out(Text) => FileAppend(Text "`n", "*", "UTF-8")

T_OnError(e, *)
{
	T_Out("ERROR " e.Message " (" e.Extra ") " e.File ":" e.Line)
	ExitApp(99)
}

T_Equal(Actual, Expected, What := "")
{
	if (!(String(Actual) == String(Expected)))
		throw Error((What = "" ? "" : What ": ") "expected [" Expected "], got [" Actual "]", -1)
}

T_Throws(Fn, What := "")
{
	try
		Fn()
	catch
		return
	throw Error("exception expected " What, -1)
}

T_TempDb()
{
	static No := 0
	return A_Temp "\hotstrings_test_" DllCall("GetCurrentProcessId") "_" (++No) ".db"
}

T_RemoveDb(Path)
{
	local Suffix
	for Suffix in ["", "-wal", "-shm"]
		if (FileExist(Path Suffix))
			FileDelete(Path Suffix)
}

T_RunAll()
{
	local Pos := 1, M, Failed := 0, Count := 0, Source := FileRead(A_ScriptFullPath, "UTF-8")
	while (Pos := RegExMatch(Source, "m)^(Test_\w+)\(\)", &M, Pos))
	{
		Pos += M.Len, Count++
		try
		{
			%M[1]%()
			T_Out("ok    " M[1])
		}
		catch as e
			Failed++, T_Out("FAIL  " M[1] ": " e.Message " (" e.Extra ") line " e.Line)
	}
	T_Out(A_ScriptName ": " Count - Failed " of " Count " passed")
	ExitApp(Failed)
}
