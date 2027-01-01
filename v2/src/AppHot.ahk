; Hotstrings and hotkeys which control the application. Each of them is described only here: the program, both windows, the .txt file and the tests use these two tables.
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_AppHotstrings()	;[triggerstring, description, function]. They work in any window, also if all other hotstrings are suspended by F10, but not in excluded programs
{
	global	TransA
	return [["hshelp/", TransA["run web browser, enter Hotstrings webpage"], F_GuiAboutLink1]
		, ["hsstop/", TransA["exit Hotstrings application"], F_Exit]
		, ["hsquit/", TransA["exit Hotstrings application"], F_Exit]
		, ["hsexit/", TransA["exit Hotstrings application"], F_Exit]
		, ["hstoggle/", TransA["toggle triggerstrings tips and hotstrings"], F_AppToggleTips]
		, ["hstrig/", TransA["toggle triggerstrings tips and hotstrings"], F_AppToggleTips]
		, ["hssuspend/", TransA["suspend triggerstrings tips and hotstrings"], F_SuspendTipsAndHotkeys]
		, ["hsdisable/", TransA["disable triggerstring tips and hotstrings"], F_SuspendTipsAndHotkeys.Bind("disable")]
		, ["hsenable/", TransA["enable triggerstring tips and hotstrings"], F_SuspendTipsAndHotkeys.Bind("enable")]
		, ["hsrestart/", TransA["reload Hotstrings application"], F_ReloadApplication]
		, ["hsreload/", TransA["reload Hotstrings application"], F_ReloadApplication]
		, ["hsstats/", TransA["show application statistics"], F_AppStats]]
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CreateAppHotstrings()
{
	local	Row := []
	for Row in F_AppHotstrings()
		Hotstring(":*:" . Row[1], ((Fn, *) => Fn.Call()).Bind(Row[3]), "On")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_AppToggleTips()	;hstoggle/
{
	global	;assume-global mode of operation
	ini_TTTtEn := !ini_TTTtEn, F_ResumeTips()
	V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Triggerstring tips  are now"] . A_Space . (ini_TTTtEn ? TransA["ENABLED"] : TransA["DISABLED"]) . ".")
	if (ini_TTTtEn)
	{
		v_InputString := ""
		F_ResetRecognition()
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_HotkeyName(Key)	;shortcut from Config.ini: "#^h" -> "Win + Ctrl + H"
{
	return Key = "" or Key = "none" ? F_Text("none") : StrReplace(F_ParseHotkey(Key, "space"), "+", " + ")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_AppHotkeys()	;[where it works, hotkey, description]. steps_apphot.ahk checks if none of them was forgotten
{
	global	;assume-global mode of operation
	local	All := F_Text("any window"), Main := F_Text("main window"), Search := F_Text("search window"), Menu := F_Text("hotstring menu"), Tips := F_Text("static window with tips")
		,	Out := [[All, F_HotkeyName(ini_HK_Main), F_Text("open the main window")]
		, [All, F_HotkeyName(ini_HK_UndoLH), F_Text("undo the last triggered hotstring")]
		, [All, F_HotkeyName(ini_HK_IntoEdit), F_Text("copy the clipboard into the field Enter hotstring, if the main window is open")]]

	if (ini_HK_ToggleTt != "none")	;only from older versions
		Out.Push([All, F_HotkeyName(ini_HK_ToggleTt), F_Text("switch triggerstring tips on or off")])
	Out.Push([All, F_HotkeyName(ini_HK_TriggerDef), F_Text("trigger a definition without a trigger character")]
		, [Main, "F1", F_Text("help: this application")]
		, [Main, "Ctrl + F1", F_Text("help: hotstrings of AutoHotkey")]
		, [Main, "F2", F_Text("go to the table with definitions")]
		, [Main, "F3, Ctrl + F", F_Text("search")]
		, [Main, "F4", F_Text("large or small window")]
		, [Main, "F5", F_Text("clear all fields")]
		, [Main, "F6", F_Text("go to the sandbox")]
		, [Main, "Ctrl + F6", F_Text("show or hide the sandbox")]
		, [Main, "F7", F_Text("clipboard delay")]
		, [Main, "F8, Delete", F_Text("delete the selected definition, if the table is active")]
		, [Main, "F9", F_Text("add or change a definition")]
		, [Main, "F10", F_Text("suspend or activate all hotstrings")]
		, [Main, "F11", F_Text("suspend or activate tips")]
		, [Main, "F12", F_Text("hide triggerstring tips")]
		, [Main, "Ctrl + S", F_Text("save position and size of the window")]
		, [Main, "Shift + Ctrl + R", F_Text("restart the application")]
		, [Main, "Shift + Ctrl + S", TransA["show application statistics"]]
		, [F_Text("fields for text"), "Ctrl + Backspace", F_Text("erase the previous word")]
		, [F_Text("fields for text"), "Ctrl + Delete", F_Text("erase the next word")]
		, [Search, "F3, Ctrl + F, Ctrl + S, Esc", F_Text("close the window")]
		, [Search, "↑, ↓, ←, →", F_Text("move to another position or field")]
		, [Search, "Enter", F_Text("open the selected definition in the main window")]
		, [F_Text("window Clipboard delay"), "F7, Esc", F_Text("save and close")]
		, [F_Text("window Move definition"), "F8", F_Text("move the definition")]
		, [Menu, "1, 2, 3, 4, 5, 6, 7", F_Text("choose a position")]
		, [Menu, "↓, Tab, " . F_Text("wheel"), F_Text("next position")]
		, [Menu, "↑, Shift + Tab, " . F_Text("wheel"), F_Text("previous position")]
		, [Menu, "Enter, " . F_Text("left or middle mouse button"), F_Text("write the selected position")]
		, [Menu, "Esc", F_Text("close the menu and leave the triggerstring")]
		, [Menu, "?", F_Text("list of these keys")]
		, [Tips, "1, 2, 3, 4, 5, 6, 7", F_Text("choose a position")]
		, [Tips, "↓, ↑, Tab, Shift + Tab", F_Text("next or previous hotstring")]
		, [Tips, "Ctrl + ↓, Ctrl + ↑", F_Text("next or previous triggerstring")]
		, [Tips, "Enter, Ctrl + Enter", F_Text("write the selected position")]
		, [Tips, "Esc", F_Text("close the window")])
	return Out
}
; - - - - - - - - - - - - - - windows - - - - - - - - - - - - - -
F_InfoWindow(Title, Intro, Rows)	;like a message box, but the second column begins in the same place in each row. Rows: [left text, right text], or "" for an empty row
{
	global	;assume-global mode of operation
	static	Windows := Map()
	local	W := "", Row := [], Ctrl := "", Left := [], X := 0, Y := 0, Width := 0, Height := 0, Column := 0, Right := 0, i := 0

	if (Windows.Has(Title))
		Windows.Delete(Title).Destroy()
	W := Windows[Title] := F_InfoGui(Title), X := 2 * c_xmarg + 32 + c_xmarg, Y := 2 * c_ymarg
	W.AddPicture("x" . 2 * c_xmarg . " y" . Y . " w32 h32 Icon5", "user32.dll")
	if (Intro != "")
		Ctrl := W.AddText("x" . X . " y" . Y, Intro), Ctrl.GetPos(, , &Width, &Height), Y += Height + c_HofText, Right := X + Width
	for Row in Rows
	{
		if (Row = "")
			Y += c_HofText
		else
			Ctrl := W.AddText("x" . X . " y" . Y, Row[1]), Ctrl.GetPos(, , &Width, &Height), Left.Push(Y), Y += Height + 2, Column := Max(Column, X + Width + 3 * c_xmarg)
	}
	for Row in Rows
		if (Row != "")
			Ctrl := W.AddText("x" . Column . " y" . Left[++i], Row[2]), Ctrl.GetPos(, , &Width), Right := Max(Right, Column + Width)
	F_InfoButton(W, Right, Y + c_HofText), W.Show("AutoSize Center")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_InfoGui(Title)
{
	global	;assume-global mode of operation
	local	W := Gui("-MinimizeBox -MaximizeBox +AlwaysOnTop", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . Title)
	W.MarginX := 2 * c_xmarg, W.MarginY := 2 * c_ymarg, W.BackColor := c_WindowColor, W.SetFont("s" . c_FontSize . " norm c" . c_FontColor, c_FontType)
	W.OnEvent("Escape", (*) => W.Hide())
	return W
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_InfoButton(W, Right, Y)
{
	global	TransA, c_FontSize
	local	Width := c_FontSize * 9
	W.AddButton("Default x" . Right - Width . " y" . Y . " w" . Width, TransA["OK"]).OnEvent("Click", (*) => W.Hide())
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_InternalHot()	;menu Application, Application hotstrings
{
	global	TransA
	local	Row := [], Rows := []
	for Row in F_AppHotstrings()
		Rows.Push([Row[1], Row[2]])
	F_InfoWindow(TransA["Application hotstrings"], TransA["All of them are `"immediate execute`" (*)"] . "`n" . TransA["and active in whole operating system (any window)"] . ":", Rows)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShowAppHotkeys()	;menu Application, Application hotkeys
{
	global	;assume-global mode of operation
	static	W := ""
	local	List := "", Row := [], i := 0, Width := 0

	if (IsObject(W))
		W.Destroy()
	W := F_InfoGui(TransA["Application hotkeys"])
	List := W.AddListView("r25 w" . c_FontSize * 75 . " -Multi Grid NoSortHdr Background" . c_ControlColor, [F_Text("Where it works"), F_Text("Hotkey"), F_Text("Function")])
	for Row in F_AppHotkeys()
		List.Add("", Row*)
	loop 3
		List.ModifyCol(A_Index, "AutoHdr"), Width += SendMessage(0x101D, A_Index - 1, 0, List)	;LVM_GETCOLUMNWIDTH
	Width := Ceil((Width + SysGet(2) + 2 * SysGet(45)) * 96 / A_ScreenDPI)	;2 = SM_CXVSCROLL, 45 = SM_CXEDGE
	List.Move(, , Width), List.GetPos(, &i, , &Row), F_InfoButton(W, 2 * c_xmarg + Width, i + Row + c_ymarg)
	W.Show("AutoSize Center")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SaveAppHot()	;menu Application, Save hotstrings and hotkeys to .txt: to the folder with Config.ini
{
	global	;assume-global mode of operation
	local	Folder := "", File := "", Text := "", Out := ""

	SplitPath(ini_HADConfig, , &Folder)
	File := Folder . "\Application hotstrings and hotkeys.txt"
,	Text := "Hotstrings " . AppVersion . ", " . FormatTime(, "yyyy-MM-dd") . "`r`n`r`n" . TransA["Application hotstrings"] . "`r`n`r`n" . F_TextTable(F_AppHotstrings(), 2) . "`r`n" . TransA["Application hotkeys"] . "`r`n`r`n" . F_TextTable(F_AppHotkeys(), 3)
	try
		Out := FileOpen(File, "w", "UTF-8"), Out.Write(Text), Out.Close()
	catch as e
	{
		V1_MsgBox("16", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], F_Text("The file could not be saved:") . "`n`n" . File . "`n`n" . e.Message)
		return
	}
	V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], F_Text("Application hotstrings and hotkeys were saved to the file:") . "`n`n" . File)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_TextTable(Rows, Columns)	;columns separated by spaces
{
	local	Row := [], Width := [], i := 0, Text := ""
	loop Columns
		Width.Push(0)
	for Row in Rows
		loop Columns
			Width[A_Index] := Max(Width[A_Index], StrLen(Row[A_Index]))
	for Row in Rows
	{
		loop Columns
			Text .= Row[A_Index] . (A_Index = Columns ? "`r`n" : Format("{:" . Width[A_Index] - StrLen(Row[A_Index]) + 3 . "}", ""))
	}
	return Text
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Number(Number) => RegExReplace(String(Number), "(?<=\d)(?=(\d{3})+$)", " ")	;10315 -> 10 315
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_AppStats()	;menu Application, Application statistics
{
	global	;assume-global mode of operation
	local	Hours := DateDiff(A_Now, AppStartTime, "Hours"), Minutes := DateDiff(A_Now, AppStartTime, "Minutes"), Moment := (Time) => FormatTime(Time, "yyyy-MM-dd HH:mm")
	F_InfoWindow(TransA["Application statistics"], "", [[TransA["Start-up time"], Moment(AppStartTime)]
		, [TransA["Current time"], Moment(A_Now)]
		, [F_Text("Application has been running for"), Hours . " h " . F_Text("and") . A_Space . Mod(Minutes, 60) . " min."]
		, ""
		, [F_Text("Number of triggerstrings"), F_Number(v_TotalHotstringCnt)]
		, [F_Text("Number of hotstrings"), F_Number(v_TotalHotstringCnt + F_CountMenuPositions())]	;a menu contains several of them
		, [TransA["Number of fired hotstrings"], F_Number(v_LogCounter)]
		, [TransA["Cumulative gain [characters]"], F_Number(v_CntCumGain)]
		, [TransA["Logging of d(t, o, h)"], ini_THLog ? TransA["yes"] : TransA["no"]]])
}
