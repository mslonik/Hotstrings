#Requires AutoHotkey v2.0
#Include TestCommon.ahk
#Include ..\lib\GuiV1.ahk
#Include ..\lib\CmdV1.ahk
global v_SilentMode := "", IdA := 0
T_RunAll()

T_File(Ext := "txt") => A_Temp "\hotstrings_cmd_" DllCall("GetCurrentProcessId") "." Ext

T_Bytes(File)
{
	local B := FileRead(File, "RAW"), Out := ""
	loop B.Size
		Out .= Format("{:02X}", NumGet(B, A_Index - 1, "UChar"))
	return Out
}

Test_FileAppendWritesCrLfAndBom()	;the same bytes as AutoHotkey 1.1
{
	local F := T_File()
	V1_FileDelete(F)
	V1_FileAppend("a`nb`r`n", F, "UTF-8"), V1_FileAppend("ż`n", F, "UTF-8")
	T_Equal(T_Bytes(F), "EFBBBF610D0A620D0AC5BC0D0A"), T_Equal(V1_ErrorLevel, 0)
	T_Equal(V1_FileRead(F), "a`r`nb`r`nż`r`n"), T_Equal(V1_FileReadLine(F, 2), "b"), T_Equal(V1_ErrorLevel, 0)
	V1_FileReadLine(F, 9), T_Equal(V1_ErrorLevel, 1)
	FileDelete(F)
}

Test_LibraryIsReadCorrectlyIfDefaultEncodingIsUtf16()
{
	local F := T_File(), Old := A_FileEncoding
	FileEncoding("UTF-16")
	try
	{
		V1_FileDelete(F), V1_FileAppend("*Z‖ż/‖SI`n", F, "UTF-8")
		T_Equal(V1_FileRead(F), "*Z‖ż/‖SI`r`n"), T_Equal(V1_FileReadLine(F, 1), "*Z‖ż/‖SI")
		V1_FileDelete(F), V1_FileAppend("ż", F), T_Equal(V1_FileRead(F), "ż")
	}
	finally
		FileEncoding(Old), FileDelete(F)
}

Test_ErrorLevelOfMissingFile()
{
	T_Equal(V1_FileRead(A_Temp "\hotstrings_missing_file"), ""), T_Equal(V1_ErrorLevel, 1)
	V1_FileDelete(A_Temp "\hotstrings_missing_file"), T_Equal(V1_ErrorLevel, 1)
	V1_FileMove(A_Temp "\hotstrings_missing_file", A_Temp "\hotstrings_missing_file2"), T_Equal(V1_ErrorLevel, 1)
}

Test_IniFile()
{
	local F := T_File("ini")
	try FileDelete(F)
	T_Equal(V1_IniRead(F, "S", "K"), "ERROR"), T_Equal(V1_IniRead(F, "S", "K", A_Space), ""), T_Equal(V1_IniRead(F, "S", "K", "5"), "5")
	V1_IniWrite("ą b", F, "S", "K"), T_Equal(V1_ErrorLevel, 0), T_Equal(V1_IniRead(F, "S", "K"), "ą b")
	V1_IniWrite(true, F, "S", "L"), T_Equal(V1_IniRead(F, "S", "L"), 1), T_Equal(V1_IniRead(F, "S"), "K=ą b`nL=1")
	V1_IniDelete(F, "S", "K"), T_Equal(V1_IniRead(F, "S", "K"), "ERROR"), T_Equal(V1_IniRead(F, "None"), "")
	FileDelete(F)
}

Test_MissingWindowGivesEmptyValues()
{
	T_Equal(V1_WinGetPos("ahk_id 1").X, ""), T_Equal(V1_ControlGetPos("", "ahk_id 1").W, ""), T_Equal(V1_WinGet("ID", "ahk_id 1"), "")
	T_Equal(V1_ControlGet("List", "", "", "ahk_id 1"), ""), T_Equal(V1_ErrorLevel, 1)
	V1_SendMessage(0x188, 0, 0, "", "ahk_id 1"), T_Equal(V1_ErrorLevel, "FAIL")
}

Test_ActiveWindowAlwaysGivesNumbers()	;other windows are placed according to it, also if no window is active
{
	local P := V1_WinGetPos("A")
	T_Equal(IsNumber(P.X) and IsNumber(P.Y) and IsNumber(P.W) and IsNumber(P.H), 1)
	T_Equal(IsNumber(V1_Caret("X")), IsNumber(V1_Caret("Y")))
}

Test_ControlsByHandle()
{
	V1_Gui("Cmd: New")
	V1_Gui("Cmd: Add", "Listbox", "HwndIdA r3", "one|two|three")
	T_Equal(V1_ControlGet("List", "", "", "ahk_id" IdA), "one`ntwo`nthree"), T_Equal(V1_ErrorLevel, 0)
	V1_SendMessage(0x18B, 0, 0, "", "ahk_id " . IdA), T_Equal(V1_ErrorLevel, 3)
	V1_Gui("Cmd: Show", "Hide x100 y200 w300 h200")
	local Old := A_DetectHiddenWindows, X, Y, WinX, WinY, P
	DetectHiddenWindows(true)
	P := V1_ControlGetPos("", "ahk_id " IdA), WinGetPos(&X, &Y, , , IdA), WinGetPos(&WinX, &WinY, , , T_V1.Guis["Cmd"].Gui.Hwnd)
	DetectHiddenWindows(Old)
	T_Equal(P.X " " P.Y, X - WinX " " Y - WinY)
	V1_Gui("Cmd: Destroy")
}

Test_WindowWithoutNameOfControl()	;in v1 it was the first control of the window: menu of hotstrings needs it
{
	V1_Gui("Cmd: New", "+HwndIdA")
	V1_Gui("Cmd: Add", "Listbox", "r3", "one|two|three")
	V1_GuiControl("Choose", "ListBox1", 1), V1_Gui("Cmd: Show", "x-20000 y0 NoActivate")
	T_Equal(V1_ControlGet("List", "", "", "ahk_id " IdA), "one`ntwo`nthree"), T_Equal(V1_ErrorLevel, 0)
	V1_ControlSend("", "{Down}", "ahk_id " IdA), Sleep(100), T_Equal(V1_ControlGet("Choice", "", "", "ahk_id " IdA), "two")
	V1_ControlSend("", "{Up}", "ahk_id " IdA), Sleep(100), T_Equal(V1_ControlGet("Choice", "", "", "ahk_id " IdA), "one")
	V1_SendMessage(0x18B, 0, 0, "", "ahk_id " IdA), T_Equal(V1_ErrorLevel, 0)	;but SendMessage goes to the window itself
	V1_Gui("Cmd: Destroy")
}

Test_ProcessAndRun()
{
	V1_Process("Exist", "hotstrings_missing.exe"), T_Equal(V1_ErrorLevel, 0)
	V1_Run("hotstrings_missing_program", "", "Max UseErrorLevel"), T_Equal(V1_ErrorLevel, "ERROR")
	T_Throws(() => V1_Run("hotstrings_missing_program"))
}

Test_FileFilter()
{
	T_Equal(V1_Filter("*.jpg; *.png"), "(*.jpg; *.png)"), T_Equal(V1_Filter("CSV Files (*.csv)]"), "CSV Files (*.csv)"), T_Equal(V1_Filter(""), "")
}

Test_MonitorAndCaret()
{
	T_Equal(V1_SysGet("MonitorCount") >= 1, 1), T_Equal(V1_Monitor(1).Right > V1_Monitor(1).Left, 1), T_Equal(V1_Monitor(99).Left, "")
	V1_Caret("X"), T_Equal(V1_SysGet(0) > 0, 1)
}

Test_ArraysAsInV1()
{
	local a := ["x", "y"], m := V1_Assoc()
	T_Equal(a[3], ""), T_Equal(a[0], ""), T_Equal(a["text"], ""), T_Equal(a[-1], "y"), T_Equal(a[2], "y")
	a[5] := "z", T_Equal(a.Length, 5), T_Equal(a[4], ""), T_Equal(a[5], "z"), T_Equal(a.Count, 5), T_Equal(a.Count(), 5), T_Equal([].MaxIndex(), "")
	m["Key"] := 1, T_Equal(m["KEY"], 1), T_Equal(m["none"], "")
}
