F_HS3SearchLeft()
{
	global	;assume-global mode of operation
	local	FocusedControl := "", NextRow := 0

	V1_Gui("HS3Search: Default")
	FocusedControl := V1_GuiControlGet("HS3Search: Focus")
	
	Switch FocusedControl, false
	{
		Case "Button1":	;Triggerstring
			V1_GuiControl("Focus", IdSearchE1)
		Case "Button2":	;Hotstring
			V1_GuiControl("", IdSearchR1, "1")
			V1_GuiControl("Focus", IdSearchR1)
			F_SearchPhrase()
		Case "Button3":	;Library
			V1_GuiControl("", IdSearchR2, "1")
			V1_GuiControl("Focus", IdSearchR2)
			F_SearchPhrase()
		Case "Edit1":		;Phrase to search for
			V1_ControlSend("Edit1", "{left}")	;send to a guicontrol cursor pressing
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_HS3SearchRight()
{
	global	;assume-global mode of operation
	local	FocusedControl := "", CaretPos := 0, LineText := ""
	
	V1_Gui("HS3Search: Default")
	FocusedControl := V1_GuiControlGet("HS3Search: Focus")
	Switch FocusedControl, false
	{
		Case "Button1":	;Triggerstring
			V1_GuiControl("", IdSearchR2, "1")
			V1_GuiControl("Focus", IdSearchR2)
			F_SearchPhrase()
		Case "Button2":	;Hotstring
			V1_GuiControl("", IdSearchR3, "1")
			V1_GuiControl("Focus", IdSearchR3)
			F_SearchPhrase()
		Case "Button3":	;Library

		Case "Edit1":		;Phrase to search for
			CaretPos := V1_ControlGet("CurrentCol", "", "Edit1")	;get current position of the caret
			LineText := V1_ControlGet("Line", "1", "Edit1")	;get current text from edit field
			if (StrLen(LineText) >= CaretPos)
				V1_ControlSend("Edit1", "{right}")	;send to a guicontrol cursor pressing
			else
			{
				V1_GuiControl("", IdSearchR1, "1")
				V1_GuiControl("Focus", IdSearchR1)
				F_SearchPhrase()
			}
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_HS3Search_Up()
{
	global	;assume-global mode of operation
	local	FocusedControl := "", NextRow := 0

	FocusedControl := V1_GuiControlGet("HS3Search: Focus")

	if (FocusedControl = "SysListView321")
	{
		V1_Gui("HS3Search: Default")
		NextRow := V1_LV_GetNext()

		if (NextRow = 1)
			V1_GuiControl("Focus", IdSearchE1)
		else
			V1_LV_Modify(--NextRow, "Select")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_HS3Search_Down()
{
	global	;assume-global mode of operation
	local	FocusedControl := "", NextRow := 0

	V1_Gui("HS3Search: Default")
	FocusedControl := V1_GuiControlGet("HS3Search: Focus")
	Switch FocusedControl, false
	{
		Case "Edit1", "Button1", "Button2", "Button3":	;Button2 = Hotstring, Button3 = Library
			V1_Gui("HS3Search: Default")
			NextRow := V1_LV_GetCount()
			; OutputDebug, % "NextRow case 1:" . NextRow . "|" . "`n"			
			if (NextRow = 0)
				V1_GuiControl("Focus", IdSearchE1)
			else
			{
				V1_GuiControl("Focus", IdSearchLV1)
				V1_LV_Modify(1, "+Select +Focus")
			}
		Case "SysListView321":
			NextRow := V1_LV_GetNext()
			; OutputDebug, % "NextRow case 2:" . NextRow . "|" . "`n"
			V1_LV_Modify(++NextRow, "Select")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ViewCurrentLog()
{
	global	;assume-global mode of operation
	local	TheWholeFile := ""
,			ControlPos1 := 0, ControlPos1X := 0, ControlPos1Y := 0, ControlPos1W := 0, ControlPos1H := 0
,			WidthOfClient := 0, HeightOfClient := 0, WMaxPrimaryMon := 0, HMaxPrimaryMon := 0, SM_CXFULLSCREEN := 16, SM_CYFULLSCREEN := 17, SM_CXMAXIMIZED := 61, SM_CYMAXIMIZED := 62
,			Xpos := 0, Ypos := 0, Wwidth := 0, Hheight := 0, EditWidth := 0, EditHeight := 0
,			LastGui := ""

	TheWholeFile := V1_FileRead(v_LogFileName)
	if (!TheWholeFile)
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], F_Text("The current log file") . "`n" . v_LogFileName . "`n`n" . TransA["is empty at the moment."])
		return
	}

	LastGui 		:= F_WhichGui()
	V1_Gui(LastGui . ": +Disabled")
	WidthOfClient := V1_SysGet(SM_CXFULLSCREEN)	;Width of the client area for a full-screen window on the primary display monitor, in pixels.
	HeightOfClient := V1_SysGet(SM_CYFULLSCREEN)	;Height of the client area for a full-screen window on the primary display monitor, in pixels.
	WMaxPrimaryMon := V1_SysGet(SM_CXMAXIMIZED)	;Default dimensions, in pixels, of a maximized top-level window on the primary display monitor.
	HMaxPrimaryMon := V1_SysGet(SM_CYMAXIMIZED)
	V1_P := V1_WinGetPos("A"), Xpos := V1_P.X, Ypos := V1_P.Y, Wwidth := V1_P.W, Hheight := V1_P.H
	V1_Gui("ShowLog: New", "+Resize +HwndShowLogGuiHwnd +OwnerHS3 -DPIScale", A_ScriptName . ":" . A_Space . TransA["Content of current log file (read only)"] . A_Space . v_LogFileName)	;DPI scaling only applies to Gui sub-commands and related variables, so coordinates coming directly from other sources such WinGetPos will not work. There are a number of ways to deal with this, e.g. disable (Gui -DPIScale) scaling on the fly, as needed.
	V1_Gui("ShowLog: Margin", c_xmarg, c_ymarg)
	V1_Gui("ShowLog: Add", "Button", "x0 y0 HwndIdSL_Button1 gF_SL_ButtonOK", TransA["OK"])
	V1_P := V1_ControlPos("Pos", IdSL_Button1), ControlPos1X := V1_P.X, ControlPos1Y := V1_P.Y, ControlPos1W := V1_P.W, ControlPos1H := V1_P.H
	EditWidth 	:= Wwidth - (WMaxPrimaryMon - WidthOfClient) - 3 * c_xmarg - ControlPos1W
,	EditHeight	:= Hheight - (HMaxPrimaryMon - HeightOfClient) - 2 * c_ymarg
	V1_Gui("ShowLog: Add", "Edit", "x" . c_xmarg . A_Space . "y" . c_ymarg . A_Space . "HwndIdSL_Edit1" . A_Space . "w" . EditWidth . A_Space . "h" . EditHeight)
	V1_P := V1_ControlPos("Pos", IdSL_Edit1), ControlPos1X := V1_P.X, ControlPos1Y := V1_P.Y, ControlPos1W := V1_P.W, ControlPos1H := V1_P.H
	V1_GuiControl("Move", IdSL_Button1, "x" . ControlPos1X + ControlPos1W + c_xmarg . A_Space . "y" . ControlPos1Y)
	V1_GuiControl("", IdSL_Edit1, TheWholeFile)
	V1_Gui("HS3: +Disabled")	;To prevent the user from interacting with the owner while one of its owned window is visible, disable the owner via Gui +Disabled.
	V1_Gui("ShowLog: Show", "x" . Xpos + 25 . A_Space . "y" . Ypos + 25 . A_Space . "w" . Wwidth - (WMaxPrimaryMon - WidthOfClient) . A_Space . "h" . Hheight - (HMaxPrimaryMon - HeightOfClient))
	V1_GuiControl("Focus", IdSL_Edit1)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
ShowLogGuiSize(GuiHwnd, EventInfo, Width, Height)	;Gui event
{
	global	;assume-global mode of operation

	Switch EventInfo, false
	{
		Case 1: 		;The window has been minimized.
		Case 2: 		;The window has been maximized.
			F_AutoXYWH("*wh", 	IdSL_Edit1)
			F_AutoXYWH("*x", 	IdSL_Button1)
		Default:		;Any other case, e.g. manual window size manipulation or window is restored
			F_AutoXYWH("*wh", 	IdSL_Edit1)
			F_AutoXYWH("*x", 	IdSL_Button1)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
ShowLogGuiClose(GuiHwnd)	;Gui event
{
	F_SL_ButtonOK()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SL_ButtonOK()
{
	global	;assume-global mode of operation
	local	WhichGui := ""

	WhichGui := F_WhichGui()
	V1_Gui(WhichGui . ": -Disabled")
	V1_Gui("ShowLog: 	+Disabled")
	V1_Gui("ShowLog: 	Destroy")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_RenameLibrary()
{
	global	;assume-global mode of operation
	local	SelectedLibraryName := ""
	SelectedLibraryName := V1_GuiControlGet("", IdDDL2)	;Select hotstring library (drop down list), retrieves the conntents of the control. v_SelectHotstringLibrary
	if (!SelectedLibraryName) or (SelectedLibraryName = TransA["↓ Click here to select hotstring library ↓"])	;if SelectedLibraryName is empty
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["In order to change existing library filename at first select one from drop down list."])
		return
	}
	F_GuiAddLibrary(TransA["Choose new library file name:"])
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EditLibHeader()
{
	global	;assume-global mode of operation
	local	SelectedLibraryName := "", TheWholeFile := "", LibraryHeader := "", Xpos := 0, Ypos := 0, Wwidth := 0, Height := 0
	,		WidthOfClient := 0, MaxPrimaryMon := 0
	, 		SM_CXFULLSCREEN 	:= 16 ;Width of the client area for a full-screen window on the primary display monitor, in pixels.
	,		SM_CXMAXIMIZED 	:= 61 ;Default dimensions, in pixels, of a maximized top-level window on the primary display monitor.
	,		ControlPos1		:= 0, ControlPos1X := 0, ControlPos1Y := 0, ControlPos1W := 0, ControlPos1H := 0
	,		ControlPos2		:= 0, ControlPos2X := 0, ControlPos2Y := 0, ControlPos2W := 0, ControlPos2H := 0
	,		MaxButtonWidth		:= 0

	SelectedLibraryName := V1_GuiControlGet("", IdDDL2)	;Select hotstring library (drop down list), retrieves the conntents of the control.
	if (!SelectedLibraryName) or (SelectedLibraryName = TransA["↓ Click here to select hotstring library ↓"])	;if SelectedLibraryName is empty
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["In order to edit library header please at first select library name from drop down list."])
		return
	}
	if (InStr(SelectedLibraryName, "DISABLED", true))
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Editing of library header is possible only if library is enabled (not DISABLED)."])
		return
	}

	LibraryHeader := F_ExtractHeader(o_Store.Preamble(F_SelectedLibrary()))

	WidthOfClient := V1_SysGet(SM_CXFULLSCREEN)	;Width of the client area for a full-screen window on the primary display monitor, in pixels.
	MaxPrimaryMon := V1_SysGet(SM_CXMAXIMIZED)	;Default dimensions, in pixels, of a maximized top-level window on the primary display monitor.
	V1_P := V1_WinGetPos("A"), Xpos := V1_P.X, Ypos := V1_P.Y, Wwidth := V1_P.W
	V1_Gui("LibHeader: New", "+Resize +HwndLibHeaderGuiHwnd +Owner -DPIScale", A_ScriptName . ":" . A_Space . TransA["Edit library header"] . "." . A_Space . TransA["Library name:"] A_Space . SelectedLibraryName)	;DPI scaling only applies to Gui sub-commands and related variables, so coordinates coming directly from other sources such WinGetPos will not work. There are a number of ways to deal with this, e.g. disable (Gui -DPIScale) scaling on the fly, as needed.
	V1_Gui("LibHeader: Margin", c_xmarg, c_ymarg)
	V1_Gui("LibHeader: Add", "Button", "x0 y0 HwndIdLHB_Button1 gLHB_Button_Save", TransA["Save && Close"])	;double ampersand in order to display literal ampersand
	V1_Gui("LibHeader: Add", "Button", "x0 y0 HwndIdLHB_Button2 gLHB_Button_Cancel", TransA["Cancel"])
	V1_P := V1_ControlPos("Pos", IdLHB_Button1), ControlPos1X := V1_P.X, ControlPos1Y := V1_P.Y, ControlPos1W := V1_P.W, ControlPos1H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdLHB_Button2), ControlPos2X := V1_P.X, ControlPos2Y := V1_P.Y, ControlPos2W := V1_P.W, ControlPos2H := V1_P.H
	MaxButtonWidth := Max(ControlPos1W, ControlPos2W)
,	EditWidth 	:= Wwidth - (MaxPrimaryMon - WidthOfClient) - 3 * c_xmarg - MaxButtonWidth
	V1_Gui("LibHeader: Add", "Edit", "x" . c_xmarg . A_Space . "y" . c_ymarg . A_Space . "HwndIdLHG_Edit1 r10" . A_Space . "w" . EditWidth)
	V1_P := V1_ControlPos("Pos", IdLHG_Edit1), ControlPos1X := V1_P.X, ControlPos1Y := V1_P.Y, ControlPos1W := V1_P.W, ControlPos1H := V1_P.H
	V1_GuiControl("Move", IdLHB_Button1, "x" . ControlPos1X + ControlPos1W + c_xmarg . A_Space . "y" . ControlPos1Y)
	V1_P := V1_ControlPos("Pos", IdLHB_Button1), ControlPos2X := V1_P.X, ControlPos2Y := V1_P.Y, ControlPos2W := V1_P.W, ControlPos2H := V1_P.H
	V1_GuiControl("Move", IdLHB_Button2, "x" . ControlPos1X + ControlPos1W + c_xmarg . A_Space . "y" . ControlPos2Y + ControlPos2H + c_ymarg)
	V1_GuiControl("", IdLHG_Edit1, LibraryHeader)
	V1_Gui("HS3: +Disabled")	;To prevent the user from interacting with the owner while one of its owned window is visible, disable the owner via Gui +Disabled.
	V1_Gui("LibHeader: Show", "x" . Xpos . A_Space . "y" . Ypos . A_Space . "w" . Wwidth - (MaxPrimaryMon - WidthOfClient))
	V1_GuiControl("Focus", IdLHG_Edit1)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
LibHeaderGuiEscape()
{
	global	;assume-global mode of operation
	local	LibraryHeader := ""

	LibraryHeader := V1_GuiControlGet("", IdLHG_Edit1)
	if (LibraryHeader)
	{
		V1_MsgBox("68", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], F_Text("You have pressed Esc, which cancels editing of the header, but the edit field is not empty. Would you like to save it?"))
		if (V1_MsgResult = "Yes")
			LHB_Button_Save()
		if (V1_MsgResult = "No")
		{
			V1_Gui("HS3: 		-Disabled")
			V1_Gui("LibHeader: 	Destroy")
		}
	}
	else
	{
		V1_Gui("HS3: 		-Disabled")
		V1_Gui("LibHeader: 	Destroy")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
LHB_Button_Save()
{
	global	;assume-global mode of operation
	local	SelectedLibraryName := "", TheWholeFile := "", LibraryHeader := "", LibFileBody := "", BegCom := false

	SelectedLibraryName := V1_GuiControlGet("", IdDDL2)	;Select hotstring library (drop down list), retrieves the conntents of the control.
	if (!SelectedLibraryName) or (SelectedLibraryName = TransA["↓ Click here to select hotstring library ↓"])	;if SelectedLibraryName is empty
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["In order to edit library header please at first select library name from drop down list."])
		return
	}
	LibraryHeader := V1_GuiControlGet("", IdLHG_Edit1)

	o_Store.SetPreamble(F_SelectedLibrary(), StrReplace("/*`n" . LibraryHeader . "`n*/`n`n", "`n", o_Store.Eol(F_SelectedLibrary())))
	LHB_Button_Cancel()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
LHB_Button_Cancel()
{
	V1_Gui("HS3: 		-Disabled")
	V1_Gui("LibHeader: 	Destroy")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShowLibHeader()	;button: Show header
{
	global	;assume-global mode of operation
	local	SelectedLibraryName := "", TheWholeFile := "", LibraryHeader := ""

	SelectedLibraryName := V1_GuiControlGet("", IdDDL2)	;Select hotstring library (drop down list), retrieves the conntents of the control.
	if (!SelectedLibraryName) or (SelectedLibraryName = TransA["↓ Click here to select hotstring library ↓"])	;if SelectedLibraryName is empty
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["In order to display library header please at first select library name from drop down list."])
		return
	}
	if (InStr(SelectedLibraryName, "DISABLED", true))
		SelectedLibraryName := StrReplace(SelectedLibraryName, "DISABLED", "")
	LibraryHeader := F_ExtractHeader(o_Store.Preamble(F_SelectedLibrary()))
	if (LibraryHeader)
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Header of library"] . A_Space . SelectedLibraryName . ":" . "`n`n"  LibraryHeader)
	else
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Header of library"] . A_Space . SelectedLibraryName . A_Space . TransA["is empty at the moment."])
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Tt_ULH()
{
	global	;assume-global mode of operation
	local	TempText := TransA["Undid the last hotstring"]
		,	OutputVarTemp := 0, OutputVarTempX := 0, OutputVarTempY := 0, OutputVarTempW := 0, OutputVarTempH := 0

	V1_Gui("Tt_ULH: New", "-Caption +ToolWindow HwndTt_ULHHwnd	+AlwaysOnTop")	;Tt_ULH = Tooltip_Undid the Last Hotstring
	V1_Gui("Tt_ULH: Margin", "0", "0")
	V1_Gui("Tt_ULH: Color", "", ini_UHBgrCol = "custom" ? ini_UHBgrColCus : ini_UHBgrCol)
	V1_Gui("Tt_ULH: Font", "s" . ini_UHTySize . A_Space . "c" . (ini_UHTyFaceCol = "custom" ? ini_UHTyFaceColCus : ini_UHTyFaceCol), ini_UHTyFaceFont)
	V1_Gui("Tt_ULH: Add", "Text", "HwndIdTt_ULH_T1", TempText)
	V1_P := V1_ControlPos("Pos", IdTt_ULH_T1), OutputVarTempX := V1_P.X, OutputVarTempY := V1_P.Y, OutputVarTempW := V1_P.W, OutputVarTempH := V1_P.H
	V1_GuiControl("Hide", IdTt_ULH_T1)
	V1_Gui("Tt_ULH: Add", "Listbox", "HwndIdTt_ULH_LB1" . A_Space . "r1" . A_Space . "x" . OutputVarTempX . A_Space . "y" . OutputVarTempX . A_Space . "w" . OutputVarTempW + 4, TempText)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Tt_HWT()	;Tt_HWT = Tooltip_Hostring Was Triggered
{
	global	;assume-global mode of operation
	local	TempText := TransA["Hotstring was triggered!"] . A_Space . "[" . F_ParseHotkey(ini_HK_UndoLH) . "]" . A_Space . TransA["to undo."]
,			OutputVarTemp := 0, OutputVarTempX := 0, OutputVarTempY := 0, OutputVarTempW := 0, OutputVarTempH := 0

	V1_Gui("Tt_HWT: New", "-Caption +ToolWindow HwndTt_HWTHwnd	+AlwaysOnTop")	;Tt_HWT = Tooltip_Hostring Was Triggered
	V1_Gui("Tt_HWT: Margin", "0", "0")
	V1_Gui("Tt_HWT: Color", "", ini_HTBgrCol = "custom" ? ini_HTBgrColCus : ini_HTBgrCol)
	V1_Gui("Tt_HWT: Font", "s" . ini_HTTySize . A_Space . "c" . (ini_HTTyFaceCol = "custom" ? ini_HTTyFaceColCus : ini_HTTyFaceCol), ini_HTTyFaceFont)
	V1_Gui("Tt_HWT: Add", "Text", "HwndIdTt_HWT_T1", TempText)
	V1_P := V1_ControlPos("Pos", IdTt_HWT_T1), OutputVarTempX := V1_P.X, OutputVarTempY := V1_P.Y, OutputVarTempW := V1_P.W, OutputVarTempH := V1_P.H
	V1_GuiControl("Hide", IdTt_HWT_T1)
	V1_Gui("Tt_HWT: Add", "Listbox", "HwndIdTt_HWT_LB1" . A_Space . "r1" . A_Space . "x" . OutputVarTempX . A_Space . "y" . OutputVarTempX . A_Space . "w" . OutputVarTempW + 4, TempText)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_StaticMenu_Keyboard(IsPreviousWindowIDvital := false, PressedKey := A_ThisHotkey)	;future: get rid of ControlGet, ControlSend, determine number of items in ListBox: https://www.autohotkey.com/boards/viewtopic.php?t=43057
{
	global	;assume-global mode of operation
	local	temp 			:= ""
		,	Temp1 			:= ""
		, 	Temp2 			:= ""
		, 	ShiftTabIsFound 	:= false
		, 	ReplacementString 	:= ""
		, 	ContentLB1 		:= ""
		, 	ContentLB4 		:= ""
		,	NoPosInList 		:= 0		;how many positions are available on the list
		, 	WhichLB 			:= ""
	static 	IfUpF := false,	IfDownF := false, IsCursorPressed := false, IntCnt := 1

	ContentLB1 := V1_GuiControlGet("", IdTT_C4_LB1)	;Retrieves the contents of the control to check if static window contains any information: triggerstring tips
	ContentLB4 := V1_GuiControlGet("", IdTT_C4_LB4)	;Retrieves the contents of the control to check if static window contains any information: hotstrings
	; OutputDebug, % "ContentLB1:" . A_Tab . ContentLB1 . A_Tab . "ContentLB4:" . A_Tab . ContentLB4 . "`n"
	if (!ContentLB1) and (!ContentLB4)			;if no information, leave this functionfunction
		return
	if (ContentLB1) and (!ini_ATEn)
		return
	OutputDebug(A_ThisFunc . ":" . A_Space . "PressedKey:" . PressedKey . "`n")
	if (ContentLB1)
	{
		if (!InStr(PressedKey, "^"))	;MTrig = triggerstring menu is active only if user presses control + key
			return
		WhichLB := "MTrig"
		Temp2 := V1_ControlGet("List", "", "", "ahk_id" IdTT_C4_LB1)
		Loop Parse, Temp2, "`n"
			NoPosInList++
	}
	if (ContentLB4)
	{
		if (InStr(PressedKey, "^"))	;MHot = hotstring menu is active only if user presses key without control
			return
		WhichLB := "MHot"
		Temp2 := V1_ControlGet("List", "", "", "ahk_id" IdTT_C4_LB4)
		Loop Parse, Temp2, "`n"
			NoPosInList++
	}
	SetKeyDelay(-1, -1)	;Delay = -1, PressDuration = -1, -1: no delay at all; this can be necessary if SendInput is reduced to SendEvent (in case low level input hook is active in another script)
	Switch WhichLB, false
	{
		Case "MTrig":
			if (InStr(PressedKey, "^Up") or InStr(PressedKey, "+Tab"))
			{
				IsCursorPressed := true
,				IntCnt--
				V1_ControlSend("", "{Up}", "ahk_id" IdTT_C4_LB1)
				V1_ControlSend("", "{Up}", "ahk_id" IdTT_C4_LB2)
				V1_ControlSend("", "{Up}", "ahk_id" IdTT_C4_LB3)
				ShiftTabIsFound := true
			}
			if (InStr(PressedKey, "^Down") or InStr(PressedKey, "Tab")) and (!ShiftTabIsFound)	;the same as "down"
			{
				IsCursorPressed := true
,				IntCnt++
				V1_ControlSend("", "{Down}", "ahk_id" IdTT_C4_LB1)
				V1_ControlSend("", "{Down}", "ahk_id" IdTT_C4_LB2)
				V1_ControlSend("", "{Down}", "ahk_id" IdTT_C4_LB3)
				ShiftTabIsFound := false
			}
		Case "MHot":
			if (InStr(PressedKey, "Up") or InStr(PressedKey, "+Tab"))	;the same as "up"
			{
				IsCursorPressed := true
,				IntCnt--
				V1_ControlSend("", "{Up}", "ahk_id" IdTT_C4_LB4)
				ShiftTabIsFound := true	
			}
			if (InStr(PressedKey, "Down") or InStr(PressedKey, "Tab")) and (!ShiftTabIsFound)	;the same as "down"
			{
				IsCursorPressed := true
,				IntCnt++
				V1_ControlSend("", "{Down}", "ahk_id" IdTT_C4_LB4)
				ShiftTabIsFound := false
			}
	}

	if ((NoPosInList = 1) and IsCursorPressed)
	{
		IntCnt := 1
		return
	}
	if (IsCursorPressed)
	{
		if (IntCnt > NoPosInList)
		{
			IntCnt := NoPosInList
			if (ini_MHSEn)
				F_PlayTone(ini_MHSF, ini_MHSD)
		}
		if (IntCnt < 1)
		{
			IntCnt := 1
			if (ini_MHSEn)
				F_PlayTone(ini_MHSF, ini_MHSD)
		}
		IsCursorPressed := false
		return
	}		
	if (InStr(PressedKey, "Enter")) or (InStr(PressedKey, "^Enter"))
	{
		PressedKey := IntCnt
,		IsCursorPressed := false
,		IntCnt := 1
	}
	if (!IsNumber(PressedKey)) or (PressedKey > NoPosInList)	;not a number: "~1", pressed when other window is active
		return
	Switch WhichLB, false
	{
		Case "MTrig":
			Temp1 := V1_ControlGet("List", "", "", "ahk_id" IdTT_C4_LB1)
			Loop Parse, Temp1, "`n"
			{
				if (A_Index = PressedKey)
				{
					Temp2 := A_LoopField
					break
				}
			}
		Case "MHot":
			Temp1 := V1_ControlGet("List", "", "", "ahk_id" IdTT_C4_LB4)
			Loop Parse, Temp1, "`n"
			{
				if (A_Index = PressedKey)
				{
					Temp2 := SubStr(A_LoopField, 4)	;extract no. and dot.
					break
				}
			}
			v_UndoHotstring 	:= Temp2
,			ReplacementString 	:= F_ReplaceAHKconstants(Temp2)
,			ReplacementString 	:= F_FollowCaseConformity(ReplacementString, v_InputString, v_Options) ;F_FollowCaseConformity(ReplacementString)
,			ReplacementString 	:= F_ConvertEscapeSequences(ReplacementString)
	}

	if (IsPreviousWindowIDvital)
	{
		V1_WinActivate("ahk_id" PreviousWindowID)
		; OutputDebug, % "PreviousWindowID 2:" . A_Tab . PreviousWindowID
	}

	Switch WhichLB, false
	{
		Case "MTrig":
			V1_GuiControl("", IdTT_C4_LB1, c_TextDelimiter)
			V1_GuiControl("", IdTT_C4_LB2, c_TextDelimiter)
			V1_GuiControl("", IdTT_C4_LB3, c_TextDelimiter)
			; OutputDebug, % "v_InputStringOutput:" . A_Tab . v_InputString . A_Tab . "Temp1:" . A_Tab . Temp1 . A_Tab . "A_IsCritical:" . A_Tab . A_IsCritical . "`n"
			F_BackFeed(Temp2)
			v_InputString := ""
		Case "MHot":
			F_BeginOutput()
			Switch WhichMenu, false
			{
				Case "SI":	F_SendIsOflag(ReplacementString, Ovar, "SI")
				Case "CLI":	F_ClipboardPaste(ReplacementString, Ovar, v_EndChar)
			}
			F_EndOutput()
			V1_GuiControl("", IdTT_C4_LB4, c_TextDelimiter)
			if (ini_MHSEn)
				F_PlayTone(ini_MHSF, ini_MHSD)
			if (InStr(A_ThisHotkey, "?"))
				v_InputString := SubStr(A_ThisHotkey, (InStr(A_ThisHotkey, ":", , 2) + 1)<1 ? (InStr(A_ThisHotkey, ":", , 2) + 1)-1 : (InStr(A_ThisHotkey, ":", , 2) + 1))	;A_ThisHotkey: the most recently executed non-auto-replace hotstring (blank if none).
			temp := F_DetermineGain2(v_InputString, ReplacementString)
			v_CntCumGain += temp, v_LogCounter++	;counted also if the log is switched off
			if (ini_THLog)
			{
				Switch WhichMenu, false
				{
					Case "SI":	V1_FileAppend(A_Hour . ":" . A_Min . ":" . A_Sec . "|" . v_LogCounter . "|" . "MSI" . "|" . v_InputString . "|" . v_EndChar . "|" . v_Options . "|" . Temp1 . "|" . temp . "|" . v_CntCumGain . "|" . "`n", v_LogFileName)
					Case "CLI":	V1_FileAppend(A_Hour . ":" . A_Min . ":" . A_Sec . "|" . v_LogCounter . "|" . "MCL" . "|" . v_InputString . "|" . v_EndChar . "|" . v_Options . "|" . Temp1 . "|" . temp . "|" . v_CntCumGain . "|" . "`n", v_LogFileName)
				}
			}
			v_UndoTriggerstring 	:= v_InputString
,			v_InputString 			:= ""
,			F_BlockText(false)
,			IfUpF 				:= false
,			IfDownF 				:= false
	, 		IsCursorPressed 		:= false
	,		IntCnt 				:= 1
			F_MenuWritten(ReplacementString, WhichMenu = "CLI" ? "MCL" : "MSI")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_TTMenu_Mouse()	;the priority of g F_TTMenuStatic_MouseMouse is lower than this "interrupt"
{
	global	;assume-global mode of operation
	local	OutputVar := 0, OutputVarWin := 0, OutputVarControl := "", OutputVarTemp := ""
	; OutputDebug, % "LButton:" . A_Tab . "v_InputString:" . A_Tab . v_InputString . "`n"
	if (!ini_ATEn)
		return
	if (WinExist("ahk_id" TT_C1Hwnd) or WinExist("ahk_id" TT_C2Hwnd) or WinExist("ahk_id" TT_C3Hwnd))
	{
		MouseGetPos(, , &OutputVarWin, &OutputVarControl)
		Switch ini_TTCn, false
		{
			Case 1: OutputVar := V1_WinGet("ID", "ahk_id" TT_C1Hwnd)
			Case 2: OutputVar := V1_WinGet("ID", "ahk_id" TT_C2Hwnd)
			Case 3: OutputVar := V1_WinGet("ID", "ahk_id" TT_C3Hwnd)
		}
		
		if (OutputVarWin != OutputVar)
			Switch ini_TTCn, false
			{
				Case 1: V1_Gui("TT_C1: Destroy")
				Case 2: V1_Gui("TT_C2: Destroy")
				Case 3: V1_Gui("TT_C3: Destroy")
			}
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
GuiEventsGuiClose()	;GUI event (close)
{
	global	;assume-global mode of operation
	if (WinExist("ahk_id" HS3GuiHwnd))
		V1_Gui("HS3: -Disabled")
	if (WinExist("ahk_id" HS4GuiHwnd))
		V1_Gui("HS4: -Disabled")
	V1_Gui("TTDemo: 		Destroy")
	V1_Gui("GuiEvents: 	Hide")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
GuiEventsGuiEscape()	;GUI event (close)	;this function is somehow blocked (dead code)
{
	global	;assume-global mode of operation
	if (WinExist("ahk_id" HS3GuiHwnd))
		V1_Gui("HS3: -Disabled")
	if (WinExist("ahk_id" HS4GuiHwnd))
		V1_Gui("HS4: -Disabled")
	V1_Gui("TTDemo: 		Destroy")
	V1_Gui("GuiEvents: 	Hide")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_WhereDisplayMenu(ini_TTTP)
{
	local MenuX := 0, MenuY := 0, MouseX := 0, MouseY := 0

	Switch ini_TTTP, false
	{
		Case 1:	;caret The problem is that some windows, even those containing text editors, do not enable V1_Caret("X") and V1_Caret("Y"). Then, as backup scenario, the triggerstring menu is dispplayed at cursor.
			if (V1_Caret("X") and V1_Caret("Y"))
				{
					MenuX := V1_Caret("X") + 20
					MenuY := V1_Caret("Y") - 20
				}
				else
				{
					MouseGetPos(&MouseX, &MouseY)
					MenuX := MouseX + 20
					MenuY := MouseY - 20
				}

		Case 2:	;cursor
			MouseGetPos(&MouseX, &MouseY)
			MenuX := MouseX + 20
			MenuY := MouseY - 20
	}
	; OutputDebug, % "ini_TTTP:" . A_Tab . ini_TTTP . A_Tab . "V1_Caret("X"):" . A_Tab . V1_Caret("X") . A_Tab . "V1_Caret("Y"):" . A_Tab . V1_Caret("Y") . A_Tab . "MenuX:" . A_Tab . MenuX . A_Tab . "MenuY" . A_Tab . MenuY . "`n"
	return [MenuX, MenuY]
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

F_TrigTipsSecondColumn(a_array1, a_array2)
{
	global	;assume-global mode of operation
	local key := 0, value := "", ThisValue := "", AmountOfItems := a_array1.Count

	for key, value in a_array1
	{
		; OutputDebug, % "value:" . value . "|" . "key:" . key . "|" . "a_array2[key]:" . a_array2[key] . "`n"
		if (a_array2[key] = "En") and (InStr(value, "*")) and (InStr(value, "?"))
		{
			if (key != AmountOfItems)
				ThisValue .= "?" . c_TextDelimiter
			else
				ThisValue .= "?"
			; OutputDebug, % "First c" . "`n"
			Continue	;Skips the rest of a loop statement's current iteration and begins a new one.
		}	
		if (a_array2[key] = "En") and (InStr(value, "*"))
		{
			if (key != AmountOfItems)
				ThisValue .= "✓" . c_TextDelimiter
			else
				ThisValue .= "✓"
			; OutputDebug, % "Second c" . "`n"
			Continue	;Skips the rest of a loop statement's current iteration and begins a new one.
		}	
		if (a_array2[key] = "En") and (InStr(value, "?"))
		{
			if (key != AmountOfItems)
				ThisValue .= "?" . c_TextDelimiter
			else
				ThisValue .= "?"
			; OutputDebug, % "First ?" . "`n"
			Continue
		}	
		if (a_array2[key] = "En") and (!InStr(value, "*"))
		{
			if (key != AmountOfItems)
				ThisValue .= "↓" . c_TextDelimiter
			else
				ThisValue .= "↓"
			; OutputDebug, % "First ↓" . "`n"
		}	
		if (a_array2[key] = "Dis")
		{
			if (key != AmountOfItems)
				ThisValue .= "╳" . c_TextDelimiter
			else
				ThisValue .= "╳"
		}	
	}
	return ThisValue
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ConvertArrayToString(a_array)
{
	global	;global-mode of operation
	local	key := 0, value := "", ThisValue := "", AmountOfItems := a_array.Count

	for key, value in a_array
	{
		if (key != AmountOfItems)
			ThisValue .= value . c_TextDelimiter
		else
			ThisValue .= value
	}
	; OutputDebug, % "ThisValue:" . ThisValue . "`n"
	return ThisValue
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LongestTrigTipString(a_array)	
{
	key := 0, value := "", ThisValue := "", MaxValue := 0, WhichKey := 0, WhichValue := ""

	for key, value in a_array
	{
		ThisValue := StrLen(value)
		if (ThisValue > MaxValue)
		{
			MaxValue 		:= ThisValue
,			WhichKey		:= key
,			WhichValue 	:= value
		}
	}
	return WhichValue
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_FlipMenu(MenuX, MenuY, GuiName)
{
	local 	Window1X := 0, Window1Y := 0, Window1W := 0, Window1H := 0
		,	Window2X := 0, Window2Y := 0, Window2W := 0, Window2H := 0
		,	NewX := 0,	NewY := 0,	NewW := 0,	NewH := 0
		,	WindowHandle := GuiName . "Hwnd"

	;1. determine size of window on top of which triggerstring tips GUI will be displayed
	V1_P := V1_WinGetPos("A"), Window1X := V1_P.X, Window1Y := V1_P.Y, Window1W := V1_P.W, Window1H := V1_P.H
	;2. determine position and size of triggerstring window
	V1_Gui(GuiName . ": Show", "Hide x" . MenuX . " y" . MenuY)
	DetectHiddenWindows(true)
	V1_P := V1_WinGetPos("ahk_id" . A_Space . %WindowHandle%), Window2X := V1_P.X, Window2Y := V1_P.Y, Window2W := V1_P.W, Window2H := V1_P.H
	NewX := Window2X, NewY := Window2Y - Window2H, NewW := Window2W, NewH := Window2H	;bottom -> top
	if (NewX = "") or (NewY = "")
		{
			; OutputDebug, % "A_ThisFunc:" . A_Space . A_ThisFunc . A_Tab . "return" . "`n"
			return
		}
	V1_Gui(GuiName . ": Show", "Hide x" . NewX . "  y" . NewY)	;coordinates: screen
	V1_P := V1_WinGetPos("ahk_id" . A_Space . %WindowHandle%), Window2X := V1_P.X, Window2Y := V1_P.Y, Window2W := V1_P.W, Window2H := V1_P.H
	;3. determine if triggerstring tips menu fits to this window
	if (Window2Y < Window1Y)	;if triggerstring tips are above the window
	{
		NewY += Window2H + 40	;top -> bottom
		V1_Gui(GuiName . ": Show", "Hide x" . NewX . " y" . NewY)	;coordinates: screen
		V1_P := V1_WinGetPos("ahk_id" . A_Space . %WindowHandle%), Window2X := V1_P.X, Window2Y := V1_P.Y, Window2W := V1_P.W, Window2H := V1_P.H
	}
	if (Window2X + Window2W > Window1X + Window1W)	;if triggerstring tips are too far to the right
		NewX -= Window2W + 40	;right -> left
	DetectHiddenWindows(false)
	V1_Gui(GuiName . ": Show", "x" . NewX . " y" . NewY . " NoActivate")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GUIInit()
{
	global	;assume-global mode
	local	f_FitsToAnyMonitor := false, key := 0, 		WinX := 0, WinY := 0, WinW := 0, WinH := 0

	if (f_MainGUIresizing) ;if run for the very first time
	{
		; OutputDebug, % A_ThisFunc . A_Space . "ini_HS3GuiMaximized:" . A_Space . ini_HS3GuiMaximized . A_Space . "ini_WhichGui:" . A_Space . ini_WhichGui . A_Space . "ini_HS3WindoPos.X:" . A_Space . ini_HS3WindoPos.X . "ini_HS3WindoPos.Y:" . A_Space . ini_HS3WindoPos.Y  . A_Space . "ini_HS3WindoPos.W:" . ini_HS3WindoPos.W . A_Space . "ini_HS3WindoPos.H:" . ini_HS3WindoPos.H . "`n"
		V1_Gui("HS3: +MinSize" . HS3MinWidth . "x" . HS3MinHeight)
		V1_Gui("HS4: +MinSize" . HS4MinWidth . "x" . HS4MinHeight)
		if (ini_HS3GuiMaximized)	;after restart if window was maximized
		{
			V1_Gui(ini_WhichGui . ": Show", "X" . ini_HS3WindoPos.X . A_Space . "Y" . ini_HS3WindoPos.Y . A_Space . "W" . ini_HS3WindoPos.W . A_Space . "H" . ini_HS3WindoPos.H)
			V1_Gui("HS3: Default")
			F_GuiHS3_LVcolumnScale()
			return
		}
		;OutputDebug, % "ini_GuiReload:" . A_Tab . ini_GuiReload . A_Tab . "ini_WhichGui:" . A_Tab . ini_WhichGui
		ini_GuiReload := false
		V1_IniWrite(ini_GuiReload, ini_HADConfig, "GraphicalUserInterface", "GuiReload")

		if (ini_HS3WindoPos.X = "") or (ini_HS3WindoPos.Y = "")
		{
			V1_Gui(ini_WhichGui . ": Show", "AutoSize Center")	;initiates HS3GuiSize
			if (ini_WhichGui = "HS3")
				{
					V1_Gui("HS3: Default")
					F_GuiHS3_LVcolumnScale()
				}
			if (ini_ShowIntro)
				V1_Gui("ShowIntro: Show", "AutoSize Center")
			f_MainGUIresizing := false
			return
		}
		F_DetermineMonitors()	;This function is present in library only!
		for key, _ in MonitorCoordinates	;check if X variable read from ini file is not from outside of current monitor coordinates. This is useful if you unplugged your laptop from docking station or changed on the fly in any other way your workplace setup and now amount of available monitor differs.
		{
			if (ini_HS3WindoPos.X > MonitorCoordinates[key].Left) and (ini_HS3WindoPos.X < MonitorCoordinates[key].Right)
				f_FitsToAnyMonitor := true
		}
		if (f_FitsToAnyMonitor)
		{
			if (ini_HS3WindoPos.W = "") or (ini_HS3WindoPos.H = "")
			{
				V1_Gui(ini_WhichGui . ": Show", "X" . ini_HS3WindoPos.X . A_Space . "Y" . ini_HS3WindoPos.Y . A_Space . "AutoSize")
				if (ini_WhichGui = "HS3")
				{
					V1_Gui("HS3: Default")
					F_GuiHS3_LVcolumnScale()
				}
			}
			else
			{
				V1_Gui(ini_WhichGui . ": Show", "X" . ini_HS3WindoPos.X . A_Space . "Y" . ini_HS3WindoPos.Y . A_Space . "W" . ini_HS3WindoPos.W . A_Space . "H" . ini_HS3WindoPos.H)
				if (ini_WhichGui = "HS3")
				{
					V1_Gui("HS3: Default")
					F_GuiHS3_LVcolumnScale()
				}
			}
		}
		else
		{
			V1_Gui(ini_WhichGui . ": Show", "Center AutoSize")
			if (ini_WhichGui = "HS3")
				{
					V1_Gui("HS3: Default")
					F_GuiHS3_LVcolumnScale()
				}
			V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], TransA["Your current screen coordinates have changed. For example you've unplugged your laptop from docking station. Your settings in .ini file will be adjusted accordingly."])
			F_SaveGUIPos()
			ini_HS3WindoPos.X := WinX
,			ini_HS3WindoPos.Y := WinY
,			ini_HS3WindoPos.W := WinW
,			ini_HS3WindoPos.H := WinY
		}
		if (ini_ShowIntro)
			V1_Gui("ShowIntro: Show", "AutoSize Center")
		f_MainGUIresizing := false
	}
	else
	{
		if (ini_HS3GuiMaximized)
		{
			V1_Gui("HS3: Show", "Maximize")
			; Gui, % ini_WhichGui . ": Show", % "X" . ini_HS3WindoPos.X . A_Space . "Y" . ini_HS3WindoPos.Y . A_Space . "Maximize"
			V1_Gui("HS3: Default")
			F_GuiHS3_LVcolumnScale()
		}
		else
			V1_Gui(ini_WhichGui . ": Show", "Restore")	;Unminimizes or unmaximizes the window, if necessary. The window is also shown and activated, if necessary.
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

MoveLibsGuiCancel()	;Gui event
{
	global	;assume-global mode of operation
	if (WinExist("ahk_id" MoveLibsHwnd))
		V1_Gui("HS3SearchHwnd: -Disabled")
	V1_Gui("MoveLibs: Destroy")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
MoveLibsGuiEscape()	;Gui event
{
	MoveLibsGuiCancel()	
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
HS4GuiEscape()	;Gui event
{
	global	;assume-global mode
	ini_WhichGui := "HS4"
	V1_Gui("HS4: Show", "Hide")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
HS4GuiClose()	;Gui event
{
	HS4GuiEscape()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
HS3GuiEscape()	;Gui event
{
	global	;assume-global mode
	ini_WhichGui := "HS3"
	V1_Gui("HS3: Show", "Hide")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
HS3GuiClose()	;Gui event
{
	HS3GuiEscape()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
ALibGuiEscape()	;Gui event
{
	global	;assume-global mode
	if (WinExist("ahk_id" HS3GuiHwnd))
		V1_Gui("HS3: -Disabled")
	if (WinExist("ahk_id" HS4GuiHwnd))
		V1_Gui("HS4: -Disabled")
	V1_Gui("ALib: Destroy")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
ALibGuiClose()	;Gui event
{
	ALibGuiEscape()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
VersionUpdateGuiEscape()	;Gui event
{
	global	;assume-global mode
	if (WinExist("ahk_id" HS3GuiHwnd))
		V1_Gui("HS3: -Disabled")
	if (WinExist("ahk_id" HS4GuiHwnd))
		V1_Gui("HS4: -Disabled")
	V1_Gui("VersionUpdate: Hide")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
VersionUpdateGuiClose()	;Gui event
{
	VersionUpdateGuiEscape()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_PasteFromClipboard()
{
	global	;assume-global mode
	local	ContentOfClipboard := ""
	
	if (ini_HK_IntoEdit != c_dHK_CopyClip)
		Send("^c")
	Sleep(ini_CPDelay)
	ContentOfClipboard := A_Clipboard

	if (InStr(ContentOfClipboard, "`r`n") or InStr(ContentOfClipboard, "`n"))
	{
		V1_MsgBox("67", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Content of clipboard contain new line characters. Do you want to remove them?"] . "`n`n" . TransA["Tip: If you copy text from PDF file it's adviced to remove them."])
		if (V1_MsgResult = "Cancel")
			return
		if (V1_MsgResult = "Yes")
			ContentOfClipboard := StrReplace(ContentOfClipboard, "`r`n", " ")
		if (V1_MsgResult = "No")
			ContentOfClipboard := StrReplace(ContentOfClipboard, "`r`n", "``n")
	}
	V1_ControlSetText("Edit2", ContentOfClipboard)
	V1_Gui(F_WhichGui() . ":" . A_Space . "Show")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
HSDelGuiClose()	;Gui event!
{
	HSDelGuiEscape()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
HSDelGuiEscape()	;Gui event!
{
	global	;assume global mode
	V1_IniWrite(ini_CPDelay, ini_HADConfig, "Configuration", "ClipBoardPasteDelay")
	if (WinExist("ahk_id" HS3GuiHwnd))
		V1_Gui("HS3: -Disabled")
	if (WinExist("ahk_id" HS4GuiHwnd))
		V1_Gui("HS4: -Disabled")
	V1_Gui("HSDel: Destroy")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
ShowIntroGuiEscape()	;Gui event
{
	global	;assume global mode
	if (WinExist("ahk_id" HS3GuiHwnd))
		V1_Gui("HS3: -Disabled")
	if (WinExist("ahk_id" HS4GuiHwnd))
		V1_Gui("HS4: -Disabled")
	V1_Gui("ShowIntro: Hide")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
ShowIntroGuiClose()
{
	ShowIntroGuiEscape()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
ShortDefGuiEscape()
{
	global	;assume global mode
	if (WinExist("ahk_id" HS3GuiHwnd))
		V1_Gui("HS3: -Disabled")
	if (WinExist("ahk_id" HS4GuiHwnd))
		V1_Gui("HS4: -Disabled")
	V1_Gui("ShortDef: Destroy")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
ShortDefGuiClose()
{
	ShortDefGuiEscape()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
HS3SearchGuiEscape() ; Gui event!
{
	V1_Gui("HS3Search:	+Disabled")
	V1_Gui("HS3: 		-Disabled")
	V1_Gui("HS3Search: 	Hide")
	Suspend(false)	;Enabling all hoststrings again
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
HS3SearchGuiClose() ; Gui event!
{
	HS3SearchGuiEscape()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
MyAboutGuiClose() ; Gui event!
{
	global	;assume-global mode of operation
	if (WinExist("ahk_id" HS3GuiHwnd))
		V1_Gui("HS3: -Disabled")
	if (WinExist("ahk_id" HS4GuiHwnd))
		V1_Gui("HS4: -Disabled")
	V1_Gui("MyAbout: Hide")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
MyAboutGuiEscape()	; Gui event!
{
	MyAboutGuiClose()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_RecreateGuiStatic()
{
	global	;assume-global mode
	local	f_TT_C4visible := false,	f_TT_C4hidden := false
	if (ini_TTCn = 4)	;static triggerstring / hostring menu
	{
		if (WinExist("ahk_id" TT_C4Hwnd))
			f_TT_C4visible := true
		if (f_TT_C4visible)
		{
			V1_Gui("TT_C4: Destroy")
			F_GuiTrigTipsMenuDefC4()
			return
		}
		DetectHiddenWindows(true)
		if (WinExist("ahk_id" TT_C4Hwnd))
			f_TT_C4hidden := true
		DetectHiddenWindows(false)
		if (f_TT_C4hidden)
		{
			V1_Gui("TT_C4: Destroy")
			F_GuiTrigTipsMenuDefC4()
			V1_Gui("TT_C4: Hide")
		}
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_DestroyTriggerstringTips(ini_TTCn)
{
	global	;assume-global mode
	SetTimer(F_ShowTipsNow, 0)	;window which was about to be displayed
	Switch ini_TTCn, false
	{
		Case 1: V1_Gui("TT_C1: Destroy")
		Case 2: V1_Gui("TT_C2: Destroy")
		Case 3: V1_Gui("TT_C3: Destroy")
		Case 4:
			V1_GuiControl("", IdTT_C4_LB1, c_TextDelimiter)
			V1_GuiControl("", IdTT_C4_LB2, c_TextDelimiter)
			V1_GuiControl("", IdTT_C4_LB3, c_TextDelimiter)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiTrigTipsMenuDefC4()	;static gui for triggerstring tips and hotstrings
{
	global	;assume-global mode
	local  vOutput1 := 0, vOutput1X := 0, vOutput1Y := 0, vOutput1W := 0, vOutput1H := 0
		, vOutput2 := 0, vOutput2X := 0, vOutput2Y := 0, vOutput2W := 0, vOutput2H := 0
		, OutputString := ""
		, PosOutputVar := 0, PosOutputVarX := 0, PosOutputVarY := 0, PosOutputVarW := 0, PosOutputVarH := 0
	
	V1_Gui("TT_C4: New", "+AlwaysOnTop +Caption +HwndTT_C4Hwnd +Resize +Delimiter" . c_TextDelimiter, A_ScriptName . ":" . A_Space . TransA["Static triggerstring / hotstring menus"])	;This trick changes delimiter for GuiControl,, ListBox from default "|" to that one
	V1_Gui("TT_C4: Margin", "0", "0")
	if (ini_ATEn)
	{
		if (ini_ATBgrCol = "custom")
			V1_Gui("TT_C4: Color", "", ini_ATBgrColCus)	;background of listbox
		else
			V1_Gui("TT_C4: Color", "", ini_ATBgrCol)	;background of listbox
		if (ini_ATTyFaceCol = "custom")		
			V1_Gui("TT_C4: Font", "s" . ini_ATTySize . A_Space . "c" . ini_ATTyFaceColCus, ini_ATTyFaceFont)
		else
			V1_Gui("TT_C4: Font", "s" . ini_ATTySize . A_Space . "c" . ini_ATTyFaceCol, ini_ATTyFaceFont)
	}
	else
	{
		if (ini_TTBgrCol = "custom")
			V1_Gui("TT_C4: Color", "", ini_TTBgrColCus)	;background of listbox
		else
			V1_Gui("TT_C4: Color", "", ini_TTBgrCol)	;background of listbox
		if (ini_TTTyFaceCol = "custom")		
			V1_Gui("TT_C4: Font", "s" . ini_TTTySize . A_Space . "c" . ini_TTTyFaceColCus, ini_TTTyFaceFont)
		else
			V1_Gui("TT_C4: Font", "s" . ini_TTTySize . A_Space . "c" . ini_TTTyFaceCol, ini_TTTyFaceFont)
	}
	V1_Gui("TT_C4: Add", "Text", "x0 y0 HwndIdTT_C4_T1", "Whatever")
	V1_P := V1_ControlPos("Pos", IdTT_C4_T1), vOutput1X := V1_P.X, vOutput1Y := V1_P.Y, vOutput1W := V1_P.W, vOutput1H := V1_P.H
	V1_Gui("TT_C4: Add", "Listbox", "x0 y0 HwndIdTT_C4_LB1" . A_Space . "r" . ini_MNTT . A_Space . "w" . vOutput1W + 4 . A_Space . "g" 	. "F_TTMenuStatic_Mouse")
	V1_Gui("TT_C4: Add", "Text", "x0 y0 HwndIdTT_C4_T2", "W")	;the widest latin letter; unfortunately once set Text has width which can not be easily changed. Therefore it's easiest to add the next one to measure its width.
	V1_P := V1_ControlPos("Pos", IdTT_C4_T2), vOutput2X := V1_P.X, vOutput2Y := V1_P.Y, vOutput2W := V1_P.W, vOutput2H := V1_P.H
	V1_Gui("TT_C4: Add", "Listbox", "HwndIdTT_C4_LB2" . A_Space . "r" . ini_MNTT . A_Space . "w" . vOutput2W + 4 	. A_Space . "g" 		. "F_TTMenuStatic_Mouse")
	V1_Gui("TT_C4: Add", "Listbox", "HwndIdTT_C4_LB3" . A_Space . "r" . ini_MNTT . A_Space . "w" . vOutput1W * 2 + 4 	. A_Space . "g" 	. "F_TTMenuStatic_Mouse")
	V1_Gui("TT_C4: Add", "Button", "x0 y0 HwndIdTT_C4_B1" . A_Space . "g" . "F_TT_C4_B1", TransA["Save window position"])
	V1_GuiControl("Hide", IdTT_C4_T1)
	V1_GuiControl("Hide", IdTT_C4_T2)
	V1_GuiControl("Font", IdTT_C4_LB1)	;fontcolor of listbox
	V1_GuiControl("Font", IdTT_C4_LB2)	;fontcolor of listbox
	V1_GuiControl("Font", IdTT_C4_LB3)	;fontcolor of listbox
	if (ini_HMTyFaceCol = "custom")
		V1_Gui("TT_C4: Font", "s" . ini_HMTySize . A_Space . "c" . ini_HMTyFaceColCus, ini_HMTyFaceFont)
	else
		V1_Gui("TT_C4: Font", "s" . ini_HMTySize . A_Space . "c" . ini_HMTyFaceCol, ini_HMTyFaceFont)
	V1_Gui("TT_C4: Add", "Listbox", "x0 y0 w250 HwndIdTT_C4_LB4" . A_Space . "r" . 7 . A_Space . "g" . "F_MouseMenuCombined")
	V1_GuiControl("Font", IdTT_C4_LB4)
	
	V1_GuiControl("Choose", IdTT_C4_LB1, "1")
	V1_P := V1_ControlPos("Pos", IdTT_C4_LB1), PosOutputVarX := V1_P.X, PosOutputVarY := V1_P.Y, PosOutputVarW := V1_P.W, PosOutputVarH := V1_P.H
	V1_GuiControl("Move", IdTT_C4_LB2, "x" . PosOutputVarX + PosOutputVarW . A_Space . "y" . PosOutputVarY)
	V1_GuiControl("Choose", IdTT_C4_LB2, "1")
	V1_P := V1_ControlPos("Pos", IdTT_C4_LB2), PosOutputVarX := V1_P.X, PosOutputVarY := V1_P.Y, PosOutputVarW := V1_P.W, PosOutputVarH := V1_P.H
	V1_GuiControl("Move", IdTT_C4_LB3, "x" . PosOutputVarX + PosOutputVarW . A_Space . "y" . PosOutputVarY)
	V1_GuiControl("Choose", IdTT_C4_LB3, "1")
	V1_P := V1_ControlPos("Pos", IdTT_C4_LB3), PosOutputVarX := V1_P.X, PosOutputVarY := V1_P.Y, PosOutputVarW := V1_P.W, PosOutputVarH := V1_P.H
	V1_GuiControl("Move", IdTT_C4_LB4, "x" . PosOutputVarX + PosOutputVarW + 2 * c_xmarg . A_Space . "y" . PosOutputVarY)
	V1_P := V1_ControlPos("Pos", IdTT_C4_LB4), PosOutputVarX := V1_P.X, PosOutputVarY := V1_P.Y, PosOutputVarW := V1_P.W, PosOutputVarH := V1_P.H
	V1_GuiControl("Move", IdTT_C4_B1, "x" . PosOutputVarX . A_Space . "y" . PosOutputVarY + PosOutputVarH + c_ymarg)
	
	if (ini_SWPos.X = "") or (ini_SWPos.Y = "")	
		V1_Gui("TT_C4: Show", "Center AutoSize NoActivate")
	else
		V1_Gui("TT_C4: Show", "X" . ini_SWPos.X . A_Space . "Y" . ini_SWPos.Y . A_Space . "NoActivate" . A_Space . "AutoSize")
	; OutputDebug, % A_ThisFunc . A_Space . "E" . "`n"
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_TT_C4_B1()	;Button: save position of "static" triggerstring / hotstring window
{	
	global	;assume-global mode
	local	WinX := 0, WinY := 0
	V1_P := V1_WinGetPos("ahk_id" . TT_C4Hwnd), WinX := V1_P.X, WinY := V1_P.Y
	V1_IniWrite(WinX, ini_HADConfig, "StaticTriggerstringHotstring", "SWPosX")
	V1_IniWrite(WinY, ini_HADConfig, "StaticTriggerstringHotstring", "SWPosY")
	V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Position of this window is saved in Config.ini."])
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiTrigTipsMenuDefC3(AmountOfRows, LongestTriggerstring, LongestHotstring)
{
	global	;assume-global mode of operation
	local  	vOutput1 := 0, vOutput1X := 0, vOutput1Y := 0, vOutput1W := 0, vOutput1H := 0
		, 	W_LB1 := 0, W_LB2 := 0, W_LB3 := 0, X_LB2 := 0, Y_LB2 := 0, X_LB3 := 0, Y_LB3 := 0
		,	cListboxMargin := 4
	
	V1_Gui("TT_C3: New", "+AlwaysOnTop -Caption +ToolWindow +HwndTT_C3Hwnd +Delimiter" . c_TextDelimiter)	;This trick changes delimiter for GuiControl,, ListBox from default "|" to that one
	V1_Gui("TT_C3: Margin", "0", "0")
	if (ini_ATEn)
	{
		if (ini_ATBgrCol = "custom")
			V1_Gui("TT_C3: Color", "", ini_ATBgrColCus)	;background of listbox
		else
			V1_Gui("TT_C3: Color", "", ini_ATBgrCol)	;background of listbox
		if (ini_ATTyFaceCol = "custom")		
			V1_Gui("TT_C3: Font", "s" . ini_ATTySize . A_Space . "c" . ini_ATTyFaceColCus, ini_ATTyFaceFont)
		else
			V1_Gui("TT_C3: Font", "s" . ini_ATTySize . A_Space . "c" . ini_ATTyFaceCol, ini_ATTyFaceFont)
	}
	else
	{
		if (ini_TTBgrCol = "custom")
			V1_Gui("TT_C3: Color", "", ini_TTBgrColCus)	;background of listbox
		else
			V1_Gui("TT_C3: Color", "", ini_TTBgrCol)	;background of listbox
		if (ini_TTTyFaceCol = "custom")		
			V1_Gui("TT_C3: Font", "s" . ini_TTTySize . A_Space . "c" . ini_TTTyFaceColCus, ini_TTTyFaceFont)
		else
			V1_Gui("TT_C3: Font", "s" . ini_TTTySize . A_Space . "c" . ini_TTTyFaceCol, ini_TTTyFaceFont)
	}
	; OutputDebug, % "LongestTriggerstring:" . A_Space . LongestTriggerstring . A_Space . "|" . A_Space . "LongestHotstring:" . A_Space . LongestHotstring . "`n"
	V1_Gui("TT_C3: Add", "Text", "HwndIdTT_C3_T1 x0 y0", LongestTriggerstring)	;use dummy Text field to check how wide it is actually
	; Gui, TT_C3: Show, x0 y0	;for debugging purpose only
	V1_P := V1_ControlPos("Pos", IdTT_C3_T1), vOutput1X := V1_P.X, vOutput1Y := V1_P.Y, vOutput1W := V1_P.W, vOutput1H := V1_P.H
	W_LB1 	:= vOutput1W + cListboxMargin
	V1_Gui("TT_C3: Add", "Text", "HwndIdTT_C3_T2 x0 y0", LongestHotstring)
	V1_P := V1_ControlPos("Pos", IdTT_C3_T2), vOutput1X := V1_P.X, vOutput1Y := V1_P.Y, vOutput1W := V1_P.W, vOutput1H := V1_P.H
	W_LB3	:= vOutput1W + cListboxMargin
	V1_Gui("TT_C3: Add", "Listbox", "HwndIdTT_C3_LB1 x0 y0" . A_Space . "r" . AmountOfRows . A_Space . "w" . W_LB1 + cListboxMargin . A_Space . "g" . "F_TTMenuStatic_Mouse")
	V1_Gui("TT_C3: Add", "Text", "HwndIdTT_C3_T3 x0 y0", "W")	;the widest latin letter; unfortunately once set Text has width which can not be easily changed. Therefore it's easiest to add the next one to measure its width.
	V1_P := V1_ControlPos("Pos", IdTT_C3_T3), vOutput1X := V1_P.X, vOutput1Y := V1_P.Y, vOutput1W := V1_P.W, vOutput1H := V1_P.H
	W_LB2 	:= vOutput1W + cListboxMargin
	; OutputDebug, % "W_LB2:" . W_LB2 . "`n"
	V1_P := V1_ControlPos("Pos", IdTT_C3_LB1), vOutput1X := V1_P.X, vOutput1Y := V1_P.Y, vOutput1W := V1_P.W, vOutput1H := V1_P.H
	X_LB2 	:= vOutput1X + vOutput1W, Y_LB2	:= vOutput1Y
	V1_Gui("TT_C3: Add", "Listbox", "HwndIdTT_C3_LB2" . A_Space . "x" . X_LB2 . A_Space . "y" . Y_LB2 . A_Space . "r" . AmountOfRows . A_Space . "w" . W_LB2 + cListboxMargin . A_Space . "g" . "F_TTMenuStatic_Mouse")
	V1_P := V1_ControlPos("Pos", IdTT_C3_LB2), vOutput1X := V1_P.X, vOutput1Y := V1_P.Y, vOutput1W := V1_P.W, vOutput1H := V1_P.H
	X_LB3	:= vOutput1X + vOutput1W, Y_LB3	:= Y_LB2
	if (W_LB3 > 3 * W_LB1)	;future: instead of "3" apply ini parameter defining maximum length as multiplication of W_LB1
		W_LB3 := 3 * W_LB1
	V1_Gui("TT_C3: Add", "Listbox", "HwndIdTT_C3_LB3" . A_Space . "x" . X_LB3 . A_Space . "y" . Y_LB3 . A_Space . "r" . AmountOfRows . A_Space . "w" . W_LB3 + cListboxMargin . A_Space . "g" . "F_TTMenuStatic_Mouse")
	; Gui, TT_C3: Show, x0 y0	;for debugging purpose only
	V1_Gui("TT_C3: Destroy")	;unfortunately even when gui object are hidden, still background is visible; I don't want to have temporary (dummy) text object to be visible. therefore I destroy the whole gui and create it again.
	V1_Gui("TT_C3: New", "+AlwaysOnTop -Caption +ToolWindow +HwndTT_C3Hwnd +Delimiter" . c_TextDelimiter)	;This trick changes delimiter for GuiControl,, ListBox from default "|" to that one
	V1_Gui("TT_C3: Margin", "0", "0")
	if (ini_ATEn)
	{
		if (ini_ATBgrCol = "custom")
			V1_Gui("TT_C3: Color", "", ini_ATBgrColCus)	;background of listbox
		else
			V1_Gui("TT_C3: Color", "", ini_ATBgrCol)	;background of listbox
		if (ini_ATTyFaceCol = "custom")		
			V1_Gui("TT_C3: Font", "s" . ini_ATTySize . A_Space . "c" . ini_ATTyFaceColCus, ini_ATTyFaceFont)
		else
			V1_Gui("TT_C3: Font", "s" . ini_ATTySize . A_Space . "c" . ini_ATTyFaceCol, ini_ATTyFaceFont)
	}
	else
	{
		if (ini_TTBgrCol = "custom")
			V1_Gui("TT_C3: Color", "", ini_TTBgrColCus)	;background of listbox
		else
			V1_Gui("TT_C3: Color", "", ini_TTBgrCol)	;background of listbox
		if (ini_TTTyFaceCol = "custom")		
			V1_Gui("TT_C3: Font", "s" . ini_TTTySize . A_Space . "c" . ini_TTTyFaceColCus, ini_TTTyFaceFont)
		else
			V1_Gui("TT_C3: Font", "s" . ini_TTTySize . A_Space . "c" . ini_TTTyFaceCol, ini_TTTyFaceFont)
	}
	V1_Gui("TT_C3: Add", "Listbox", "HwndIdTT_C3_LB1 x0 y0" 									. A_Space . "r" . AmountOfRows . A_Space . "w" . W_LB1 + cListboxMargin . A_Space . "g" . "F_TTMenuStatic_Mouse")
	V1_Gui("TT_C3: Add", "Listbox", "HwndIdTT_C3_LB2" . A_Space . "x" . X_LB2 . A_Space . "y" . Y_LB2 	. A_Space . "r" . AmountOfRows . A_Space . "w" . W_LB2 + cListboxMargin . A_Space . "g" . "F_TTMenuStatic_Mouse")
	V1_Gui("TT_C3: Add", "Listbox", "HwndIdTT_C3_LB3" . A_Space . "x" . X_LB3 . A_Space . "y" . Y_LB3 	. A_Space . "r" . AmountOfRows . A_Space . "w" . W_LB3 + cListboxMargin . A_Space . "g" . "F_TTMenuStatic_Mouse")
	V1_GuiControl("Font", IdTT_C3_LB1)	;fontcolor of listbox
	V1_GuiControl("Font", IdTT_C3_LB2)	;fontcolor of listbox
	V1_GuiControl("Font", IdTT_C3_LB3)	;fontcolor of listbox
	; Gui, TT_C3: Show, x0 y0	;for debugging purpose only
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiTrigTipsMenuDefC2(AmountOfRows, LongestString)
{
	global	;assume-global mode
	local  	vOutput := 0, vOutputX := 0, vOutputY := 0, vOutputW := 0, vOutputH := 0, OutputString := ""
		,	W_LB1 := 0, W_LB2 := 0, X_LB2 := 0, Y_LB2 := 0
		,	cListboxMargin := 4
	
	Loop Parse, LongestString	;exchange all letters into "w" which is the widest letter in latin alphabet (the worst case scenario)
		OutputString .= "w"		;the widest ordinary letter in alphabet
	V1_Gui("TT_C2: New", "+AlwaysOnTop -Caption +ToolWindow +HwndTT_C2Hwnd +Delimiter" . c_TextDelimiter)	;This trick changes delimiter for GuiControl,, ListBox from default "|" to that one
	V1_Gui("TT_C2: Margin", "0", "0")
	if (ini_ATEn)
	{
		if (ini_ATBgrCol = "custom")
			V1_Gui("TT_C2: Color", "", ini_ATBgrColCus)	;background of listbox
		else
			V1_Gui("TT_C2: Color", "", ini_ATBgrCol)	;background of listbox
		if (ini_ATTyFaceCol = "custom")		
			V1_Gui("TT_C2: Font", "s" . ini_ATTySize . A_Space . "c" . ini_ATTyFaceColCus, ini_ATTyFaceFont)
		else
			V1_Gui("TT_C2: Font", "s" . ini_ATTySize . A_Space . "c" . ini_ATTyFaceCol, ini_ATTyFaceFont)
	}
	else
	{
		if (ini_TTBgrCol = "custom")
			V1_Gui("TT_C2: Color", "", ini_TTBgrColCus)	;background of listbox
		else
			V1_Gui("TT_C2: Color", "", ini_TTBgrCol)	;background of listbox
		if (ini_TTTyFaceCol = "custom")		
			V1_Gui("TT_C2: Font", "s" . ini_TTTySize . A_Space . "c" . ini_TTTyFaceColCus, ini_TTTyFaceFont)
		else
			V1_Gui("TT_C2: Font", "s" . ini_TTTySize . A_Space . "c" . ini_TTTyFaceCol, ini_TTTyFaceFont)
	}

	V1_Gui("TT_C2: Add", "Text", "HwndIdTT_C2_T1 x0 y0", OutputString)
	V1_P := V1_ControlPos("Pos", IdTT_C2_T1), vOutputX := V1_P.X, vOutputY := V1_P.Y, vOutputW := V1_P.W, vOutputH := V1_P.H
	W_LB1 	:= vOutputW + cListboxMargin
	V1_Gui("TT_C2: Add", "Listbox", "HwndIdTT_C2_LB1 x0 y0" . A_Space . "r" . AmountOfRows . A_Space . "w" . W_LB1 + 4 . A_Space . "g" . "F_TTMenuStatic_Mouse")	;thanks to "g" it will not be a separate thread even upon mouse click
	V1_Gui("TT_C2: Add", "Text", "HwndIdTT_C2_T2 x0 y0", "W")	;the widest latin letter; unfortunately once set Text has width which can not be easily changed. Therefore it's easiest to add the next one to measure its width.
	V1_P := V1_ControlPos("Pos", IdTT_C2_T2), vOutputX := V1_P.X, vOutputY := V1_P.Y, vOutputW := V1_P.W, vOutputH := V1_P.H
	W_LB2 	:= vOutputW + cListboxMargin
	V1_P := V1_ControlPos("Pos", IdTT_C2_LB1), vOutputX := V1_P.X, vOutputY := V1_P.Y, vOutputW := V1_P.W, vOutputH := V1_P.H
	X_LB2 	:= vOutputX + vOutputW, Y_LB2	:= vOutputY
	V1_Gui("TT_C2: Add", "Listbox", "HwndIdTT_C2_LB2" . A_Space . "x" . X_LB2 . A_Space . "y" . Y_LB2 . A_Space . "r" . AmountOfRows . A_Space . "w" . W_LB2 + 4 . A_Space . "g" . "F_TTMenuStatic_Mouse")
	V1_GuiControl("Hide", IdTT_C2_T1)
	V1_GuiControl("Hide", IdTT_C2_T2)
	V1_GuiControl("Font", IdTT_C2_LB1)	;fontcolor of listbox
	V1_GuiControl("Font", IdTT_C2_LB2)	;fontcolor of listbox
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

F_GuiTrigTipsMenuDefC1(AmountOfRows, LongestString)
{
	global	;assume-global mode of operation
	local 	vOutput := 0, vOutputX := 0, vOutputY := 0, vOutputW := 0, vOutputH := 0, OutputString := ""
	
	Loop Parse, LongestString	;exchange all letters into "w" which is the widest letter in latin alphabet (the worst case scenario)
		OutputString .= "w"		;the widest ordinary letter in alphabet
	V1_Gui("TT_C1: New", "+AlwaysOnTop -Caption +ToolWindow +HwndTT_C1Hwnd +Delimiter" . c_TextDelimiter)	;This trick changes delimiter for GuiControl,, ListBox from default "|" to that one
	V1_Gui("TT_C1: Margin", "0", "0")
	if (ini_ATEn)
	{
		if (ini_ATBgrCol = "custom")
			V1_Gui("TT_C1: Color", "", ini_ATBgrColCus)	;background of listbox
		else
			V1_Gui("TT_C1: Color", "", ini_ATBgrCol)	;background of listbox
		if (ini_ATTyFaceCol = "custom")		
			V1_Gui("TT_C1: Font", "s" . ini_ATTySize . A_Space . "c" . ini_ATTyFaceColCus, ini_ATTyFaceFont)
		else
			V1_Gui("TT_C1: Font", "s" . ini_ATTySize . A_Space . "c" . ini_ATTyFaceCol, ini_ATTyFaceFont)
	}
	else
	{
		if (ini_TTBgrCol = "custom")
			V1_Gui("TT_C1: Color", "", ini_TTBgrColCus)	;background of listbox
		else
			V1_Gui("TT_C1: Color", "", ini_TTBgrCol)	;background of listbox
		if (ini_TTTyFaceCol = "custom")		
			V1_Gui("TT_C1: Font", "s" . ini_TTTySize . A_Space . "c" . ini_TTTyFaceColCus, ini_TTTyFaceFont)
		else
			V1_Gui("TT_C1: Font", "s" . ini_TTTySize . A_Space . "c" . ini_TTTyFaceCol, ini_TTTyFaceFont)
	}
	V1_Gui("TT_C1: Add", "Text", "x0 y0 HwndIdTT_C1_T1", OutputString)
	V1_P := V1_ControlPos("Pos", IdTT_C1_T1), vOutputX := V1_P.X, vOutputY := V1_P.Y, vOutputW := V1_P.W, vOutputH := V1_P.H
	V1_Gui("TT_C1: Add", "Listbox", "x0 y0 HwndIdTT_C1_LB1" . A_Space . "r" . AmountOfRows . A_Space . "w" . vOutputW + 4 . A_Space . "g" . "F_TTMenuStatic_Mouse")	;thanks to "g" it will not be a separate thread even upon mouse click
	V1_GuiControl("Hide", IdTT_C1_T1)
	V1_GuiControl("Font", IdTT_C1_LB1)	;fontcolor of listbox
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_TTMenu_Keyboard()	;this is separate, dedicated function to handle "interrupt" coming from "g" event
{
	global	;assume-global mode
	local	PressedKey := A_ThisHotkey, Temp1 := "", DynVarRef := ""
	static 	IsCursorPressed := false, IntCnt := 0, MenuMax := 0

	; OutputDebug, % A_ThisFunc . "`n"
	if (!ini_ATEn)
		return
	MenuMax 	:= a_Tips.Count
,	DynVarRef := "IdTT_C" . ini_TTCn . "_LB1"
	; OutputDebug, % "IntCnt:" . A_Space . IntCnt . "`n"

	Switch PressedKey, false
	{
		Case "^Down", "^Tab", "^WheelDown":
			V1_GuiControl("Choose", %DynVarRef%, ++IntCnt)
			IsCursorPressed := true
		Case "^Up", "+^Tab", "^WheelUp":
			V1_GuiControl("Choose", %DynVarRef%, (--IntCnt = 0) ? (IntCnt := 1) : IntCnt)
			IsCursorPressed := true
		Case "^Enter", "^MButton":
			PressedKey 		:= IntCnt
,			IsCursorPressed	:= false
,			IntCnt 			:= 0
	}

	if ((MenuMax = 1) and IsCursorPressed)
	{
		IntCnt := 1
		return
	}
	if (IsCursorPressed)
	{
		if (IntCnt > MenuMax)
		{
			IntCnt := MenuMax
			if (ini_MHSEn)
				F_PlayTone(ini_MHSF, ini_MHSD)
		}
		if (IntCnt = 1)
		{
			if (ini_MHSEn)
				F_PlayTone(ini_MHSF, ini_MHSD)
		}
		IsCursorPressed := false
		return
	}
	if (PressedKey > MenuMax) or (PressedKey = 0)
		return

	Temp1 := V1_GuiControlGet("", %DynVarRef%)
	if (ini_TTCn = 4)
		V1_WinActivate("ahk_id" PreviousWindowID)
	F_DestroyTriggerstringTips(ini_TTCn)
	; OutputDebug, % "Temp1:" . Temp1 . "|" . "v_Qinput:" . v_Qinput . "|" . "v_InputString:" . v_InputString . "|" . "`n"
	IsCursorPressed 	:= false
, 	IntCnt 			:= 0
, 	MenuMax 			:= 0
	F_BackFeed(Temp1)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiEvents()
{
	global ;assume-global mode
	local 	Window1X := 0, Window1Y := 0, Window1W := 0, Window1H := 0
		, 	Window2X := 0, Window2Y := 0, Window2W := 0, Window2H := 0
		, 	NewWinPosX := 0, NewWinPosY := 0

	if (WinExist("ahk_id" . HS3GuiHwnd) or WinExist("ahk_id" . HS4GuiHwnd))
		V1_P := V1_WinGetPos("A"), Window1X := V1_P.X, Window1Y := V1_P.Y, Window1W := V1_P.W, Window1H := V1_P.H
	V1_Gui("GuiEvents: Show", "Hide")
	
	DetectHiddenWindows(true)
	V1_P := V1_WinGetPos("ahk_id" . GuiEventsHwnd), Window2X := V1_P.X, Window2Y := V1_P.Y, Window2W := V1_P.W, Window2H := V1_P.H
	DetectHiddenWindows(false)
	if (Window1W)
	{
		NewWinPosX := Round(Window1X + (Window1W / 2) - (Window2W / 2))
	,	NewWinPosY := Round(Window1Y + (Window1H / 2) - (Window2H / 2))
		V1_Gui("GuiEvents: Show", "AutoSize" . A_Space . "x" . NewWinPosX . A_Space . "y" . NewWinPosY, A_ScriptName . ":" . A_Space . TransA["Events: signalling"])
	}
	else
		V1_Gui("GuiEvents: Show", "Center AutoSize", A_ScriptName . ":" . A_Space . TransA["Events: signalling"])

	F_GuiMain("Disabled")
	OnMessage(0x200, F_SliderTip)	;WM_MOUSEMOVE
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvTabs()	;tabs of the window "Events: signaling": controls with values, button Apply, button Close
{
	static	Tabs := Map("BH", ["R1,R2,R3,R4,R5,R6,R7,R8,S1,DDL1,S3", "B3", "B4"], "MH", ["R1,R2,R3,R4,DDL1,S2", "B2", "B3"], "UH", ["R1,R2,R3,R4,R5,R6,R7,R8,S1,DDL1,S3", "B3", "B4"]
		, "Tt", ["R1,R2,R3,R4,R5,R6,C1,C2,S1,S2,DDL1,DDL2", "B2", "B3"], "AT", ["R1,R2", "B2", "B3"], "SM", ["R1,R2", "B2", "B3"])
	return Tabs
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvForEachTab(Fn)
{
	local	Tab := ""
	for Tab in F_EvTabs()
		Fn(Tab)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvWatchChanges()
{
	global	;assume-global mode of operation
	local	Tab := "", Item := [], Name := "", Ctrl := ""
	for Tab, Item in F_EvTabs()
		loop parse, Item[1], ","
			Ctrl := GuiCtrlFromHwnd(IdEv%Tab%_%A_LoopField%), Ctrl.OnEvent(Ctrl.Type = "Radio" or Ctrl.Type = "CheckBox" ? "Click" : "Change", ((Name, *) => F_EvShowApply(Name)).Bind(Tab))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvState(Tab)	;all values which are displayed in a tab
{
	global	;assume-global mode of operation
	local	Text := ""
	loop parse, F_EvTabs()[Tab][1], ","
		Text .= V1_GuiControlGet("", IdEv%Tab%_%A_LoopField%) . "|"
	return Text
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvApplied(Tab)	;values of the tab are in use now
{
	global	a_EvApplied
	a_EvApplied[Tab] := F_EvState(Tab), F_EvShowApply(Tab)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvShowApply(Tab)	;button Apply is dimmed if there is nothing to be applied
{
	global	;assume-global mode of operation
	local	Apply := IdEv%Tab%_%F_EvTabs()[Tab][2]%, IsChanged := F_EvState(Tab) != (a_EvApplied.Has(Tab) ? a_EvApplied[Tab] : "")
	if (!IsChanged) and (DllCall("GetFocus", "Ptr") = Apply)	;keys would not work if a dimmed button was active
		V1_GuiControl("Focus", IdEv%Tab%_%F_EvTabs()[Tab][3]%)
	V1_GuiControl(IsChanged ? "Enable" : "Disable", Apply)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvNow(Name)	;value which is displayed now in the window "Events: signaling", e.g. "EvMH_S2". The variable of the same name gets it not before Submit, i.e. "Apply": thanks to that F_EvTab3 knows what was changed
{
	global	;assume-global mode of operation
	return V1_GuiControlGet("", Id%Name%)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SliderTip(wParam, lParam, Msg, Hwnd)	;the mouse was moved over a window of the application: value of the slider is displayed next to the cursor
{
	global	GuiEventsHwnd, HotstringDelay
	local	Ctrl := GuiCtrlFromHwnd(Hwnd)
	if (Ctrl and Ctrl.Type = "Slider")
		F_SliderTipUpdate(Hwnd), SetTimer(F_SliderTipUpdate, 100)
	else if (!WinExist("ahk_id" GuiEventsHwnd) and !WinExist("ahk_id" HotstringDelay))	;windows with sliders were closed
		OnMessage(0x200, F_SliderTip, 0)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SliderTipUpdate(Hwnd := 0)	;also called by timer: the value may be changed with the wheel or with keys, and the mouse may leave the slider
{
	static	Slider := 0, Previous := "", c_WhichToolTip := 20	;own number: other tooltips are not touched
	local	X := 0, Y := 0, Over := 0, Text := ""

	MouseGetPos(&X, &Y, , &Over, 2)
	if (Hwnd)
		Slider := Hwnd
	else if (Over != Slider)
	{
		SetTimer(, 0), ToolTip(, , , c_WhichToolTip), Previous := ""
		return
	}
	if (!GetKeyState("LButton", "P"))	;when the slider is dragged, Windows displays the value itself
		Text := SendMessage(0x400, 0, 0, Slider)	;TBM_GETPOS
	if (Text " " X " " Y != Previous)
		ToolTip(Text, , , c_WhichToolTip), Previous := Text " " X " " Y
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiMain(Parameter)	;Parameter := {"Enabled", "Disabled"}
{
	global ;assume-global mode
	Switch Parameter, false
	{
		Case "Enabled":
			if (WinExist("ahk_id" . HS3GuiHwnd))
				V1_Gui("HS3: -Disabled")
			if (WinExist("ahk_id" . HS4GuiHwnd))
				V1_Gui("HS4: -Disabled")

		Case "Disabled":
			if (WinExist("ahk_id" . HS3GuiHwnd))
				V1_Gui("HS3: +Disabled")
			if (WinExist("ahk_id" . HS4GuiHwnd))
				V1_Gui("HS4: +Disabled")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiEvents_CreateObjects()
{
	global ;assume-global mode
	;1. Prepare Gui
	V1_Gui("GuiEvents: New", "-Resize +HwndGuiEventsHwnd +Owner +OwnDialogs -MaximizeBox -MinimizeBox")	;+OwnDialogs: for tooltips.
	V1_Gui("GuiEvents: Margin", c_xmarg, c_ymarg)
	V1_Gui("GuiEvents: Color", c_WindowColor, c_ControlColor)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Tab3", "vEvTab3 gF_EvTab3", TransA["Basic hotstring is triggered"] . "|" . TransA["Menu hotstring is triggered"] . "|" . TransA["Undid the last hotstring"] . "|" . TransA["Triggerstring tips"] . "||" . TransA["Active triggerstring tips"] . "|" . TransA["Static triggerstring / hotstring menus"] . "|")
	V1_Gui("GuiEvents: Tab", TransA["Basic hotstring is triggered"])
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvBH_T1", TransA["Tooltip enable"] . ":")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvBH_T2", "ⓘ")
	T_TooltipEnable := F_ShowLongTooltip.bind(TransA["T_TooltipEnable"])
	V1_GuiControl("+g", IdEvBH_T2, T_TooltipEnable)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvBH_R1 vEvBH_R1R2 gF_EvBH_R1R2", TransA["yes"])
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvBH_R2 gF_EvBH_R1R2", TransA["no"])
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvBH_T15 0x7")	; horizontal line → black
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvBH_T3", TransA["Tooltip timeout"] . ":")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvBH_T4", "ⓘ")
	T_TooltipTimeout := F_ShowLongTooltip.bind(TransA["T_TooltipTimeout"])
	V1_GuiControl("+g", IdEvBH_T4, T_TooltipTimeout)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvBH_T5", TransA["Finite timeout?"])
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvBH_R3 vEvBH_R3R4 gF_EvBH_R3R4", TransA["yes"])
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvBH_R4 gF_EvBH_R3R4", TransA["no"])
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvBH_T6", TransA["If not finite, define tooltip timeout"] . ":")
	V1_Gui("GuiEvents: Add", "Slider", "HwndIdEvBH_S1 vEvBH_S1 gF_EvBH_S1 Line1 Page500 Range500-10000 TickInterval500 ToolTipBottom Buddy1EvBH_S1")	;, % EvBH_S1
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvBH_T7", TransA["Timeout value [ms]"] . ":" . A_Space . 10000)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvBH_T16 0x7")	; horizontal line → black
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvBH_T8", TransA["Tooltip position"] . ":")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvBH_T9", "ⓘ")
	T_TooltipPosition := F_ShowLongTooltip.bind(TransA["T_TooltipPosition"])
	V1_GuiControl("+g", IdEvBH_T9, T_TooltipPosition)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvBH_R5 vEvBH_R5R6", TransA["caret"])
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvBH_R6", TransA["cursor"])
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvBH_T17 0x7")	; horizontal line → black
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvBH_T10", TransA["Sound enable"] . "?")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvBH_T11", "ⓘ")
	T_SoundEnable := F_ShowLongTooltip.bind(TransA["T_SoundEnable"])
	V1_GuiControl("+g", IdEvBH_T11, T_SoundEnable)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvBH_R7 vEvBH_R7R8 gF_EvBH_R7R8", TransA["yes"])
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvBH_R8 gF_EvBH_R7R8", TransA["no"])
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvBH_T12", TransA["If sound is enabled, define it"]	. ":")
	V1_Gui("GuiEvents: Add", "DropDownList", "HwndIdEvBH_DDL1 vEvBH_DDL1 gF_EvBH_DDL1 AltSubmit r20", T_Sounds.List())	;88 notes of a piano
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvBH_T13", TransA["Sound frequency"] . A_Space . "[Hz]")
	V1_Gui("GuiEvents: Add", "Slider", "HwndIdEvBH_S3 vEvBH_S3 gF_EvBH_S3 Line1 Page50 Range50-2000 TickInterval50 ToolTipBottom Buddy1EvBH_S3")	;, % EvBH_S3
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvBH_T14", TransA["Sound duration [ms]"] . ":" . A_Space . "2000")
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvBH_B1 gF_EvBH_B1", TransA["Tooltip test"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvBH_B2 gF_EvBH_B2", TransA["Sound test"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvBH_B3 gF_EvBH_B3 +Default", TransA["Apply"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvBH_B4 gF_EvBH_B4", TransA["Close"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvBH_B5 gF_EvBH_B5", TransA["Cancel"])
	
	V1_Gui("GuiEvents: Tab", TransA["Menu hotstring is triggered"])
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvMH_T1", TransA["Menu position"] . ":")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvMH_T2", "ⓘ")
	T_HMenuPosition := F_ShowLongTooltip.bind(TransA["T_HMenuPosition"])
	V1_GuiControl("+g", IdEvMH_T2, T_HMenuPosition)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvMH_R1 vEvMH_R1R2", TransA["caret"])
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvMH_R2", TransA["cursor"])
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvMH_T3 0x7")	; horizontal line → black
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvMH_T4", TransA["Sound enable"] . "?")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvMH_T5", "ⓘ")
	T_SoundEnable := F_ShowLongTooltip.bind(TransA["T_SoundEnable"])
	V1_GuiControl("+g", IdEvMH_T5, T_SoundEnable)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvMH_R3 vEvMH_R3R4 gF_EvMH_R3R4", TransA["yes"])
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvMH_R4 gF_EvMH_R3R4", TransA["no"])
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvMH_T6", TransA["If sound is enabled, define it"]	. ":")
	V1_Gui("GuiEvents: Add", "DropDownList", "HwndIdEvMH_DDL1 vEvMH_DDL1 gF_EvMH_DDL1 AltSubmit r20", T_Sounds.List())	;88 notes of a piano
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvMH_T7", TransA["Sound frequency"] . A_Space . "[Hz]")
	V1_Gui("GuiEvents: Add", "Slider", "HwndIdEvMH_S2 vEvMH_S2 gF_EvMH_S2 Line1 Page50 Range50-2000 TickInterval50 ToolTipBottom Buddy1EvMH_S2")	;, % EvMH_S2
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvMH_T8", TransA["Sound duration [ms]"] . ":" . A_Space . "2000")
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvMH_B1 gF_EvMH_B1", TransA["Sound test"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvMH_B2 gF_EvMH_B2 +Default", TransA["Apply"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvMH_B3 gF_EvMH_B3", TransA["Close"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvMH_B4 gF_EvMH_B4", TransA["Cancel"])
	
	V1_Gui("GuiEvents: Tab", TransA["Undid the last hotstring"])
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvUH_T1", TransA["Tooltip enable"] . ":")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvUH_T2", "ⓘ")
	T_TooltipEnable := F_ShowLongTooltip.bind(TransA["T_TooltipEnable"])
	V1_GuiControl("+g", IdEvUH_T2, T_TooltipEnable)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvUH_R1 vEvUH_R1R2 gF_EvUH_R1R2", TransA["yes"])
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvUH_R2 gF_EvUH_R1R2", TransA["no"])
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvUH_T15 0x7")	; horizontal line → black
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvUH_T3", TransA["Tooltip timeout"] . ":")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvUH_T4", "ⓘ")
	T_TooltipTimeout := F_ShowLongTooltip.bind(TransA["T_TooltipTimeout"])
	V1_GuiControl("+g", IdEvUH_T4, T_TooltipTimeout)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvUH_T5", TransA["Finite timeout?"])
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvUH_R3 vEvUH_R3R4 gF_EvUH_R3R4", TransA["yes"])
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvUH_R4 gF_EvUH_R3R4", TransA["no"])
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvUH_T6", TransA["If not finite, define tooltip timeout"] . ":")
	V1_Gui("GuiEvents: Add", "Slider", "HwndIdEvUH_S1 vEvUH_S1 gF_EvUH_S1 Line1 Page500 Range500-10000 TickInterval500 ToolTipBottom Buddy1EvUH_S1")	;, % EvUH_S1
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvUH_T7", TransA["Timeout value [ms]"] . ":" . A_Space . 10000)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvUH_T16 0x7")	; horizontal line → black
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvUH_T8", TransA["Tooltip position"] . ":")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvUH_T9", "ⓘ")
	T_TooltipPosition := F_ShowLongTooltip.bind(TransA["T_TooltipPosition"])
	V1_GuiControl("+g", IdEvUH_T9, T_TooltipPosition)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvUH_R5 vEvUH_R5R6", TransA["caret"])
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvUH_R6", TransA["cursor"])
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvUH_T17 0x7")	; horizontal line → black
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvUH_T10", TransA["Sound enable"] . "?")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvUH_T11", "ⓘ")
	T_SoundEnable := F_ShowLongTooltip.bind(TransA["T_SoundEnable"])
	V1_GuiControl("+g", IdEvUH_T11, T_SoundEnable)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvUH_R7 vEvUH_R7R8 gF_EvUH_R7R8", TransA["yes"])
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvUH_R8 gF_EvUH_R7R8", TransA["no"])
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvUH_T12", TransA["If sound is enabled, define it"]	. ":")
	V1_Gui("GuiEvents: Add", "DropDownList", "HwndIdEvUH_DDL1 vEvUH_DDL1 gF_EvUH_DDL1 AltSubmit r20", T_Sounds.List())	;88 notes of a piano
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvUH_T13", TransA["Sound frequency"] . A_Space . "[Hz]")
	V1_Gui("GuiEvents: Add", "Slider", "HwndIdEvUH_S3 vEvUH_S3 gF_EvUH_S3 Line1 Page50 Range50-2000 TickInterval50 ToolTipBottom Buddy1EvUH_S3")	;, % EvUH_S3
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvUH_T14", TransA["Sound duration [ms]"] . ":" . A_Space . "2000")
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvUH_B1 gF_EvUH_B1", TransA["Tooltip test"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvUH_B2 gF_EvUH_B2", TransA["Sound test"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvUH_B3 gF_EvUH_B3 +Default", TransA["Apply"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvUH_B4 gF_EvUH_B4", TransA["Close"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvUH_B5 gF_EvUH_B5", TransA["Cancel"])
	
	V1_Gui("GuiEvents: Tab", TransA["Triggerstring tips"])
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T1", TransA["Tooltip enable"] . ":")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T2", "ⓘ")
	T_TriggerstringTips := F_ShowLongTooltip.bind(TransA["T_TriggerstringTips"])
	V1_GuiControl("+g", IdEvTt_T2, T_TriggerstringTips)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvTt_R1 vEvTt_R1R2 gF_EvTt_R1R2", TransA["yes"])
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvTt_R2 gF_EvTt_R1R2", TransA["no"])
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T3 0x7")	; horizontal line → black
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T4", TransA["Tooltip timeout"] . ":")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T5", "ⓘ")
	T_TooltipTimeout := F_ShowLongTooltip.bind(TransA["T_TooltipTimeout"])	
	V1_GuiControl("+g", IdEvTt_T5, T_TooltipTimeout)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T6", TransA["Finite timeout?"])
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvTt_R3 vEvTt_R3R4 gF_EvTt_R3R4", TransA["yes"])
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvTt_R4 gF_EvTt_R3R4", TransA["no"])
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T7", TransA["If not finite, define tooltip timeout"] . ":")
	V1_Gui("GuiEvents: Add", "Slider", "HwndIdEvTt_S1 vEvTt_S1 gF_EvTt_S1 Line1 Page500 Range500-10000 TickInterval500 ToolTipBottom Buddy1EvTt_S1")	;, % EvTt_S1
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T8", TransA["Timeout value [ms]"] . ":" . A_Space . 10000)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T9 0x7")	; horizontal line → black
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T10", TransA["Tooltip position"] . ":")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T11", "ⓘ")
	T_TooltipPosition := F_ShowLongTooltip.bind(TransA["T_TooltipPosition"])
	V1_GuiControl("+g", IdEvTt_T11, T_TooltipPosition)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvTt_R5 vEvTt_R5R6", TransA["caret"])
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvTt_R6", TransA["cursor"])
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T12 0x7")	; horizontal line → black
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T13", TransA["Sorting order"] . ":")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T14", "ⓘ")
	T_TtSortingOrder := F_ShowLongTooltip.bind(TransA["T_TtSortingOrder"])
	V1_GuiControl("+g", IdEvTt_T14, T_TtSortingOrder)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Checkbox", "HwndIdEvTt_C1 vEvTt_C1", TransA["Alphabetically"])
	V1_Gui("GuiEvents: Add", "Checkbox", "HwndIdEvTt_C2 vEvTt_C2", TransA["By length"])
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T15 0x7")	; horizontal line → black
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T16", TransA["Max. no. of shown tips"] . ":")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T17", "ⓘ")
	T_TtMaxNoOfTips := F_ShowLongTooltip.bind(TransA["T_TtMaxNoOfTips"])
	V1_GuiControl("+g", IdEvTt_T17, T_TtMaxNoOfTips)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Slider", "HwndIdEvTt_S2 vEvTt_S2 gF_EvTt_S2 Line1 Page1 Range1-25 TickInterval1 ToolTipBottom Buddy1EvTt_S2")	;, % EvTt_S2
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T18", "20")
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T19 0x7")	; horizontal line → black
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T20", TransA["Tips are shown after no. of characters"] . ":")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T21", "ⓘ")
	T_TtNoOfChars := F_ShowLongTooltip.bind(TransA["T_TtNoOfChars"])
	V1_GuiControl("+g", IdEvTt_T21, T_TtNoOfChars)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "DropDownList", "HwndIdEvTt_DDL1 vEvTt_DDL1 AltSubmit", "1|2|3|4|5")
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T22 0x7")	; horizontal line → black
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T23", TransA["Composition of triggerstring tips"] . ":")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T24", "ⓘ")
	T_TtComposition := F_ShowLongTooltip.bind(TransA["T_TtComposition"])
	V1_GuiControl("+g", IdEvTt_T24, T_TtComposition)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "DropDownList", "HwndIdEvTt_DDL2 vEvTt_DDL2 AltSubmit", TransA["Triggerstring tips"] . "|" . TransA["Triggerstring tips"] . A_Space . "+" . A_Space . TransA["Triggers"] . "|" . TransA["Triggerstring tips"] . A_Space . "+" . A_Space . TransA["Triggers"] . A_Space . "+" . A_Space . TransA["Hotstrings"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvTt_B1 gF_EvTt_B1", TransA["Tooltip test"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvTt_B2 gF_EvTt_B2 +Default", TransA["Apply"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvTt_B3 gF_EvTt_B3", TransA["Close"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvTt_B4 gF_EvTt_B4", TransA["Cancel"])
	
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvTt_T25", TransA["Triggerstring tips"] . A_Space . "+" . A_Space . TransA["Triggers"] . A_Space . "+" . A_Space . TransA["Hotstrings"])	;fake text, just to measure its width, but unfortunately as it cannot be deleted, it has to be shifted somewhere

	V1_Gui("GuiEvents: Tab", TransA["Active triggerstring tips"])
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvAT_T1", TransA["Active triggerstring tips"] . ":")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvAT_T2", "ⓘ")
	T_ATT1 := F_ShowLongTooltip.bind(TransA["T_ATT1"])
	V1_GuiControl("+g", IdEvAT_T2, T_ATT1)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvAT_R1 vEvAT_R1R2 gF_EvAT_R1R2", TransA["enable"])
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvAT_R2 gF_EvAT_R1R2", TransA["disable"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvAT_B1 gF_EvAT_B1", TransA["Tooltip test"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvAT_B2 gF_EvAT_B2 +Default", TransA["Apply"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvAT_B3 gF_EvAT_B3", TransA["Close"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvAT_B4 gF_EvAT_B4", TransA["Cancel"])
	
	V1_Gui("GuiEvents: Tab", TransA["Static triggerstring / hotstring menus"])
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvSM_T1", TransA["Static triggerstring / hotstring menus"] . ":")
	V1_Gui("GuiEvents: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("GuiEvents: Add", "Text", "HwndIdEvSM_T2", "ⓘ")
	T_SMT2 := F_ShowLongTooltip.bind(TransA["T_SMT2"])
	V1_GuiControl("+g", IdEvSM_T2, T_SMT2)
	V1_Gui("GuiEvents: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvSM_R1 vEvSM_R1R2 gF_EvSM_R1R2", TransA["enable"])
	V1_Gui("GuiEvents: Add", "Radio", "HwndIdEvSM_R2 gF_EvSM_R1R2", TransA["disable"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvSM_B1 gF_EvSM_B1", TransA["Preview"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvSM_B2 gF_EvSM_B2 +Default", TransA["Apply"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvSM_B3 gF_EvSM_B3", TransA["Close"])
	V1_Gui("GuiEvents: Add", "Button", "HwndIdEvSM_B4 gF_EvSM_B4", TransA["Cancel"])
	F_EvWatchChanges()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_DestroySubGui(WhatGuiToDestroy)
{
     global ;assume-global mode of operation
	F_GuiMain("Enabled")	;Parameter := {"Enabled", "Disabled"}
	V1_Gui(WhatGuiToDestroy . ":" . A_Space . "Destroy")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvTab3()
{
	global ;assume-global mode of operation
	static PreviousEvTab3 	:= ""                            
		, PreviousEvBH_R1R2 := ""
		, PreviousEvBH_R3R4 := ""
		, PreviousEvBH_R5R6 := ""
		, PreviousEvBH_R7R8 := ""
		, PreviousEvBH_S1 	:= ""
		, PreviousEvBH_DDL1 	:= ""
		, PreviousEvBH_S3 	:= ""
		, PreviousEvMH_R1R2 := ""
		, PreviousEvMH_R3R4 := ""
		, PreviousEvMH_DDL1 	:= ""
		, PreviousEvMH_S2 	:= ""
		, PreviousEvUH_R1R2 := ""
		, PreviousEvUH_R3R4 := ""
		, PreviousEvUH_R5R6 := ""
		, PreviousEvUH_R7R8 := ""
		, PreviousEvUH_S1 	:= ""
		, PreviousEvUH_DDL1 	:= ""
		, PreviousEvUH_S3 	:= ""
		, PreviousEvTt_R1R2 := ""
		, PreviousEvTt_R3R4 := ""
		, PreviousEvTt_R5R6 := ""
		, PreviousEvTt_C1 	:= ""
		, PreviousEvTt_C2 	:= ""
		, PreviousEvTt_S1 	:= ""
		, PreviousEvTt_S2 	:= ""
		, PreviousEvTt_DDL1 := ""
		, PreviousEvTt_DDL2 := ""
		, PreviousEvAT_R1R2 := ""
		, PreviousEvSM_R1R2 := ""	;SM = Static Menus (triggerstring and hotstring)

	; Gui, GuiEvents: Submit, NoHide	;Loads EvTab3 with current value 
	PreviousEvTab3 	:= EvTab3
, 	PreviousEvBH_R1R2 	:= EvBH_R1R2
, 	PreviousEvBH_R3R4 	:= EvBH_R3R4
, 	PreviousEvBH_R5R6 	:= EvBH_R5R6
, 	PreviousEvBH_R7R8 	:= EvBH_R7R8
, 	PreviousEvBH_S1 	:= EvBH_S1
, 	PreviousEvBH_DDL1 	:= EvBH_DDL1
, 	PreviousEvBH_S3 	:= EvBH_S3
, 	PreviousEvMH_R1R2 	:= EvMH_R1R2
, 	PreviousEvMH_R3R4 	:= EvMH_R3R4
, 	PreviousEvMH_DDL1 	:= EvMH_DDL1
, 	PreviousEvMH_S2 	:= EvMH_S2
, 	PreviousEvUH_R1R2 	:= EvUH_R1R2
, 	PreviousEvUH_R3R4 	:= EvUH_R3R4
, 	PreviousEvUH_R5R6 	:= EvUH_R5R6
, 	PreviousEvUH_R7R8 	:= EvUH_R7R8
, 	PreviousEvUH_S1 	:= EvUH_S1
, 	PreviousEvUH_DDL1 	:= EvUH_DDL1
, 	PreviousEvUH_S3 	:= EvUH_S3
, 	PreviousEvTt_R1R2 	:= EvTt_R1R2
, 	PreviousEvTt_R3R4 	:= EvTt_R3R4
, 	PreviousEvTt_R5R6 	:= EvTt_R5R6
, 	PreviousEvTt_C1 	:= EvTt_C1
, 	PreviousEvTt_C2 	:= EvTt_C2
, 	PreviousEvTt_S1 	:= EvTt_S1
, 	PreviousEvTt_S2 	:= EvTt_S2
, 	PreviousEvTt_DDL1 	:= EvTt_DDL1
, 	PreviousEvTt_DDL2 	:= EvTt_DDL2
, 	PreviousEvAT_R1R2 	:= EvAT_R1R2
, 	PreviousEvSM_R1R2 	:= EvSM_R1R2	;SM = Static Menus (triggerstring and hotstring)
	
	; OutputDebug, % "EvTab3:" . EvTab3 . A_Space . "PreviousEvTab3:" . PreviousEvTab3 . "`n"
	F_EvUpdateTab()
	if (EvTab3 != PreviousEvTab3)
	{
		Switch PreviousEvTab3, false
		{
			Case TransA["Basic hotstring is triggered"]:
				if (EvBH_R1R2 != PreviousEvBH_R1R2) or (EvBH_R3R4 != PreviousEvBH_R3R4) or (EvBH_R5R6 != PreviousEvBH_R5R6) or (EvBH_R7R8 != PreviousEvBH_R7R8) or (EvBH_S1 != PreviousEvBH_S1) or (EvBH_DDL1 != PreviousEvBH_DDL1) or (EvBH_S3 != PreviousEvBH_S3)
				{
					V1_MsgBox("68", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["You've changed at least one configuration parameter, but didn't yet apply it."] . A_Space . TransA["If you don't apply it, previous changes will be lost."] . "`n`n" . TransA["Do you wish to apply your changes?"])
					if (V1_MsgResult = "Yes")
					{
						F_EvBH_B3()	;Apply changes
						F_EvUpdateTab()
					}
					if (V1_MsgResult = "No")	;restore previous values to each GuiControl
					{
						if (EvBH_R1R2 != PreviousEvBH_R1R2)
						{
							Switch PreviousEvBH_R1R2, false	
							{
								Case 1: V1_GuiControl("", IdEvBH_R1, "1")
								Case 2: V1_GuiControl("", IdEvBH_R2, "1")
							}
						}
						if (EvBH_R3R4 != PreviousEvBH_R3R4)
						{
							Switch PreviousEvBH_R3R4, false
							{
								Case 1: V1_GuiControl("", IdEvBH_R3, "1")
								Case 2: V1_GuiControl("", IdEvBH_R4, "1")
							}
						}
						if (EvBH_R5R6 != PreviousEvBH_R5R6)
						{
							Switch PreviousEvBH_R5R6, false
							{
								Case 1: V1_GuiControl("", IdEvBH_R5, "1")
								Case 2: V1_GuiControl("", IdEvBH_R6, "1")
							}
						}
						if (EvBH_R7R8 != PreviousEvBH_R7R8)
						{
							Switch PreviousEvBH_R7R8, false
							{
								Case 1: V1_GuiControl("", IdEvBH_R7, "1")
								Case 2: V1_GuiControl("", IdEvBH_R8, "1")
							}
						}
						if (EvBH_S1 != PreviousEvBH_S1)
							V1_GuiControl("", IdEvBH_S1, PreviousEvBH_S1)
						if (EvBH_DDL1 != PreviousEvBH_DDL1)
							V1_GuiControl("Choose", IdEvBH_DDL1, PreviousEvBH_DDL1)
						if (EvBH_S3 != PreviousEvBH_S3)
							V1_GuiControl("", IdEvBH_S3, PreviousEvBH_S3)
					}
				}
				else
				{
					F_EvUpdateTab()
				}
				PreviousEvTab3 := EvTab3
			
			Case TransA["Menu hotstring is triggered"]:
				if (EvMH_R1R2 != PreviousEvMH_R1R2) or (EvMH_R3R4 != PreviousEvMH_R3R4) or (EvMH_DDL1 != PreviousEvMH_DDL1) or (EvMH_S2 != PreviousEvMH_S2)
				{
					V1_MsgBox("68", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["You've changed at least one configuration parameter, but didn't yet apply it."] . A_Space . TransA["If you don't apply it, previous changes will be lost."] . "`n`n" . TransA["Do you wish to apply your changes?"])
					if (V1_MsgResult = "Yes")
					{
						F_EvMH_B2()	;Apply changes
						F_EvUpdateTab()
					}
					if (V1_MsgResult = "No")	;restore previous values to each GuiControl
					{
						if (EvMH_R1R2 != PreviousEvMH_R1R2)
						{
							Switch PreviousEvMH_R1R2, false
							{
								Case 1: V1_GuiControl("", IdEvMH_R1, "1")
								Case 2: V1_GuiControl("", IdEvMH_R2, "1")
							}
						}
						if (EvMH_R3R4 != PreviousEvMH_R3R4)
						{
							Switch PreviousEvMH_R3R4, false
							{
								Case 1: V1_GuiControl("", IdEvMH_R3, "1")
								Case 2: V1_GuiControl("", IdEvMH_R4, "1")
							}
						}
						if (EvMH_DDL1 != PreviousEvMH_DDL1)
							V1_GuiControl("Choose", IdEvMH_DDL1, PreviousEvMH_DDL1)
						if (EvMH_S2 != PreviousEvMH_S2)
							V1_GuiControl("", IdEvMH_S2, PreviousEvMH_S2)
					}			
				}
				else
				{
					F_EvUpdateTab()
				}
				PreviousEvTab3 := EvTab3
			
			Case TransA["Undid the last hotstring"]:
				if (EvUH_R1R2 != PreviousEvUH_R1R2) or (EvUH_R3R4 != PreviousEvUH_R3R4) or (EvUH_R5R6 != PreviousEvUH_R5R6) or (EvUH_R7R8 != PreviousEvUH_R7R8) or (EvUH_S1 != PreviousEvUH_S1) or (EvUH_DDL1 != PreviousEvUH_DDL1) or (EvUH_S3 != PreviousEvUH_S3)
				{
					V1_MsgBox("68", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["You've changed at least one configuration parameter, but didn't yet apply it."] . A_Space . TransA["If you don't apply it, previous changes will be lost."] . "`n`n" . TransA["Do you wish to apply your changes?"])
					if (V1_MsgResult = "Yes")
					{
						F_EvUH_B3() ;Apply changes
						F_EvUpdateTab()
					}
					if (V1_MsgResult = "No")	;restore previous values to each GuiControl
					{
						if (EvUH_R1R2 != PreviousEvUH_R1R2)
						{
							Switch PreviousEvUH_R1R2, false
							{
								Case 1: V1_GuiControl("", IdEvUH_R1, "1")
								Case 2: V1_GuiControl("", IdEvUH_R2, "1")
							}
						}
						if (EvUH_R3R4 != PreviousEvUH_R3R4)
						{
							Switch PreviousEvUH_R3R4, false
							{
								Case 1: V1_GuiControl("", IdEvUH_R3, "1")
								Case 2: V1_GuiControl("", IdEvUH_R4, "1")
							}
						}
						if (EvUH_R5R6 != PreviousEvUH_R5R6)
						{
							Switch PreviousEvUH_R5R6, false
							{
								Case 1: V1_GuiControl("", IdEvUH_R5, "1")
								Case 2: V1_GuiControl("", IdEvUH_R6, "1")
							}
						}
						if (EvUH_R7R8 != PreviousEvUH_R7R8)
						{
							Switch PreviousEvUH_R7R8, false
							{
								Case 1: V1_GuiControl("", IdEvUH_R7, "1")
								Case 2: V1_GuiControl("", IdEvUH_R8, "1")
							}
						}
						if (EvUH_S1 != PreviousEvUH_S1)
							V1_GuiControl("", IdEvUH_S1, PreviousEvUH_S1)
						if (EvUH_DDL1 != PreviousEvUH_DDL1)
							V1_GuiControl("Choose", IdEvUH_DDL1, PreviousEvUH_DDL1)
						if (EvUH_S3 != PreviousEvUH_S3)
							V1_GuiControl("", IdEvUH_S3, PreviousEvUH_S3)
					}			
				}
				else
				{
					F_EvUpdateTab()
				}
				PreviousEvTab3 := EvTab3
			
			Case TransA["Triggerstring tips"]:
				if (EvTt_R1R2 != PreviousEvTt_R1R2) or (EvTt_R3R4 != PreviousEvTt_R3R4) or (EvTt_R5R6 != PreviousEvTt_R5R6) or (EvTt_C1 != PreviousEvTt_C1) or (EvTt_C2 != PreviousEvTt_C2) or (EvTt_S1 != PreviousEvTt_S1) or (EvTt_S2 != PreviousEvTt_S2) or (EvTt_DDL1 != PreviousEvTt_DDL1) or (EvTt_DDL2 != PreviousEvTt_DDL2)
				{
					V1_MsgBox("68", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["You've changed at least one configuration parameter, but didn't yet apply it."] . A_Space . TransA["If you don't apply it, previous changes will be lost."] . "`n`n" . TransA["Do you wish to apply your changes?"])
					if (V1_MsgResult = "Yes")
					{
						F_EvTt_B2() ;Apply changes
						F_EvUpdateTab()
					}
					if (V1_MsgResult = "No")	;restore previous values to each GuiControl
					{
						if (EvTt_R1R2 != PreviousEvTt_R1R2)
						{
							Switch PreviousEvTt_R1R2, false
							{
								Case 1: V1_GuiControl("", IdEvTt_R1, "1")
								Case 2: V1_GuiControl("", IdEvTt_R2, "1")
							}
						}
						if (EvTt_R3R4 != PreviousEvTt_R3R4)
						{
							Switch PreviousEvTt_R3R4, false
							{
								Case 1: V1_GuiControl("", IdEvTt_R3, "1")
								Case 2: V1_GuiControl("", IdEvTt_R4, "1")
							}
						}
						if (EvTt_R5R6 != PreviousEvTt_R5R6)
						{
							Switch PreviousEvTt_R5R6, false
							{
								Case 1: V1_GuiControl("", IdEvTt_R5, "1")
								Case 2: V1_GuiControl("", IdEvTt_R6, "1")
							}
						}
						if (EvTt_C1 != PreviousEvTt_C1)
						{
							Switch PreviousEvTt_C1, false
							{
								Case 0: V1_GuiControl("", IdEvTt_C1, "0")
								Case 1: V1_GuiControl("", IdEvTt_C1, "1")
							}
						}
						if (EvTt_C2 != PreviousEvTt_C2)
						{
							Switch PreviousEvTt_C2, false
							{
								Case 0: V1_GuiControl("", IdEvTt_C2, "0")
								Case 1: V1_GuiControl("", IdEvTt_C2, "1")
							}
						}
						if (EvTt_S1 != PreviousEvTt_S1)
							V1_GuiControl("", IdEvTt_S1, PreviousEvTt_S1)
						if (EvTt_S2 != PreviousEvTt_S2)
							V1_GuiControl("", IdEvTt_S2, PreviousEvTt_S2)
						if (EvTt_DDL1 != PreviousEvTt_DDL1)
							V1_GuiControl("ChooseString", IdEvTt_DDL1, PreviousEvTt_S2)
						if (EvTt_DDL2 != PreviousEvTt_DDL2)
							V1_GuiControl("ChooseString", IdEvTt_DDL2, PreviousEvTt_S2)
					}			
				}
				else
				{
					F_EvUpdateTab()
				}
				PreviousEvTab3 := EvTab3
			
			Case TransA["Active triggerstring tips"]:
				if (EvAT_R1R2 != PreviousEvAT_R1R2)
				{
					V1_MsgBox("68", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["You've changed at least one configuration parameter, but didn't yet apply it."] . A_Space . TransA["If you don't apply it, previous changes will be lost."] . "`n`n" . TransA["Do you wish to apply your changes?"])
					if (V1_MsgResult = "Yes")
					{
						F_EvAT_B2() ;Apply changes
						F_EvUpdateTab()
					}
					if (V1_MsgResult = "No")	;restore previous values to each GuiControl
					{ 
						if (EvAT_R1R2 != PreviousEvAT_R1R2)
						{
							Switch PreviousEvAT_R1R2, false
							{
								Case 1: V1_GuiControl("", IdEvAT_R1, "1")
								Case 2: V1_GuiControl("", IdEvAT_R2, "1")
							}
						}
					}			
				}
				else
				{
					F_EvUpdateTab()
				}
				PreviousEvTab3 := EvTab3
			
			Case TransA["Static triggerstring / hotstring menus"]:
				if (EvSM_R1R2 != PreviousEvSM_R1R2)
				{
					V1_MsgBox("68", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["You've changed at least one configuration parameter, but didn't yet apply it."] . A_Space . TransA["If you don't apply it, previous changes will be lost."] . "`n`n" . TransA["Do you wish to apply your changes?"])
					if (V1_MsgResult = "Yes")
					{
						F_EvSM_B2() ;Apply changes
						F_EvUpdateTab()
					}
					if (V1_MsgResult = "No")	;restore previous values to each GuiControl
					{
						if (EvSM_R1R2 != PreviousEvSM_R1R2)
						{
							Switch PreviousEvSM_R1R2, false
							{
								Case 1: V1_GuiControl("", IdEvSM_R1, "1")
								Case 2: V1_GuiControl("", IdEvSM_R2, "1")
							}
						}
					}			
				}
				else
				{
					F_EvUpdateTab()
				}
				PreviousEvTab3 := EvTab3
		}
	}
	F_EvForEachTab(F_EvShowApply)	;values could be restored
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

F_EvUpdateTab()
{
	global ;assume-global mode
	Switch EvTab3, false
	{
		Case TransA["Basic hotstring is triggered"]:
			V1_GuiControl("+Default", IdEvBH_B3)	;default button Apply
			Switch EvSM_R1R2, false
			{
				Case 1:	;enable
				V1_GuiControl("Disable", IdEvBH_T1)
				V1_GuiControl("Disable", IdEvBH_T2)
				V1_GuiControl("Disable", IdEvBH_R1)
				V1_GuiControl("Disable", IdEvBH_R2)
				V1_GuiControl("Disable", IdEvBH_T3)
				V1_GuiControl("Disable", IdEvBH_T4)
				V1_GuiControl("Disable", IdEvBH_T5)
				V1_GuiControl("Disable", IdEvBH_R3)
				V1_GuiControl("Disable", IdEvBH_R4)
				V1_GuiControl("Disable", IdEvBH_T6)
				V1_GuiControl("Disable", IdEvBH_S1)
				V1_GuiControl("Disable", IdEvBH_T7)
				V1_GuiControl("Disable", IdEvBH_T8)
				V1_GuiControl("Disable", IdEvBH_T9)
				V1_GuiControl("Disable", IdEvBH_R5)
				V1_GuiControl("Disable", IdEvBH_R6)
				V1_GuiControl("Disable", IdEvMH_T1)
				V1_GuiControl("Disable", IdEvMH_T2)
				V1_GuiControl("Disable", IdEvMH_R1)
				V1_GuiControl("Disable", IdEvMH_R2)

				Case 2:	;disable
				V1_GuiControl("Enable", IdEvBH_T1)
				V1_GuiControl("Enable", IdEvBH_T2)
				V1_GuiControl("Enable", IdEvBH_R1)
				V1_GuiControl("Enable", IdEvBH_R2)
				V1_GuiControl("Enable", IdEvBH_T3)
				V1_GuiControl("Enable", IdEvBH_T4)
				V1_GuiControl("Enable", IdEvBH_T5)
				V1_GuiControl("Enable", IdEvBH_R3)
				V1_GuiControl("Enable", IdEvBH_R4)
				V1_GuiControl("Enable", IdEvBH_T6)
				V1_GuiControl("Enable", IdEvBH_S1)
				V1_GuiControl("Enable", IdEvBH_T7)
				V1_GuiControl("Enable", IdEvBH_T8)
				V1_GuiControl("Enable", IdEvBH_T9)
				V1_GuiControl("Enable", IdEvBH_R5)
				V1_GuiControl("Enable", IdEvBH_R6)
				F_EvBH_R1R2()
				F_EvBH_R3R4()
				F_EvBH_R7R8()
				F_EvBH_S1()
				F_EvBH_S3()
			}
		Case TransA["Menu hotstring is triggered"]:
			V1_GuiControl("+Default", IdEvMH_B2)	;default button Apply
			Switch EvSM_R1R2, false
			{
				Case 1:	;enable
				V1_GuiControl("Disable", IdEvMH_T1)
				V1_GuiControl("Disable", IdEvMH_T2)
				V1_GuiControl("Disable", IdEvMH_R1)
				V1_GuiControl("Disable", IdEvMH_R2)

				Case 2:	;disable
				V1_GuiControl("Enable", IdEvMH_T1)
				V1_GuiControl("Enable", IdEvMH_T2)
				V1_GuiControl("Enable", IdEvMH_R1)
				V1_GuiControl("Enable", IdEvMH_R2)
				F_EvMH_R3R4()
				F_EvMH_S2()
			}
		Case TransA["Undid the last hotstring"]:
			V1_GuiControl("+Default", IdEvUH_B3)	;default button Apply
			F_EvUH_R1R2()
			F_EvUH_R3R4()
			F_EvUH_R7R8()
			F_EvUH_S1()
			F_EvUH_S3()
		Case TransA["Triggerstring tips"]:
			V1_GuiControl("+Default", IdEvTt_B2)	;default button Apply
			F_EvTt_R1R2()
			F_EvTt_R3R4()
			F_EvTt_S1()
			F_EvTt_S2()
		Case TransA["Active triggerstring tips"]:
			V1_GuiControl("+Default", IdEvAT_B2)	;default button Apply
			F_EvSM_R1R2()
		Case TransA["Static triggerstring / hotstring menus"]:
			V1_GuiControl("+Default", IdEvSM_B2)	;default button Apply
			F_EvAT_R1R2()
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvSM_B4()	;static menus, button Cancel
{
	global ;assume-global mode
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
     V1_Gui("GuiEvents: Hide")
	F_GuiMain("Enabled")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvSM_B2()	;static menus, button Apply
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit", "NoHide")
	Switch EvSM_R1R2, false	;static triggerstring / hostring menu enable / disable
	{
		Case 1:	;enable
			Switch ini_TTCn, false	;previous value of ini_TTCn
			{
				Case 1: V1_Gui("TT_C1:		Destroy")
				Case 2: V1_Gui("TT_C2:		Destroy")
				Case 3: V1_Gui("TT_C3:		Destroy")
			}
			ini_TTCn := 4	;enable
			F_GuiTrigTipsMenuDefC4()	
		Case 2:	;disable: 
			V1_Gui("TT_C4:		Destroy")
			ini_TTCn := 2	; default value: Composition of triggerstring tips = Triggerstring tips + triggers
	}
	V1_IniWrite(ini_TTCn, ini_HADConfig, "Event_TriggerstringTips", "TTCn")
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
	F_EvApplied("SM")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvSM_B3()	;static menus, button Close
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit")
	Switch EvSM_R1R2, false	;static triggerstring / hostring menu enable / disable
	{
		Case 1:	;enable
			Switch ini_TTCn, false	;previous value of ini_TTCn
			{
				Case 1: V1_Gui("TT_C1:		Destroy")
				Case 2: V1_Gui("TT_C2:		Destroy")
				Case 3: V1_Gui("TT_C3:		Destroy")
			}
			ini_TTCn := 4	;enable
			F_GuiTrigTipsMenuDefC4()	
		Case 2:	;disable: 
			V1_Gui("TT_C4:		Destroy")
			ini_TTCn := 2	; default value: Composition of triggerstring tips = Triggerstring tips + triggers
	}
	V1_IniWrite(ini_TTCn, ini_HADConfig, "Event_TriggerstringTips", "TTCn")
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
	V1_Gui("GuiEvents: Hide")
	F_GuiMain("Enabled")
	F_EvApplied("SM")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvSM_B1()	;static menus, button Preview	
{
	global ;assume-global mode
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvSM_R1R2()
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit", "NoHide")
	;OutputDebug, % "EvTt_R1R2 after submit:" . A_Tab . EvTt_R1R2
	Switch EvSM_R1R2, false
	{
		Case 1:	;static triggering / hotstring menu Enable
			V1_GuiControl("Disable", IdEvTt_R1)
			V1_GuiControl("Disable", IdEvTt_R2)
			V1_GuiControl("Disable", IdEvTt_T6)
			V1_GuiControl("Disable", IdEvTt_R3)
			V1_GuiControl("Disable", IdEvTt_R4)
			V1_GuiControl("Disable", IdEvTt_T7)
			V1_GuiControl("Disable", IdEvTt_S1)
			V1_GuiControl("Disable", IdEvTt_T8)
			V1_GuiControl("Disable", IdEvTt_R5)
			V1_GuiControl("Disable", IdEvTt_R6)
			V1_GuiControl("Disable", IdEvTt_DDL2)
			V1_GuiControl("Disable", IdEvMH_R1)
			V1_GuiControl("Disable", IdEvMH_R2)
		Case 2:	;static triggering / hotstring menu Disable
			V1_GuiControl("Enable", IdEvTt_R1)
			V1_GuiControl("Enable", IdEvTt_R2)
			V1_GuiControl("Enable", IdEvTt_T6)
			V1_GuiControl("Enable", IdEvTt_R3)
			V1_GuiControl("Enable", IdEvTt_R4)
			V1_GuiControl("Enable", IdEvTt_T7)
			V1_GuiControl("Enable", IdEvTt_S1)
			V1_GuiControl("Enable", IdEvTt_T8)
			V1_GuiControl("Enable", IdEvTt_R5)
			V1_GuiControl("Enable", IdEvTt_R6)
			V1_GuiControl("Enable", IdEvTt_DDL2)
			V1_GuiControl("Enable", IdEvMH_R1)
			V1_GuiControl("Enable", IdEvMH_R2)
	}
}	
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvAT_B4()	;Event Active Triggerstring Tips Button Cancel
{
	global ;assume-global mode
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
	V1_Gui("GuiEvents: Hide")
	F_GuiMain("Enabled")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvAT_B2()	;Event Active Triggerstring Tips Button Apply
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit", "NoHide")
	Switch EvAT_R1R2, false	;Tooltip enable
	{
		Case 1:	ini_ATEn := true
		Case 2:	ini_ATEn := false
	}
	V1_IniWrite(ini_ATEn, ini_HADConfig, "Event_ActiveTriggerstringTips", "ATEn")
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
	if (ini_TTCn = 4)		;static triggerstring / hotstring GUI 
	{
		V1_Gui("TT_C4: Destroy")
		F_GuiTrigTipsMenuDefC4()
	}
	F_EvApplied("AT")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvAT_B3()	;Event Active Triggerstring Tips Button Close
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit")
	Switch EvAT_R1R2, false	;Tooltip enable
	{
		Case 1:	ini_ATEn := true
		Case 2:	ini_ATEn := false
	}
	V1_IniWrite(ini_ATEn, ini_HADConfig, "Event_ActiveTriggerstringTips", "ATEn")
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
     V1_Gui("GuiEvents: Hide")
	F_GuiMain("Enabled")
	if (ini_TTCn = 4)		;static triggerstring / hotstring GUI 
	{
		V1_Gui("TT_C4: Destroy")
		F_GuiTrigTipsMenuDefC4()
	}
	F_EvApplied("AT")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvAT_B1()	;Event Active Triggerstring Tips Button Tooltip test
{
	global ;assume-global mode
	local BinParameter := 0, a_Tips := []
	V1_Gui("GuiEvents: Submit", "NoHide")
	Switch EvAT_R1R2, false
	{
		Case 1: BinParameter := 1
		Case 2: BinParameter := 0
	}
	Loop EvTt_S2
	{
		if (A_Index = 1)
			a_Tips[A_Index] := "A" . Chr(65 + EvTt_S2 - A_Index) . A_Space . "Demo" . A_Space . A_Index
		else
			a_Tips[A_Index] := Chr(65 + EvTt_S2 - A_Index) . A_Space . "Demo" . A_Space . A_Index
	}
	F_Sort_a_Triggers(&a_Tips, EvTt_C1, EvTt_C2)
	F_ShowTriggerstringTips2(a_Tips, a_TipsOpt, a_TipsEnDis, a_TipsHS, ini_TTCn)
	if ((EvTt_R1R2 = 1) and (EvTt_R3R4 = 1))
		SetTimer(TurnOff_Ttt,"-" . EvTt_S1)	 ;, 200 ;Priority = 200 to avoid conflicts with other threads 
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvAT_R1R2()	;Ev = Event, AT = Active Triggerstring, R1R2 = Radio no. 1 and Radio no. 2
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit", "NoHide")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvTt_B1()	;Event Tooltip (is triggered) Button Tooltip test 
{
	global ;assume-global mode of operation
	local a_Tips 		:= []
		, a_TipsOpt	:= []	;collect withing global array a_TipsOpt subset from full set a_Options; next it will be used to show triggering character in F_ShowTriggerstringTips2()
		, a_TipsEnDis	:= []
		, a_TipsHS	:= []	;HS = Hotstrings
		, a_Combined	:= []
	
	V1_Gui("GuiEvents: Submit", "NoHide")
	if (EvTt_R1R2 = 1)
	{
		Loop EvTt_S2
		{
			if (A_Index = 1)
			{
				a_Tips[A_Index] 		:= "A" . Chr(65 + EvTt_S2 - A_Index) . A_Space . "Demo" . A_Space . A_Index
				, a_TipsOpt[A_Index] 	:= "C"
				, a_TipsEnDis[A_Index]	:= "Dis"
				, a_TipsHS[A_Index]		:= "Ex HotString" . A_Index
			}
			else
			{
				a_Tips[A_Index] 		:= Chr(65 + EvTt_S2 - A_Index) . A_Space . "Demo" . A_Space . A_Index
				, a_TipsOpt[A_Index]	:= "*"
				, a_TipsEnDis[A_Index]	:= "En"
				, a_TipsHS[A_Index]		:= "Ex HotString" . A_Index
			}
			a_Combined[A_Index]			:= a_Tips[A_Index] . c_TextDelimiter . a_TipsOpt[A_Index] . c_TextDelimiter . a_TipsEnDis[A_Index] . c_TextDelimiter . a_TipsHS[A_Index]
		}
		F_Sort_a_Triggers(&a_Combined, EvTt_C1, EvTt_C2)
		F_ShowTriggerstringTips2(a_Tips, a_TipsOpt, a_TipsEnDis, a_TipsHS, EvTt_DDL2)
		if ((EvTt_R1R2 = 1) and (EvTt_R3R4 = 1))
			SetTimer(TurnOff_Ttt,"-" . EvTt_S1)	 ;, 200 ;Priority = 200 to avoid conflicts with other threads 
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvTt_B2()	;Event Tooltip (is triggered) Button Apply
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit", "NoHide")
	Switch EvTt_R1R2, false	;Tooltip enable
	{
		Case 1:	ini_TTTtEn := true
		Case 2:	ini_TTTtEn := false
	}
	F_ResumeTips()
	Switch EvTt_R3R4, false	;Finite timeout
	{
		Case 1:	ini_TTTD := EvTt_S1
		Case 2:	ini_TTTD := 0
	}
	Switch EvTt_R5R6, false	;Tooltip position
	{
		Case 1:	ini_TTTP := 1
		Case 2:	ini_TTTP := 2
	}
	ini_TipsSortAlphabetically := EvTt_C1, ini_TipsSortByLength := EvTt_C2, ini_MNTT := EvTt_S2,	ini_TASAC := EvTt_DDL1,	ini_TTCn := EvTt_DDL2
	V1_IniWrite(ini_TTTtEn, ini_HADConfig, "Event_TriggerstringTips", "TTTtEn")
	V1_IniWrite(ini_TTTD, ini_HADConfig, "Event_TriggerstringTips", "TTTD")
	V1_IniWrite(ini_TTTP, ini_HADConfig, "Event_TriggerstringTips", "TTTP")
	V1_IniWrite(ini_TipsSortAlphabetically, ini_HADConfig, "Event_TriggerstringTips", "TipsSortAlphabetically")
	V1_IniWrite(ini_TipsSortByLength, ini_HADConfig, "Event_TriggerstringTips", "TipsSortByLength")
	V1_IniWrite(ini_MNTT, ini_HADConfig, "Event_TriggerstringTips", "MNTT")
	V1_IniWrite(ini_TASAC, ini_HADConfig, "Event_TriggerstringTips", "TipsAreShownAfterNoOfCharacters")
	V1_IniWrite(ini_TTCn, ini_HADConfig, "Event_TriggerstringTips", "TTCn")
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
	F_UpdateStateOfLockKeys(ini_HK_ToggleTt, ini_TTTtEn)
	F_EvApplied("Tt")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvTt_B3()	;Event Tooltip (is triggered) Button Close
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit")
	Switch EvTt_R1R2, false	;Tooltip enable
	{
		Case 1:	ini_TTTtEn := true
		Case 2:	ini_TTTtEn := false
	}
	F_ResumeTips()
	Switch EvTt_R3R4, false	;Finite timeout
	{
		Case 1:	ini_TTTD := EvTt_S1
		Case 2:	ini_TTTD := 0
	}
	Switch EvTt_R5R6, false	;Tooltip position
	{
		Case 1:	ini_TTTP := 1
		Case 2:	ini_TTTP := 2
	}
	ini_TipsSortAlphabetically := EvTt_C1, ini_TipsSortByLength := EvTt_C2, ini_MNTT := EvTt_S2,	ini_TASAC := EvTt_DDL1,	ini_TTCn := EvTt_DDL2
	V1_IniWrite(ini_TTTtEn, ini_HADConfig, "Event_TriggerstringTips", "TTTtEn")
	V1_IniWrite(ini_TTTD, ini_HADConfig, "Event_TriggerstringTips", "TTTD")
	V1_IniWrite(ini_TTTP, ini_HADConfig, "Event_TriggerstringTips", "TTTP")
	V1_IniWrite(ini_TipsSortAlphabetically, ini_HADConfig, "Event_TriggerstringTips", "TipsSortAlphabetically")
	V1_IniWrite(ini_TipsSortByLength, ini_HADConfig, "Event_TriggerstringTips", "TipsSortByLength")
	V1_IniWrite(ini_MNTT, ini_HADConfig, "Event_TriggerstringTips", "MNTT")
	V1_IniWrite(ini_TASAC, ini_HADConfig, "Event_TriggerstringTips", "TipsAreShownAfterNoOfCharacters")
	V1_IniWrite(ini_TTCn, ini_HADConfig, "Event_TriggerstringTips", "TTCn")
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
     V1_Gui("GuiEvents: Hide")
	F_GuiMain("Enabled")
	F_UpdateStateOfLockKeys(ini_HK_ToggleTt, ini_TTTtEn)
	F_EvApplied("Tt")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvTt_B4()	;Event Tooltip (is triggered) Button Cancel
{
	global ;assume-global mode
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
	V1_Gui("GuiEvents: Hide")
	F_GuiMain("Enabled")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvTt_S2()
{
	global ;assume-global mode
	V1_GuiControl("", IdEvTt_T18, F_EvNow("EvTt_S2"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvTt_S1()
{
	global ;assume-global mode
	V1_GuiControl("", IdEvTt_T8, TransA["Timeout value [ms]"] . ":" . A_Space . F_EvNow("EvTt_S1"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvTt_R3R4()
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit", "NoHide")
	Switch EvTt_R3R4, false
	{
		Case 1:
		V1_GuiControl("Enable", IdEvTt_T7)
		V1_GuiControl("Enable", IdEvTt_S1)
		V1_GuiControl("Enable", IdEvTt_T8)
		F_EvTt_S1()
		Case 2:
		V1_GuiControl("Disable", IdEvTt_T7)
		V1_GuiControl("Disable", IdEvTt_S1)
		V1_GuiControl("Disable", IdEvTt_T8)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvTt_R1R2()
{
	global ;assume-global mode
	;OutputDebug, % "EvTt_R1R2 before submit:" . A_Tab . EvTt_R1R2
	V1_Gui("GuiEvents: Submit", "NoHide")
	;OutputDebug, % "EvTt_R1R2 after submit:" . A_Tab . EvTt_R1R2
	Switch EvTt_R1R2, false
	{
		Case 1:
			V1_GuiControl("Enable", IdEvTt_T3)
			V1_GuiControl("Enable", IdEvTt_T4)
			V1_GuiControl("Enable", IdEvTt_T5)
			V1_GuiControl("Enable", IdEvTt_R3)
			V1_GuiControl("Enable", IdEvTt_R4)
			V1_GuiControl("Enable", IdEvTt_T6)
			V1_GuiControl("Enable", IdEvTt_S1)
			V1_GuiControl("Enable", IdEvTt_T7)
			V1_GuiControl("Enable", IdEvTt_T8)
			V1_GuiControl("Enable", IdEvTt_T9)
			V1_GuiControl("Enable", IdEvTt_T10)
			V1_GuiControl("Enable", IdEvTt_T11)
			V1_GuiControl("Enable", IdEvTt_R5)
			V1_GuiControl("Enable", IdEvTt_R6)
			V1_GuiControl("Enable", IdEvTt_T13)
			V1_GuiControl("Enable", IdEvTt_T14)
			V1_GuiControl("Enable", IdEvTt_C1)
			V1_GuiControl("Enable", IdEvTt_C2)
			V1_GuiControl("Enable", IdEvTt_T16)
			V1_GuiControl("Enable", IdEvTt_T17)
			V1_GuiControl("Enable", IdEvTt_S2)
			V1_GuiControl("Enable", IdEvTt_T18)
			V1_GuiControl("Enable", IdEvTt_T20)
			V1_GuiControl("Enable", IdEvTt_T21)
			V1_GuiControl("Enable", IdEvTt_DDL1)
			V1_GuiControl("Enable", IdEvTt_T23)
			V1_GuiControl("Enable", IdEvTt_T24)
			V1_GuiControl("Enable", IdEvTt_DDL2)
			Switch EvTt_R3R4, false
			{
				Case 1:
					V1_GuiControl("Enable", IdEvTt_T7)
					V1_GuiControl("Enable", IdEvTt_S1)
					V1_GuiControl("Enable", IdEvTt_T8)
				Case 2:
					V1_GuiControl("Disable", IdEvTt_T7)
					V1_GuiControl("Disable", IdEvTt_S1)
					V1_GuiControl("Disable", IdEvTt_T8)
			}
			
		Case 2:
			V1_GuiControl("Disable", IdEvTt_T3)
			V1_GuiControl("Disable", IdEvTt_T4)
			V1_GuiControl("Disable", IdEvTt_T5)
			V1_GuiControl("Disable", IdEvTt_R3)
			V1_GuiControl("Disable", IdEvTt_R4)
			V1_GuiControl("Disable", IdEvTt_T6)
			V1_GuiControl("Disable", IdEvTt_S1)
			V1_GuiControl("Disable", IdEvTt_T7)
			V1_GuiControl("Disable", IdEvTt_T8)
			V1_GuiControl("Disable", IdEvTt_T9)
			V1_GuiControl("Disable", IdEvTt_T10)
			V1_GuiControl("Disable", IdEvTt_T11)
			V1_GuiControl("Disable", IdEvTt_R5)
			V1_GuiControl("Disable", IdEvTt_R6)
			V1_GuiControl("Disable", IdEvTt_T13)
			V1_GuiControl("Disable", IdEvTt_T14)
			V1_GuiControl("Disable", IdEvTt_C1)
			V1_GuiControl("Disable", IdEvTt_C2)
			V1_GuiControl("Disable", IdEvTt_T16)
			V1_GuiControl("Disable", IdEvTt_T17)
			V1_GuiControl("Disable", IdEvTt_S2)
			V1_GuiControl("Disable", IdEvTt_T18)
			V1_GuiControl("Disable", IdEvTt_T20)
			V1_GuiControl("Disable", IdEvTt_T21)
			V1_GuiControl("Disable", IdEvTt_DDL1)
			V1_GuiControl("Disable", IdEvTt_T23)
			V1_GuiControl("Disable", IdEvTt_T24)
			V1_GuiControl("Disable", IdEvTt_DDL2)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvUH_B1() ;Event Undo Hotstring (is triggered) Button Tooltip test
{
	global ;assume-global mode
	local	tmp_UHTtEn := false, tmp_UHTD := 0, tmp_UHTP := 0 ;temporary variables, for testing purpose
	V1_Gui("GuiEvents: Submit", "NoHide")
	if (EvUH_R1R2 = 1)
	{
		if (EvUH_R5R6 = 1)
		{
			if (V1_Caret("X") and V1_Caret("Y"))
			{
				V1_Gui("Tt_ULH: Show", "x" . V1_Caret("X") + 20 . A_Space . "y" . V1_Caret("Y") - 20)
				if (ini_UHTD > 0)
					SetTimer(TurnOff_UHE,"-" . ini_UHTD,60) ;Priority = 60 to avoid conflicts with other threads 
			}
			else
			{
				MouseGetPos(&v_MouseX, &v_MouseY)
				V1_Gui("Tt_ULH: Show", "x" . v_MouseX + 20 . A_Space . "y" . v_MouseY - 20)
				if (ini_UHTD > 0)
					SetTimer(TurnOff_UHE,"-" . ini_UHTD,60) ;Priority = 60 to avoid conflicts with other threads 
			}
		}
		if (EvUH_R5R6 = 2)
		{
			MouseGetPos(&v_MouseX, &v_MouseY)
			V1_Gui("Tt_ULH: Show", "x" . v_MouseX + 20 . A_Space . "y" . v_MouseY - 20)
			if (ini_UHTD > 0)
				SetTimer(TurnOff_UHE,"-" . ini_UHTD,60) ;Priority = 60 to avoid conflicts with other threads 
		}
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvUH_B2()	;Event Undo Hotstring (is triggered) Button Sound test
{
	global ;assume-global mode
	F_PlayTone(T_Sounds.Frequency(F_EvNow("EvUH_DDL1")), F_EvNow("EvUH_S3"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvUH_B3()	;Event Undo Hotstring (is triggered) Button Apply
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit", "NoHide")
	Switch EvUH_R1R2, false	;Tooltip enable
	{
		Case 1:	ini_UHTtEn := true
		Case 2:	ini_UHTtEn := false
	}
	F_ResumeTips()
	Switch EvUH_R3R4, false	;Finite timeout
	{
		Case 1:	ini_UHTD := EvUH_S1
		Case 2:	ini_UHTD := 0
	}
	Switch EvUH_R5R6, false	;Tooltip position
	{
		Case 1:	ini_UHTP := 1
		Case 2:	ini_UHTP := 2
	}
	Switch EvUH_R7R8, false	;Sound enable
	{
		Case 1:	ini_UHSEn := 1
		Case 2:	ini_UHSEn := 0
	}
	ini_UHSF := T_Sounds.Frequency(EvUH_DDL1), ini_UHSD := EvUH_S3
	F_PrepareSounds()
	V1_IniWrite(ini_UHTtEn, ini_HADConfig, "Event_UndoHotstring", "UHTtEn")
	V1_IniWrite(ini_UHTD, ini_HADConfig, "Event_UndoHotstring", "UHTD")
	V1_IniWrite(ini_UHTP, ini_HADConfig, "Event_UndoHotstring", "UHTP")
	V1_IniWrite(ini_UHSEn, ini_HADConfig, "Event_UndoHotstring", "UHSEn")
	V1_IniWrite(ini_UHSF, ini_HADConfig, "Event_UndoHotstring", "UHSF")
	V1_IniWrite(ini_UHSD, ini_HADConfig, "Event_UndoHotstring", "UHSD")
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
	F_EvApplied("UH")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvUH_B4()	;Event Undo Hotstring (is triggered) Button Close
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit")
	Switch EvUH_R1R2, false	;Tooltip enable
	{
		Case 1:	ini_UHTtEn := true
		Case 2:	ini_UHTtEn := false
	}
	F_ResumeTips()
	Switch EvUH_R3R4, false	;Finite timeout
	{
		Case 1:	ini_UHTD := EvUH_S1
		Case 2:	ini_UHTD := 0
	}
	Switch EvUH_R5R6, false	;Tooltip position
	{
		Case 1:	ini_UHTP := 1
		Case 2:	ini_UHTP := 2
	}
	Switch EvUH_R7R8, false	;Sound enable
	{
		Case 1:	ini_UHSEn := 1
		Case 2:	ini_UHSEn := 0
	}
	ini_UHSF := T_Sounds.Frequency(EvUH_DDL1), ini_UHSD := EvUH_S3
	F_PrepareSounds()
	V1_IniWrite(ini_UHTtEn, ini_HADConfig, "Event_UndoHotstring", "UHTtEn")
	V1_IniWrite(ini_UHTD, ini_HADConfig, "Event_UndoHotstring", "UHTD")
	V1_IniWrite(ini_UHTP, ini_HADConfig, "Event_UndoHotstring", "UHTP")
	V1_IniWrite(ini_UHSEn, ini_HADConfig, "Event_UndoHotstring", "UHSEn")
	V1_IniWrite(ini_UHSF, ini_HADConfig, "Event_UndoHotstring", "UHSF")
	V1_IniWrite(ini_UHSD, ini_HADConfig, "Event_UndoHotstring", "UHSD")
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
     V1_Gui("GuiEvents: Hide")
	F_GuiMain("Enabled")
	F_EvApplied("UH")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

F_EvUH_B5()	;Event Undo Hotstring (is triggered) Button Cancel
{
	global ;assume-global mode
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
	V1_Gui("GuiEvents: Hide")
	F_GuiMain("Enabled")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvUH_S3()
{
	global ;assume-global mode
	V1_GuiControl("", IdEvUH_T14, TransA["Sound duration [ms]"] . ":" . A_Space . F_EvNow("EvUH_S3"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvUH_DDL1()	;a note was chosen: it is played at once. It becomes a setting after Apply or Close
{
	global ;assume-global mode
	F_PlayTone(T_Sounds.Frequency(F_EvNow("EvUH_DDL1")), F_EvNow("EvUH_S3"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvUH_S1()
{
	global ;assume-global mode
	V1_GuiControl("", IdEvUH_T7, TransA["Timeout value [ms]"] . ":" . A_Space . F_EvNow("EvUH_S1"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvUH_R3R4()
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit", "NoHide")
	Switch EvUH_R3R4, false
	{
		Case 1:
		V1_GuiControl("Enable", IdEvUH_T6)
		V1_GuiControl("Enable", IdEvUH_S1)
		V1_GuiControl("Enable", IdEvUH_T7)
		F_EvUH_S1()
		Case 2:
		V1_GuiControl("Disable", IdEvUH_T6)
		V1_GuiControl("Disable", IdEvUH_S1)
		V1_GuiControl("Disable", IdEvUH_T7)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvUH_R7R8()
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit", "NoHide")
	Switch EvUH_R7R8, false
	{
		Case 1:
		V1_GuiControl("Enable", IdEvUH_T12)
		V1_GuiControl("Enable", IdEvUH_DDL1)
		V1_GuiControl("Enable", IdEvUH_T13)
		V1_GuiControl("Enable", IdEvUH_S3)
		V1_GuiControl("Enable", IdEvUH_T14)
		V1_GuiControl("Enable", IdEvUH_B2)
		Case 2:
		V1_GuiControl("Disable", IdEvUH_T12)
		V1_GuiControl("Disable", IdEvUH_DDL1)
		V1_GuiControl("Disable", IdEvUH_T13)
		V1_GuiControl("Disable", IdEvUH_S3)
		V1_GuiControl("Disable", IdEvUH_T14)
		V1_GuiControl("Disable", IdEvUH_B2)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvUH_R1R2()
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit", "NoHide")
	Switch EvUH_R1R2, false
	{
		Case 1:
		V1_GuiControl("Enable", IdEvUH_T3)
		V1_GuiControl("Enable", IdEvUH_T4)
		V1_GuiControl("Enable", IdEvUH_T5)
		V1_GuiControl("Enable", IdEvUH_R3)
		V1_GuiControl("Enable", IdEvUH_R4)
		V1_GuiControl("Enable", IdEvUH_T6)
		V1_GuiControl("Enable", IdEvUH_S1)
		V1_GuiControl("Enable", IdEvUH_T7)
		V1_GuiControl("Enable", IdEvUH_T8)
		V1_GuiControl("Enable", IdEvUH_T9)
		V1_GuiControl("Enable", IdEvUH_R5)
		V1_GuiControl("Enable", IdEvUH_R6)
		V1_GuiControl("Enable", IdEvUH_B2)
		Switch EvUH_R3R4, false
		{
			Case 1:
			V1_GuiControl("Enable", IdEvUH_T6)
			V1_GuiControl("Enable", IdEvUH_S1)
			V1_GuiControl("Enable", IdEvUH_T7)
			Case 2:
			V1_GuiControl("Disable", IdEvUH_T6)
			V1_GuiControl("Disable", IdEvUH_S1)
			V1_GuiControl("Disable", IdEvUH_T7)
		}
		Case 2:
		V1_GuiControl("Disable", IdEvUH_T3)
		V1_GuiControl("Disable", IdEvUH_T4)
		V1_GuiControl("Disable", IdEvUH_T5)
		V1_GuiControl("Disable", IdEvUH_R3)
		V1_GuiControl("Disable", IdEvUH_R4)
		V1_GuiControl("Disable", IdEvUH_T6)
		V1_GuiControl("Disable", IdEvUH_S1)
		V1_GuiControl("Disable", IdEvUH_T7)
		V1_GuiControl("Disable", IdEvUH_T8)
		V1_GuiControl("Disable", IdEvUH_T9)
		V1_GuiControl("Disable", IdEvUH_R5)
		V1_GuiControl("Disable", IdEvUH_R6)
		V1_GuiControl("Disable", IdEvUH_B2)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvMH_B4()	;Menu Hotstring (is triggered) Button Cancel
{
	global ;assume-global mode
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
	V1_Gui("GuiEvents: Hide")
	F_GuiMain("Enabled")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvMH_B2()	;Apply Button
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit", "NoHide")
	Switch EvMH_R1R2, false	;Tooltip position
	{
		Case 1:	ini_MHMP := 1
		Case 2:	ini_MHMP := 2
	}
	Switch EvMH_R3R4, false	;Sound enable
	{
		Case 1:	ini_MHSEn := 1
		Case 2:	ini_MHSEn := 0
	}
	ini_MHSF := T_Sounds.Frequency(EvMH_DDL1), ini_MHSD := EvMH_S2
	F_PrepareSounds()
	V1_IniWrite(ini_MHMP, ini_HADConfig, "Event_MenuHotstring", "MHMP")
	V1_IniWrite(ini_MHSEn, ini_HADConfig, "Event_MenuHotstring", "MHSEn")
	V1_IniWrite(ini_MHSF, ini_HADConfig, "Event_MenuHotstring", "MHSF")
	V1_IniWrite(ini_MHSD, ini_HADConfig, "Event_MenuHotstring", "MHSD")
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
	F_EvApplied("MH")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvMH_B3()	;Button Close	
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit")
	Switch EvMH_R1R2, false	;Tooltip position
	{
		Case 1:	ini_MHMP := 1
		Case 2:	ini_MHMP := 2
	}
	Switch EvMH_R3R4, false	;Sound enable
	{
		Case 1:	ini_MHSEn := 1
		Case 2:	ini_MHSEn := 0
	}
	ini_MHSF := T_Sounds.Frequency(EvMH_DDL1), ini_MHSD := EvMH_S2
	F_PrepareSounds()
	V1_IniWrite(ini_MHMP, ini_HADConfig, "Event_MenuHotstring", "MHMP")
	V1_IniWrite(ini_MHSEn, ini_HADConfig, "Event_MenuHotstring", "MHSEn")
	V1_IniWrite(ini_MHSF, ini_HADConfig, "Event_MenuHotstring", "MHSF")
	V1_IniWrite(ini_MHSD, ini_HADConfig, "Event_MenuHotstring", "MHSD")
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
	V1_Gui("GuiEvents: Hide")
	F_GuiMain("Enabled")
	F_EvApplied("MH")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvMH_B1()	;Sound test
{
	global ;assume-global mode
	F_PlayTone(T_Sounds.Frequency(F_EvNow("EvMH_DDL1")), F_EvNow("EvMH_S2"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvMH_S2()	;Sound duration
{
	global ;assume-global mode
	V1_GuiControl("", IdEvMH_T8, TransA["Sound duration [ms]"] . ":" . A_Space . F_EvNow("EvMH_S2"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvMH_DDL1()	;a note was chosen: it is played at once. It becomes a setting after Apply or Close
{
	global ;assume-global mode
	F_PlayTone(T_Sounds.Frequency(F_EvNow("EvMH_DDL1")), F_EvNow("EvMH_S2"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvMH_R3R4()
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit", "NoHide")
	Switch EvMH_R3R4, false
	{
		Case 1:
		V1_GuiControl("Enable", IdEvMH_T6)
		V1_GuiControl("Enable", IdEvMH_DDL1)
		V1_GuiControl("Enable", IdEvMH_T7)
		V1_GuiControl("Enable", IdEvMH_S2)
		V1_GuiControl("Enable", IdEvMH_T8)
		V1_GuiControl("Enable", IdEvMH_B1)
		Case 2:
		V1_GuiControl("Disable", IdEvMH_T6)
		V1_GuiControl("Disable", IdEvMH_DDL1)
		V1_GuiControl("Disable", IdEvMH_T7)
		V1_GuiControl("Disable", IdEvMH_S2)
		V1_GuiControl("Disable", IdEvMH_T8)
		V1_GuiControl("Disable", IdEvMH_B1)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiEvents_DetermineConstraints()
{
	global ;assume-global mode
	local v_OutVarTemp := 0, 	v_OutVarTempX := 0, 	v_OutVarTempY := 0, 	v_OutVarTempW := 0, 	v_OutVarTempH := 0
		,v_OutVarTemp1 := 0,	v_OutVarTemp1X := 0, 	v_OutVarTemp1Y := 0, 	v_OutVarTemp1W := 0, 	v_OutVarTemp1H := 0
		,v_OutVarTemp2 := 0, 	v_OutVarTemp2X := 0, 	v_OutVarTemp2Y := 0, 	v_OutVarTemp2W := 0, 	v_OutVarTemp2H := 0
		,v_OutVarTemp3 := 0, 	v_OutVarTemp3X := 0, 	v_OutVarTemp3Y := 0, 	v_OutVarTemp3W := 0, 	v_OutVarTemp3H := 0
		,v_OutVarTemp4 := 0, 	v_OutVarTemp4X := 0, 	v_OutVarTemp4Y := 0, 	v_OutVarTemp4W := 0, 	v_OutVarTemp4H := 0
		,maxY1 := 0, 	maxY2 := 0, 	maxY3 := 0, 	maxY4 := 0, 	maxY5 := 0,	maxY6 := 0
		,v_xNext := 0, 		v_yNext := 0, 			v_wNext := 0, 			v_hNext := 0, TheWidestText := 0, TotalWidth := 0
		,MaxY := 0
	
	V1_P := V1_ControlPos("Pos", IdEvBH_T6), v_OutVarTemp1X := V1_P.X, v_OutVarTemp1Y := V1_P.Y, v_OutVarTemp1W := V1_P.W, v_OutVarTemp1H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdEvBH_T11), v_OutVarTemp2X := V1_P.X, v_OutVarTemp2Y := V1_P.Y, v_OutVarTemp2W := V1_P.W, v_OutVarTemp2H := V1_P.H
	TheWidestText 	:= Max(v_OutVarTemp1W, v_OutVarTemp2W)
	V1_P := V1_ControlPos("Pos", IdEvBH_T7), v_OutVarTemp3X := V1_P.X, v_OutVarTemp3Y := V1_P.Y, v_OutVarTemp3W := V1_P.W, v_OutVarTemp3H := V1_P.H
	TotalWidth 	:= v_OutVarTemp1W + v_OutVarTemp3W + 2 * c_xmarg
	
	v_xNext := c_xmarg, v_yNext := c_ymarg
	V1_GuiControl("Move", IdEvBH_T1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvBH_T1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvBH_T2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvBH_R1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvBH_R1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvBH_R2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvBH_T15, "x+" . v_xNext . A_Space . "y+" . v_yNext - 2 . A_Space . "w+" . TotalWidth . A_Space . "h+" . 1)
	V1_GuiControl("Move", IdEvBH_T3, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvBH_T3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvBH_T4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvBH_T5, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvBH_R3, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvBH_R3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvBH_R4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvBH_T6, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText, v_wNext := TheWidestText
	V1_GuiControl("Move", IdEvBH_S1, "x+" . v_xNext . A_Space . "y+" . v_yNext . A_Space . "w+" . v_wNext)
	v_xNext += 2 * c_xmarg + TheWidestText
	V1_GuiControl("Move", IdEvBH_T7, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvBH_T16, "x+" . v_xNext . A_Space . "y+" . v_yNext - 2 . A_Space . "w+" . TotalWidth . A_Space . "h+" . 1)
	V1_GuiControl("Move", IdEvBH_T8, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvBH_T8), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvBH_T9, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvBH_R5, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvBH_R5), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvBH_R6, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvBH_T17, "x+" . v_xNext . A_Space . "y+" . v_yNext - 2 . A_Space . "w+" . TotalWidth . A_Space . "h+" . 1)
	V1_GuiControl("Move", IdEvBH_T10, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvBH_T10), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvBH_T11, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvBH_R7, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvBH_R7), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvBH_R8, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvBH_T12, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_yNext += c_HofText
	V1_GuiControl("Move", IdEvBH_DDL1, "x+" . v_xNext . A_Space . "y+" . v_yNext . A_Space . "w+" . v_wNext)
	v_xNext += 2 * c_xmarg + TheWidestText
	V1_GuiControl("Move", IdEvBH_T13, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg
	V1_P := V1_ControlPos("Pos", IdEvBH_DDL1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_yNext += v_OutVarTempH + c_ymarg // 2
	SendMessage(0x160, v_OutVarTempW * 3 * A_ScreenDPI // 192, 0, IdEvBH_DDL1)	;CB_SETDROPPEDWIDTH: some names are longer than the control
	V1_GuiControl("Move", IdEvBH_S3, "x+" . v_xNext . A_Space . "y+" . v_yNext . A_Space . "w+" . v_wNext)
	v_xNext += 2 * c_xmarg + TheWidestText
	V1_GuiControl("Move", IdEvBH_T14, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvBH_B1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvBH_B1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvBH_B2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvBH_B2), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvBH_B3, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvBH_B3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvBH_B4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvBH_B4), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvBH_B5, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	maxY1 := v_yNext
	
	v_xNext := c_xmarg, v_yNext := c_ymarg
	V1_GuiControl("Move", IdEvMH_T1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvMH_T1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvMH_T2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvMH_R1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvMH_R1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvMH_R2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvMH_T3, "x+" . v_xNext . A_Space . "y+" . v_yNext - 2 . A_Space . "w+" . TotalWidth . A_Space . "h+" . 1)
	V1_GuiControl("Move", IdEvMH_T4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvMH_T4), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvMH_T5, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvMH_R3, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvMH_R3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvMH_R4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvMH_T6, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_yNext += c_HofText
	V1_GuiControl("Move", IdEvMH_DDL1, "x+" . v_xNext . A_Space . "y+" . v_yNext . A_Space . "w+" . v_wNext)
	v_xNext += 2 * c_xmarg + TheWidestText
	V1_GuiControl("Move", IdEvMH_T7, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg
	V1_P := V1_ControlPos("Pos", IdEvMH_DDL1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_yNext += v_OutVarTempH + c_ymarg // 2
	SendMessage(0x160, v_OutVarTempW * 3 * A_ScreenDPI // 192, 0, IdEvMH_DDL1)	;CB_SETDROPPEDWIDTH: some names are longer than the control
	V1_GuiControl("Move", IdEvMH_S2, "x+" . v_xNext . A_Space . "y+" . v_yNext . A_Space . "w+" . v_wNext)
	v_xNext += 2 * c_xmarg + TheWidestText
	V1_GuiControl("Move", IdEvMH_T8, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvMH_B1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvMH_B1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvMH_B2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvMH_B2), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvMH_B3, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvMH_B3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvMH_B4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	maxY2 := v_yNext
	
	V1_P := V1_ControlPos("Pos", IdEvUH_T6), v_OutVarTemp1X := V1_P.X, v_OutVarTemp1Y := V1_P.Y, v_OutVarTemp1W := V1_P.W, v_OutVarTemp1H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdEvUH_T11), v_OutVarTemp2X := V1_P.X, v_OutVarTemp2Y := V1_P.Y, v_OutVarTemp2W := V1_P.W, v_OutVarTemp2H := V1_P.H
	TheWidestText 	:= Max(v_OutVarTemp1W, v_OutVarTemp2W)
	V1_P := V1_ControlPos("Pos", IdEvUH_T7), v_OutVarTemp3X := V1_P.X, v_OutVarTemp3Y := V1_P.Y, v_OutVarTemp3W := V1_P.W, v_OutVarTemp3H := V1_P.H
	TotalWidth 	:= v_OutVarTemp1W + v_OutVarTemp3W + 2 * c_xmarg
	
	v_xNext := c_xmarg, v_yNext := c_ymarg
	V1_GuiControl("Move", IdEvUH_T1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvUH_T1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvUH_T2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvUH_R1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvUH_R1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvUH_R2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvUH_T15, "x+" . v_xNext . A_Space . "y+" . v_yNext - 2 . A_Space . "w+" . TotalWidth . A_Space . "h+" . 1)
	V1_GuiControl("Move", IdEvUH_T3, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvUH_T3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvUH_T4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvUH_T5, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvUH_R3, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvUH_R3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvUH_R4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvUH_T6, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText, v_wNext := TheWidestText
	V1_GuiControl("Move", IdEvUH_S1, "x+" . v_xNext . A_Space . "y+" . v_yNext . A_Space . "w+" . v_wNext)
	v_xNext += 2 * c_xmarg + TheWidestText
	V1_GuiControl("Move", IdEvUH_T7, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvUH_T16, "x+" . v_xNext . A_Space . "y+" . v_yNext - 2 . A_Space . "w+" . TotalWidth . A_Space . "h+" . 1)
	V1_GuiControl("Move", IdEvUH_T8, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvUH_T8), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvUH_T9, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvUH_R5, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvUH_R5), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvUH_R6, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvUH_T17, "x+" . v_xNext . A_Space . "y+" . v_yNext - 2 . A_Space . "w+" . TotalWidth . A_Space . "h+" . 1)
	V1_GuiControl("Move", IdEvUH_T10, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvUH_T10), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvUH_T11, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvUH_R7, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvUH_R7), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvUH_R8, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvUH_T12, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_yNext += c_HofText
	V1_GuiControl("Move", IdEvUH_DDL1, "x+" . v_xNext . A_Space . "y+" . v_yNext . A_Space . "w+" . v_wNext)
	v_xNext += 2 * c_xmarg + TheWidestText
	V1_GuiControl("Move", IdEvUH_T13, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg
	V1_P := V1_ControlPos("Pos", IdEvUH_DDL1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_yNext += v_OutVarTempH + c_ymarg // 2
	SendMessage(0x160, v_OutVarTempW * 3 * A_ScreenDPI // 192, 0, IdEvUH_DDL1)	;CB_SETDROPPEDWIDTH: some names are longer than the control
	V1_GuiControl("Move", IdEvUH_S3, "x+" . v_xNext . A_Space . "y+" . v_yNext . A_Space . "w+" . v_wNext)
	v_xNext += 2 * c_xmarg + TheWidestText
	V1_GuiControl("Move", IdEvUH_T14, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvUH_B1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvUH_B1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvUH_B2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvUH_B2), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvUH_B3, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvUH_B3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvUH_B4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvUH_B4), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvUH_B5, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	maxY3 := v_yNext
	
	v_xNext := c_xmarg, v_yNext := c_ymarg
	V1_GuiControl("Move", IdEvTt_T1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvTt_T1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvTt_T2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvTt_R1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvTt_R1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvTt_R2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvTt_T3, "x+" . v_xNext . A_Space . "y+" . v_yNext - 2 . A_Space . "w+" . TotalWidth . A_Space . "h+" . 1)
	V1_GuiControl("Move", IdEvTt_T4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvTt_T4), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvTt_T5, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvTt_T6, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvTt_R3, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvTt_R3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvTt_R4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvTt_T7, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText, v_wNext := TheWidestText
	V1_GuiControl("Move", IdEvTt_S1, "x+" . v_xNext . A_Space . "y+" . v_yNext . A_Space . "w+" . v_wNext)
	v_xNext += 2 * c_xmarg + TheWidestText
	V1_GuiControl("Move", IdEvTt_T8, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvTt_T9, "x+" . v_xNext . A_Space . "y+" . v_yNext - 2 . A_Space . "w+" . TotalWidth . A_Space . "h+" . 1)
	V1_GuiControl("Move", IdEvTt_T10, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvTt_T10), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvTt_T11, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvTt_R5, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvTt_R5), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvTt_R6, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvTt_T12, "x+" . v_xNext . A_Space . "y+" . v_yNext - 2 . A_Space . "w+" . TotalWidth . A_Space . "h+" . 1)
	V1_GuiControl("Move", IdEvTt_T13, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvTt_T13), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvTt_T14, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvTt_C1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvTt_C1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvTt_C2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvTt_T15, "x+" . v_xNext . A_Space . "y+" . v_yNext - 2 . A_Space . "w+" . TotalWidth . A_Space . "h+" . 1)
	V1_GuiControl("Move", IdEvTt_T16, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvTt_T16), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvTt_T17, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText, v_wNext := TheWidestText
	V1_GuiControl("Move", IdEvTt_S2, "x+" . v_xNext . A_Space . "y+" . v_yNext . A_Space . "w+" . v_wNext)
	v_xNext += 2 * c_xmarg + TheWidestText
	V1_GuiControl("Move", IdEvTt_T18, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvTt_T19, "x+" . v_xNext . A_Space . "y+" . v_yNext - 2 . A_Space . "w+" . TotalWidth . A_Space . "h+" . 1)
	V1_GuiControl("Move", IdEvTt_T20, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvTt_T20), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvTt_T21, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText, v_wNext := TheWidestText
	V1_GuiControl("Move", IdEvTt_DDL1, "x+" . v_xNext . A_Space . "y+" . v_yNext . A_Space . "w+" . v_wNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvTt_T22, "x+" . v_xNext . A_Space . "y+" . v_yNext - 2 . A_Space . "w+" . TotalWidth . A_Space . "h+" . 1)
	V1_GuiControl("Move", IdEvTt_T23, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvTt_T23), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvTt_T24, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvTt_T25), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H	;fake text, just to measure its width, but unfortunately as it cannot be deleted, it has to be shifted somewhere
	v_xNext := c_xmarg, v_yNext += c_HofText, v_wNext := v_OutVarTempW + 3 * c_ymarg
	V1_GuiControl("Move", IdEvTt_T25, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_GuiControl("Hide", IdEvTt_T25)
	V1_GuiControl("Move", IdEvTt_DDL2, "x+" . v_xNext . A_Space . "y+" . v_yNext . A_Space . "w+" . v_wNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvTt_B1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvTt_B1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvTt_B2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvTt_B2), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvTt_B3, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvTt_B3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvTt_B4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	maxY4 := v_yNext
	v_xNext := c_xmarg, v_yNext := c_ymarg
	V1_GuiControl("Move", IdEvAT_T1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvAT_T1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvAT_T2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvAT_R1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvAT_R1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvAT_R2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvAT_B1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvAT_B1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvAT_B2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvAT_B2), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvAT_B3, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvAT_B3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvAT_B4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	maxY5 := v_yNext
	v_xNext := c_xmarg, v_yNext := c_ymarg ;beginning of static triggerstring / hostring menus
	V1_GuiControl("Move", IdEvSM_T1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvSM_T1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvSM_T2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += c_HofText
	V1_GuiControl("Move", IdEvSM_R1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvSM_R1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvSM_R2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext += 3 * c_HofText
	V1_GuiControl("Move", IdEvSM_B1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvSM_B1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvSM_B2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvSM_B2), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvSM_B3, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvSM_B3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvSM_B4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	maxY6 := v_yNext
	
	;Bottom alignment of buttons over all tabs.
	MaxY := Max(maxY1, maxY2, maxY3, maxY4, maxY5, maxY6)
	
	v_xNext := c_xmarg, v_yNext := MaxY	;alignment of tab 1:
	V1_GuiControl("Move", IdEvBH_B1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvBH_B1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvBH_B2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvBH_B2), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvBH_B3, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvBH_B3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvBH_B4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvBH_B4), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvBH_B5, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext := MaxY
	
	V1_GuiControl("Move", IdEvMH_B1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvMH_B1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvMH_B2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvMH_B2), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvMH_B3, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvMH_B3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvMH_B4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext := MaxY
	
	V1_GuiControl("Move", IdEvUH_B1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvUH_B1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvUH_B2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvUH_B2), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvUH_B3, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvUH_B3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvUH_B4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvUH_B4), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvUH_B5, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	
	v_xNext := c_xmarg, v_yNext := MaxY
	V1_GuiControl("Move", IdEvTt_B1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvTt_B1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvTt_B2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvTt_B2), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvTt_B3, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvTt_B3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvTt_B4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext := MaxY
	V1_GuiControl("Move", IdEvAT_B1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvAT_B1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvAT_B2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvAT_B2), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvAT_B3, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvAT_B3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvAT_B4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg, v_yNext := MaxY	;alignment of tab 6: static triggerstring tips / hotstring menus
	V1_GuiControl("Move", IdEvSM_B1, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvSM_B1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvSM_B2, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvSM_B2), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvSM_B3, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdEvSM_B3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdEvSM_B4, "x+" . v_xNext . A_Space . "y+" . v_yNext)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

F_EvBH_R3R4()
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit", "NoHide")
	Switch EvBH_R3R4, false
	{
		Case 1:
		V1_GuiControl("Enable", IdEvBH_T6)
		V1_GuiControl("Enable", IdEvBH_S1)
		V1_GuiControl("Enable", IdEvBH_T7)
		F_EvBH_S1()
		Case 2:
		V1_GuiControl("Disable", IdEvBH_T6)
		V1_GuiControl("Disable", IdEvBH_S1)
		V1_GuiControl("Disable", IdEvBH_T7)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvBH_R7R8()
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit", "NoHide")
	Switch EvBH_R7R8, false
	{
		Case 1:
		V1_GuiControl("Enable", IdEvBH_T12)
		V1_GuiControl("Enable", IdEvBH_DDL1)
		V1_GuiControl("Enable", IdEvBH_T13)
		V1_GuiControl("Enable", IdEvBH_S3)
		V1_GuiControl("Enable", IdEvBH_T14)
		V1_GuiControl("Enable", IdEvBH_B2)
		Case 2:
		V1_GuiControl("Disable", IdEvBH_T12)
		V1_GuiControl("Disable", IdEvBH_DDL1)
		V1_GuiControl("Disable", IdEvBH_T13)
		V1_GuiControl("Disable", IdEvBH_S3)
		V1_GuiControl("Disable", IdEvBH_T14)
		V1_GuiControl("Disable", IdEvBH_B2)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvBH_R1R2()
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit", "NoHide")
	Switch EvBH_R1R2, false
	{
		Case 1:	;left dot
			V1_GuiControl("Enable", IdEvBH_T3)
			V1_GuiControl("Enable", IdEvBH_T4)
			V1_GuiControl("Enable", IdEvBH_T5)
			V1_GuiControl("Enable", IdEvBH_R3)
			V1_GuiControl("Enable", IdEvBH_R4)
			V1_GuiControl("Enable", IdEvBH_T6)
			V1_GuiControl("Enable", IdEvBH_S1)
			V1_GuiControl("Enable", IdEvBH_T7)
			V1_GuiControl("Enable", IdEvBH_T8)
			V1_GuiControl("Enable", IdEvBH_T9)
			V1_GuiControl("Enable", IdEvBH_R5)
			V1_GuiControl("Enable", IdEvBH_R6)
			V1_GuiControl("Enable", IdEvBH_B2)
			Switch EvBH_R3R4, false
			{
				Case 1:
				V1_GuiControl("Enable", IdEvBH_T6)
				V1_GuiControl("Enable", IdEvBH_S1)
				V1_GuiControl("Enable", IdEvBH_T7)
				Case 2:
				V1_GuiControl("Disable", IdEvBH_T6)
				V1_GuiControl("Disable", IdEvBH_S1)
				V1_GuiControl("Disable", IdEvBH_T7)
			}
			V1_GuiControl("Enable", IdEvBH_T10)
			V1_GuiControl("Enable", IdEvBH_R7)
			V1_GuiControl("Enable", IdEvBH_R8)
			V1_GuiControl("Enable", IdEvBH_T12)
			V1_GuiControl("Enable", IdEvBH_DDL1)
			V1_GuiControl("Enable", IdEvBH_T13)
			V1_GuiControl("Enable", IdEvBH_S3)
			V1_GuiControl("Enable", IdEvBH_T14)

		Case 2:	;right dot
			V1_GuiControl("Disable", IdEvBH_T3)
			V1_GuiControl("Disable", IdEvBH_T4)
			V1_GuiControl("Disable", IdEvBH_T5)
			V1_GuiControl("Disable", IdEvBH_R3)
			V1_GuiControl("Disable", IdEvBH_R4)
			V1_GuiControl("Disable", IdEvBH_T6)
			V1_GuiControl("Disable", IdEvBH_S1)
			V1_GuiControl("Disable", IdEvBH_T7)
			V1_GuiControl("Disable", IdEvBH_T8)
			V1_GuiControl("Disable", IdEvBH_T9)
			V1_GuiControl("Disable", IdEvBH_R5)
			V1_GuiControl("Disable", IdEvBH_R6)

			V1_GuiControl("Disable", IdEvBH_T10)
			V1_GuiControl("Disable", IdEvBH_R7)
			V1_GuiControl("Disable", IdEvBH_R8)
			V1_GuiControl("Disable", IdEvBH_T12)
			V1_GuiControl("Disable", IdEvBH_DDL1)
			V1_GuiControl("Disable", IdEvBH_T13)
			V1_GuiControl("Disable", IdEvBH_S3)
			V1_GuiControl("Disable", IdEvBH_T14)
			V1_GuiControl("Disable", IdEvBH_B2)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvBH_B1() ;Events Basic Hotstring (is triggered) Button Tooltip test
{
	global ;assume-global mode
	local	tmp_OHTtEn := false, tmp_OHTD := 0, tmp_OHTP := 0 ;temporary variables, for testing purpose
	V1_Gui("GuiEvents: Submit", "NoHide")
	if (EvBH_R1R2 = 1)
	{
		if (EvBH_R5R6 = 1)
		{
			if (V1_Caret("X") and V1_Caret("Y"))
			{
				V1_Gui("Tt_HWT: Show", "x" . V1_Caret("X") + 20 . A_Space . "y" . V1_Caret("Y") - 20)	;Tooltip _ Hotstring Was Triggered
				if (EvBH_R3R4 = 1)
					SetTimer(TurnOff_OHE,"-" . EvBH_S1,40) ;Priority = 40 to avoid conflicts with other threads 
			}
			else
			{
				MouseGetPos(&v_MouseX, &v_MouseY)
				OutputDebug("EvBH_R3R4:" . EvBH_R3R4 . A_Space . "ini_OHTD:" . ini_OHTD . A_Space . "EvBH_S1:" . EvBH_S1 . "`n")
				V1_Gui("Tt_HWT: Show", "x" v_MouseX + 20 . A_Space . "y" . v_MouseY - 20)	;Tooltip _ Hotstring Was Triggered
				if (EvBH_R3R4 = 1)
					SetTimer(TurnOff_OHE,"-" . EvBH_S1,40) ;Priority = 40 to avoid conflicts with other threads 
			}
		}
		if (EvBH_R5R6 = 2)
		{
			MouseGetPos(&v_MouseX, &v_MouseY)
			V1_Gui("Tt_HWT: Show", "x" v_MouseX + 20 . A_Space . "y" . v_MouseY - 20)	;Tooltip _ Hotstring Was Triggered
			if (EvBH_R3R4 = 1)
				SetTimer(TurnOff_OHE,"-" . EvBH_S1,40) ;Priority = 40 to avoid conflicts with other threads 
		}
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvBH_B2()	;Events Basic Hotstring (is triggered) Button Sound test
{
	global ;assume-global mode
	F_PlayTone(T_Sounds.Frequency(F_EvNow("EvBH_DDL1")), F_EvNow("EvBH_S3"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvBH_B5()	;Events Basic Hotstring (is triggered) Button Cancel
{
	global ;assume-global mode
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
	V1_Gui("GuiEvents: Hide")
	F_GuiMain("Enabled")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvBH_B3()	;Events Basic Hotstring (is triggered) Button Apply
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit", "NoHide")
	Switch EvBH_R1R2, false	;Tooltip enable
	{
		Case 1:	ini_OHTtEn := true
		Case 2:	ini_OHTtEn := false
	}
	F_ResumeTips()
	Switch EvBH_R3R4, false	;Finite timeout
	{
		Case 1:	ini_OHTD := EvBH_S1
		Case 2:	ini_OHTD := 0
	}
	Switch EvBH_R5R6, false	;Tooltip position
	{
		Case 1:	ini_OHTP := 1
		Case 2:	ini_OHTP := 2
	}
	Switch EvBH_R7R8, false	;Sound enable
	{
		Case 1:	ini_OHSEn := 1
		Case 2:	ini_OHSEn := 0
	}
	ini_OHSF := T_Sounds.Frequency(EvBH_DDL1), ini_OHSD := EvBH_S3
	F_PrepareSounds()
	V1_IniWrite(ini_OHTtEn, ini_HADConfig, "Event_BasicHotstring", "OHTtEn")
	V1_IniWrite(ini_OHTD, ini_HADConfig, "Event_BasicHotstring", "OHTD")
	V1_IniWrite(ini_OHTP, ini_HADConfig, "Event_BasicHotstring", "OHTP")
	V1_IniWrite(ini_OHSEn, ini_HADConfig, "Event_BasicHotstring", "OHSEn")
	V1_IniWrite(ini_OHSF, ini_HADConfig, "Event_BasicHotstring", "OHSF")
	V1_IniWrite(ini_OHSD, ini_HADConfig, "Event_BasicHotstring", "OHSD")
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
	F_EvApplied("BH")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvBH_B4()	;Events Basic Hotstring (is triggered) Button Close
{
	global ;assume-global mode
	V1_Gui("GuiEvents: Submit")
	Switch EvBH_R1R2, false	;Tooltip enable
	{
		Case 1:	ini_OHTtEn := true
		Case 2:	ini_OHTtEn := false
	}
	F_ResumeTips()
	Switch EvBH_R3R4, false	;Finite timeout
	{
		Case 1:	ini_OHTD := EvBH_S1
		Case 2:	ini_OHTD := 0
	}
	Switch EvBH_R5R6, false	;Tooltip position
	{
		Case 1:	ini_OHTP := 1
		Case 2:	ini_OHTP := 2
	}
	Switch EvBH_R7R8, false	;Sound enable
	{
		Case 1:	ini_OHSEn := 1
		Case 2:	ini_OHSEn := 0
	}
	ini_OHSF := T_Sounds.Frequency(EvBH_DDL1), ini_OHSD := EvBH_S3
	F_PrepareSounds()
	V1_IniWrite(ini_OHTtEn, ini_HADConfig, "Event_BasicHotstring", "OHTtEn")
	V1_IniWrite(ini_OHTD, ini_HADConfig, "Event_BasicHotstring", "OHTD")
	V1_IniWrite(ini_OHTP, ini_HADConfig, "Event_BasicHotstring", "OHTP")
	V1_IniWrite(ini_OHSEn, ini_HADConfig, "Event_BasicHotstring", "OHSEn")
	V1_IniWrite(ini_OHSF, ini_HADConfig, "Event_BasicHotstring", "OHSF")
	V1_IniWrite(ini_OHSD, ini_HADConfig, "Event_BasicHotstring", "OHSD")
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
     V1_Gui("GuiEvents: Hide")
	F_GuiMain("Enabled")
	F_EvApplied("BH")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvBH_S3()
{
	global ;assume-global mode
	V1_GuiControl("", IdEvBH_T14, TransA["Sound duration [ms]"] . ":" . A_Space . F_EvNow("EvBH_S3"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvBH_DDL1()	;a note was chosen: it is played at once. It becomes a setting after Apply or Close
{
	global ;assume-global mode
	F_PlayTone(T_Sounds.Frequency(F_EvNow("EvBH_DDL1")), F_EvNow("EvBH_S3"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvBH_S1()
{
	global ;assume-global mode
	V1_GuiControl("", IdEvBH_T7, TransA["Timeout value [ms]"] . ":" . A_Space . F_EvNow("EvBH_S1"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiEvents_LoadValues()
{	;This function loads state of ini_* configuration parameter into GuiControls
	global ;assume-global mode
	
	Switch ini_OHTtEn, false
	{
		Case true: 	V1_GuiControl("", IdEvBH_R1, "1")
		Case false: 	V1_GuiControl("", IdEvBH_R2, "1")
	}
	Switch ini_OHTD, false
	{
		Case 0: 		V1_GuiControl("", IdEvBH_R4, "1")
		Default:		V1_GuiControl("", IdEvBH_R3, "1")
	}
	V1_GuiControl("", IdEvBH_S1, ini_OHTD)
	V1_GuiControl("", IdEvBH_T7, TransA["Timeout value [ms]"] . ":" . A_Space . ini_OHTD)
	Switch ini_OHTP, false
	{
		Case 1: 		V1_GuiControl("", IdEvBH_R5, "1")
		Case 2: 		V1_GuiControl("", IdEvBH_R6, "1")
	}
	Switch ini_OHSEn, false
	{
		Case true: 	V1_GuiControl("", IdEvBH_R7, "1")
		Case false: 	V1_GuiControl("", IdEvBH_R8, "1")
	}
	V1_GuiControl("Choose", IdEvBH_DDL1, F_KeyNearest(ini_OHSF))
	V1_GuiControl("", IdEvBH_S3, ini_OHSD)
	V1_GuiControl("", IdEvBH_T14, TransA["Sound duration [ms]"] . ":" 	. A_Space . ini_OHSD)
	
	Switch ini_MHMP, false
	{
		Case 1: 		V1_GuiControl("", IdEvMH_R1, "1")
		Case 2: 		V1_GuiControl("", IdEvMH_R2, "1")
	}
	Switch ini_MHSEn, false
	{
		Case true: 	V1_GuiControl("", IdEvMH_R3, "1")
		Case false: 	V1_GuiControl("", IdEvMH_R4, "1")
	}
	V1_GuiControl("Choose", IdEvMH_DDL1, F_KeyNearest(ini_MHSF))
	V1_GuiControl("", IdEvMH_S2, ini_MHSD)
	V1_GuiControl("", IdEvMH_T8, TransA["Sound duration [ms]"] . ":" 	. A_Space . ini_MHSD)
	
	Switch ini_UHTtEn, false
	{
		Case true: 	V1_GuiControl("", IdEvUH_R1, "1")
		Case false: 	V1_GuiControl("", IdEvUH_R2, "1")
	}
	Switch ini_UHTD, false
	{
		Case 0: 		V1_GuiControl("", IdEvUH_R4, "1")
		Default:		V1_GuiControl("", IdEvUH_R3, "1")
	}
	V1_GuiControl("", IdEvUH_S1, ini_UHTD)
	V1_GuiControl("", IdEvUH_T7, TransA["Timeout value [ms]"] . ":" . A_Space . ini_UHTD)
	Switch ini_UHTP, false
	{
		Case 1: 		V1_GuiControl("", IdEvUH_R5, "1")
		Case 2: 		V1_GuiControl("", IdEvUH_R6, "1")
	}
	Switch ini_UHSEn, false
	{
		Case true: 	V1_GuiControl("", IdEvUH_R7, "1")
		Case false: 	V1_GuiControl("", IdEvUH_R8, "1")
	}
	V1_GuiControl("Choose", IdEvUH_DDL1, F_KeyNearest(ini_UHSF))
	V1_GuiControl("", IdEvUH_S3, ini_UHSD)
	V1_GuiControl("", IdEvUH_T14, TransA["Sound duration [ms]"] . ":" 	. A_Space . ini_UHSD)
	Switch ini_TTTtEn, false
	{
		Case true: 	V1_GuiControl("", IdEvTt_R1, "1")
		Case false: 	V1_GuiControl("", IdEvTt_R2, "1")
	}
	Switch ini_TTTD, false
	{
		Case 0: 		V1_GuiControl("", IdEvTt_R4, "1")
		Default:		V1_GuiControl("", IdEvTt_R3, "1")
	}
	V1_GuiControl("", IdEvTt_S1, ini_TTTD)
	V1_GuiControl("", IdEvTt_T8, TransA["Timeout value [ms]"] . ":" . A_Space . ini_TTTD)
	Switch ini_TTTP, false
	{
		Case 1: 		V1_GuiControl("", IdEvTt_R5, "1")
		Case 2: 		V1_GuiControl("", IdEvTt_R6, "1")
	}
	V1_GuiControl("", IdEvTt_C1, ini_TipsSortAlphabetically)
	V1_GuiControl("", IdEvTt_C2, ini_TipsSortByLength)
	V1_GuiControl("", IdEvTt_S2, ini_MNTT)
	V1_GuiControl("", IdEvTt_T18, ini_MNTT)
	V1_GuiControl("ChooseString", IdEvTt_DDL1, ini_TASAC)
	Switch ini_TTCn, false
	{
		Case 1:	
		V1_GuiControl("ChooseString", IdEvTt_DDL2, TransA["Triggerstring tips"])
		V1_GuiControl("", IdEvSM_R2, "1")
		Case 2:	
		V1_GuiControl("ChooseString", IdEvTt_DDL2, TransA["Triggerstring tips"] . A_Space . "+" . A_Space . TransA["Triggers"])
		V1_GuiControl("", IdEvSM_R2, "1")
		Case 3:	
		V1_GuiControl("ChooseString", IdEvTt_DDL2, TransA["Triggerstring tips"] . A_Space . "+" . A_Space . TransA["Triggers"] . A_Space . "+" . A_Space . TransA["Hotstrings"])
		V1_GuiControl("", IdEvSM_R2, "1")
		Case 4:	
		V1_GuiControl("", IdEvSM_R1, "1")
	}
	Switch ini_ATEn, false
	{
		Case true:	V1_GuiControl("", IdEvAT_R1, "1")
		Case false:	V1_GuiControl("", IdEvAT_R2, "1")
	}
	F_EvForEachTab(F_EvApplied)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiStyling_Section(TabId)
{
	global ;assume-global mode of operation
	local DynVarRef := ""	;dynamic variable: https://www.autohotkey.com/docs/Language.htm#dynamic-variables

	V1_Gui("EventsStyling: Add", "Text", "HwndId" . TabId . "styling_T1", TransA["Background color"] . ":")
	V1_Gui("EventsStyling: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("EventsStyling: Add", "Text", "HwndId" . TabId . "styling_T2", "ⓘ")
	T_SBackgroundColorInfo 	:= F_ShowLongTooltip.bind(TransA["T_SBackgroundColorInfo"])
,	DynVarRef 			:= "Id" . TabId . "styling_T2"
	V1_GuiControl("+g", %DynVarRef%, T_SBackgroundColorInfo)
	V1_Gui("EventsStyling: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("EventsStyling: Add", "DropDownList", "HwndId" . TabId . "styling_DDL1" . A_Space . "v" . TabId . "S_DDL1" . A_Space . "g" . "F_EventsStyling_DDL1", TransA["black"] . "|" . TransA["silver"] . "|" . TransA["gray"] . "|" . TransA["white"] . "||" . TransA["maroon"] . "|" . TransA["red"] . "|" . TransA["purple"] . "|" . TransA["fuchsia"] . "|" . TransA["green"] . "|" . TransA["lime"] . "|" . TransA["olive"] . "|" . TransA["yellow"] . "|" . TransA["navy"] . "|" . TransA["blue"] . "|" . TransA["teal"] . "|" . TransA["aqua"] . "|" . TransA["custom"])
	V1_Gui("EventsStyling: Add", "Edit", "HwndId" . TabId . "styling_E1" . A_Space . "Limit7", TransA["HTML color RGB value, e.g. 00FF00"])	;7: with #
	F_ColorFieldPrepare(TabId, 1)
	V1_Gui("EventsStyling: Add", "Text", "HwndId" . TabId . "styling_T11", F_Text("HTML RGB hex values") . ":")
	V1_Gui("EventsStyling: Add", "Button", "HwndId" . TabId . "styling_B1" . A_Space . "g" . "F_EventsStyling_B1", TransA["Restore default"])
	V1_Gui("EventsStyling: Add", "Text", "HwndId" . TabId . "styling_T3", TransA["Typeface color"] . ":")
	V1_Gui("EventsStyling: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("EventsStyling: Add", "Text", "HwndId" . TabId . "styling_T4", "ⓘ")
	T_STypefaceColor 	:= F_ShowLongTooltip.bind(TransA["T_STypefaceColor"])
,	DynVarRef 		:= "Id" . TabId . "styling_T4"
	V1_GuiControl("+g", %DynVarRef%, T_STypefaceColor)
	V1_Gui("EventsStyling: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("EventsStyling: Add", "DropDownList", "HwndId" . TabId . "styling_DDL2" . A_Space . "v" . TabId . "S_DDL2" . A_Space . "g" . "F_EventsStyling_DDL2", TransA["black"] . "||" . TransA["silver"] . "|" . TransA["gray"] . "|" . TransA["white"] . "|" . TransA["maroon"] . "|" . TransA["red"] . "|" . TransA["purple"] . "|" . TransA["fuchsia"] . "|" . TransA["green"] . "|" . TransA["lime"] . "|" . TransA["olive"] . "|" . TransA["yellow"] . "|" . TransA["navy"] . "|" . TransA["blue"] . "|" . TransA["teal"] . "|" . TransA["aqua"] . "|" . TransA["custom"])
	V1_Gui("EventsStyling: Add", "Edit", "HwndId" . TabId . "styling_E2" . A_Space . "Limit7", TransA["HTML color RGB value, e.g. 00FF00"])	;7: with #
	F_ColorFieldPrepare(TabId, 2)
	V1_Gui("EventsStyling: Add", "Text", "HwndId" . TabId . "styling_T12", F_Text("HTML RGB hex values") . ":")
	V1_Gui("EventsStyling: Add", "Button", "HwndId" . TabId . "styling_B2" . A_Space . "g" . "F_EventsStyling_B2", TransA["Restore default"])
	V1_Gui("EventsStyling: Add", "Text", "HwndId" . TabId . "styling_T5", TransA["Typeface font"] . ":")
	V1_Gui("EventsStyling: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("EventsStyling: Add", "Text", "HwndId" . TabId . "styling_T6", "ⓘ")
	T_STypefaceFont 	:= F_ShowLongTooltip.bind(TransA["T_STypefaceFont"])
,	DynVarRef 		:= "Id" . TabId . "styling_T6"
	V1_GuiControl("+g", %DynVarRef%, T_STypefaceFont)
	V1_Gui("EventsStyling: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("EventsStyling: Add", "DropDownList", "HwndId" . TabId . "styling_DDL3" . A_Space . "v" . TabId . "S_DDL3", "Arial|Calibri|Comic Sans MS|Consolas||Courier|Fixedsys|Lucida Console|Microsoft Sans Serif|Script|System|Tahoma|Times New Roman|Verdana")
	V1_Gui("EventsStyling: Add", "Button", "HwndId" . TabId . "styling_B3" . A_Space . "g" . "F_EventsStyling_B3", TransA["Restore default"])
	V1_Gui("EventsStyling: Add", "Text", "HwndId" . TabId . "styling_T7", TransA["Typeface size"] . ":")
	V1_Gui("EventsStyling: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("EventsStyling: Add", "Text", "HwndId" . TabId . "styling_T8", "ⓘ")
	T_STypefaceSize 	:= F_ShowLongTooltip.bind(TransA["T_STypefaceSize"])
,	DynVarRef 		:= "Id" . TabId . "styling_T8"
	V1_GuiControl("+g", %DynVarRef%, T_STypefaceSize)
	V1_Gui("EventsStyling: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("EventsStyling: Add", "DropDownList", "HwndId" . TabId . "styling_DDL4" . A_Space . "v" . TabId . "S_DDL4", "7|8|9|10||11|12|13|14|15|16|17|18|19|20")
	V1_Gui("EventsStyling: Add", "Button", "HwndId" . TabId . "styling_B4" . A_Space . "g" . "F_EventsStyling_B4", TransA["Restore default"])
	V1_Gui("EventsStyling: Add", "Text", "HwndId" . TabId . "styling_T9", F_Text("Test styling preview") . ":")
	V1_Gui("EventsStyling: Font", "s" . c_FontSize + 2 . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("EventsStyling: Add", "Text", "HwndId" . TabId . "styling_T10", "ⓘ")
	T_StylPreview 		:= F_ShowLongTooltip.bind(TransA["T_StylPreview"])
,	DynVarRef 		:= "Id" . TabId . "styling_T10"
	V1_GuiControl("+g", %DynVarRef%, T_StylPreview)
	V1_Gui("EventsStyling: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("EventsStyling: Add", "Listbox", "HwndId" . TabId . "styling_LB1" . A_Space . "r5", TransA["Row"] . " 1|" . TransA["Row"] . " 2|" . TransA["Row"] . " 3|" . TransA["Row"] . " 4|" . TransA["Row"] . " 5")
	V1_Gui("EventsStyling: Add", "Button", "HwndId" . TabId . "styling_B5" . A_Space . "g" . "F_EventsStyling_B5", TransA["Test styling"])
	V1_Gui("EventsStyling: Add", "Button", "HwndId" . TabId . "styling_B6" . A_Space . "g" . "F_EventsStyling_B6" . A_Space . "+Default", TransA["Apply"])
	V1_Gui("EventsStyling: Add", "Button", "HwndId" . TabId . "styling_B7" . A_Space . "g" . "F_EventsStyling_B7", TransA["Close"])
	V1_Gui("EventsStyling: Add", "Button", "HwndId" . TabId . "styling_B8" . A_Space . "g" . "F_EventsStyling_B8", TransA["Cancel"])
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ColorCode(Name)	;RGB value of a color from the list; "" for "custom"
{
	global	TransA
	static	Codes := Map("black", "000000", "silver", "C0C0C0", "gray", "808080", "white", "FFFFFF", "maroon", "800000", "red", "FF0000", "purple", "800080", "fuchsia", "FF00FF"
		, "green", "008000", "lime", "00FF00", "olive", "808000", "yellow", "FFFF00", "navy", "000080", "blue", "0000FF", "teal", "008080", "aqua", "00FFFF")
	local	Color := "", Code := ""
	for Color, Code in Codes
		if (TransA[Color] = Name)
			return Code
	return ""
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ColorField(TabId, No)	;the field shows RGB value of the color which was chosen in the list. "custom": the last value stays, so it can be changed
{
	global	;assume-global mode of operation
	local	Code := F_ColorCode(V1_GuiControlGet("", Id%TabId%styling_DDL%No%))
	if (Code != "")
		V1_GuiControl("", Id%TabId%styling_E%No%, Code)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ColorFieldPrepare(TabId, No)
{
	global	;assume-global mode of operation
	local	Hwnd := Id%TabId%styling_E%No%
	SendMessage(0x1501, true, StrPtr(TransA["HTML color RGB value, e.g. 00FF00"]), Hwnd)	;EM_SETCUEBANNER: grey hint, displayed only if the field is empty
	V1_GuiControl("+g", Hwnd, F_ColorTyped.Bind(TabId, No))
	GuiCtrlFromHwnd(Hwnd).OnEvent("Focus", (Ctrl, *) => SetTimer(F_ColorSelect.Bind(Ctrl.Hwnd), -1))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ColorTyped(TabId, No, *)	;content of the field was changed. If it is not the color from the list any more, the list shows "custom"
{
	global	;assume-global mode of operation
	local	Hwnd := Id%TabId%styling_E%No%, Text := V1_GuiControlGet("", Hwnd)
	if (InStr(Text, "#"))	;#00FF00, as on web pages
	{
		V1_GuiControl("", Hwnd, StrReplace(Text, "#")), SendMessage(0xB1, 7, 7, Hwnd)	;EM_SETSEL: to the end
		return
	}
	if (Text != F_ColorCode(V1_GuiControlGet("", Id%TabId%styling_DDL%No%)))
		V1_GuiControl("ChooseString", Id%TabId%styling_DDL%No%, TransA["custom"])
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ColorSelect(Hwnd)	;after the first click whole value is selected, so a new one can be typed at once. The next click works as usual
{
	local	Selected := 0
	if (GetKeyState("LButton"))	;wait until the button is released
		return SetTimer(F_ColorSelect.Bind(Hwnd), -30)
	if (!DllCall("IsWindow", "Ptr", Hwnd) or DllCall("GetFocus", "Ptr") != Hwnd)
		return
	Selected := SendMessage(0xB0, 0, 0, Hwnd)	;EM_GETSEL
	if ((Selected & 0xFFFF) = (Selected >> 16 & 0xFFFF))	;nothing was selected with the mouse
		SendMessage(0xB1, 0, -1, Hwnd)	;EM_SETSEL
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EventsStyling_DDL_TypefaceCol(WhichItem)
{
	F_ColorField(WhichItem, 2)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EventsStyling_DDL2()
{
	global ;assume-global mode of operation
	local OutputVarTemp := ""
	Switch EventsStylingTab3, false
	{
		Case TransA["Triggerstring tips styling"]:				F_EventsStyling_DDL_TypefaceCol("TT")
		Case TransA["Hotstring menu styling"]:				F_EventsStyling_DDL_TypefaceCol("HM")
		Case TransA["Active triggerstring tips styling"]:		F_EventsStyling_DDL_TypefaceCol("AT")
		Case TransA["Tooltip: `"Hotstring was triggered`""]:		F_EventsStyling_DDL_TypefaceCol("HT")
		Case TransA["Tooltip: `"Undid the last hotstring`""]:	F_EventsStyling_DDL_TypefaceCol("UH")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EventsStyling_DDL_BackgCol(WhichItem)
{
	F_ColorField(WhichItem, 1)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EventsStyling_DDL1()
{
	global ;assume-global mode of operation
	local OutputVarTemp := ""
	Switch EventsStylingTab3, false
	{
		Case TransA["Triggerstring tips styling"]:				F_EventsStyling_DDL_BackgCol("TT")
		Case TransA["Hotstring menu styling"]:				F_EventsStyling_DDL_BackgCol("HM")
		Case TransA["Active triggerstring tips styling"]:		F_EventsStyling_DDL_BackgCol("AT")
		Case TransA["Tooltip: `"Hotstring was triggered`""]:		F_EventsStyling_DDL_BackgCol("HT")
		Case TransA["Tooltip: `"Undid the last hotstring`""]:	F_EventsStyling_DDL_BackgCol("UH")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EventsStyling_B1()	;button: Restore default, background color
{
	global ;assume-global mode of operation
	Switch EventsStylingTab3, false
	{
		Case TransA["Triggerstring tips styling"]:
			ini_TTBgrCol := "white"
			V1_GuiControl("ChooseString", IdTTstyling_DDL1, ini_TTBgrCol)
			F_ColorField("TT", 1)

		Case TransA["Hotstring menu styling"]:
			ini_HMBgrCol := "white"
			V1_GuiControl("ChooseString", IdHMstyling_DDL1, ini_HMBgrCol)
			F_ColorField("HM", 1)
		Case TransA["Active triggerstring tips styling"]:
			ini_ATBgrCol := "green"
			V1_GuiControl("ChooseString", IdATstyling_DDL1, ini_ATBgrCol)
			F_ColorField("AT", 1)
		Case TransA["Tooltip: `"Hotstring was triggered`""]:
			ini_HTBgrCol := "yellow"
			V1_GuiControl("ChooseString", IdHTstyling_DDL1, ini_HTBgrCol)
			F_ColorField("HT", 1)

		Case TransA["Tooltip: `"Undid the last hotstring`""]:
			ini_UHBgrCol := "yellow"
			V1_GuiControl("ChooseString", IdUHstyling_DDL1, ini_UHBgrCol)
			F_ColorField("UH", 1)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EventsStyling_B2()	;button: Restore default, typeface color
{
	global ;assume-global mode of operation

	Switch EventsStylingTab3, false
	{
		Case TransA["Triggerstring tips styling"]:
			ini_TTTyFaceCol := "black"
			V1_GuiControl("ChooseString", IdTTstyling_DDL2, ini_TTTyFaceCol)
			F_ColorField("TT", 2)

		Case TransA["Hotstring menu styling"]:
			ini_HMTyFaceCol := "black"
			V1_GuiControl("ChooseString", IdHMstyling_DDL2, ini_HMTyFaceCol)
			F_ColorField("HM", 2)
		Case TransA["Active triggerstring tips styling"]:
			ini_ATTyFaceCol := "black"
			V1_GuiControl("ChooseString", IdATstyling_DDL2, ini_ATTyFaceCol)
			F_ColorField("AT", 2)
		Case TransA["Tooltip: `"Hotstring was triggered`""]:
			ini_HTTyFaceCol := "black"
			V1_GuiControl("ChooseString", IdHTstyling_DDL2, ini_HTTyFaceCol)
			F_ColorField("HT", 2)

		Case TransA["Tooltip: `"Undid the last hotstring`""]:
			ini_UHTyFaceCol := "black"
			V1_GuiControl("ChooseString", IdUHstyling_DDL2, ini_UHTyFaceCol)
			F_ColorField("UH", 2)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EventsStyling_B3()	;button: Restore default, typeface font
{
	global ;assume-global mode of operation

	Switch EventsStylingTab3, false
	{
		Case TransA["Triggerstring tips styling"]:
			ini_TTTyFaceFont := "Consolas"
			V1_GuiControl("ChooseString", IdTTstyling_DDL3, ini_TTTyFaceFont)

		Case TransA["Hotstring menu styling"]:
			ini_HMTyFaceFont := "Consolas"
			V1_GuiControl("ChooseString", IdHMstyling_DDL3, ini_HMTyFaceFont)
		Case TransA["Active triggerstring tips styling"]:
			ini_ATTyFaceFont := "Consolas"
			V1_GuiControl("ChooseString", IdATstyling_DDL3, ini_ATTyFaceFont)
		Case TransA["Tooltip: `"Hotstring was triggered`""]:
			ini_HTTyFaceFont := "Courier"
			V1_GuiControl("ChooseString", IdHTstyling_DDL3, ini_HTTyFaceFont)

		Case TransA["Tooltip: `"Undid the last hotstring`""]:	
			ini_UHTyFaceFont := "Courier"
			V1_GuiControl("ChooseString", IdUHstyling_DDL3, ini_UHTyFaceFont)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EventsStyling_B4()	;button: Restore default, font size
{
	global ;assume-global mode of operation

	Switch EventsStylingTab3, false
	{
		Case TransA["Triggerstring tips styling"]:
			ini_TTTySize := 10
			V1_GuiControl("ChooseString", IdTTstyling_DDL4, ini_TTTySize)

		Case TransA["Hotstring menu styling"]:
			ini_HMTySize := 10
			V1_GuiControl("ChooseString", IdHMstyling_DDL4, ini_HMTySize)
		Case TransA["Active triggerstring tips styling"]:
			ini_ATTySize := 10
			V1_GuiControl("ChooseString", IdATstyling_DDL4, ini_ATTySize)
		Case TransA["Tooltip: `"Hotstring was triggered`""]:
			ini_HTTySize := 10
			V1_GuiControl("ChooseString", IdHTstyling_DDL4, ini_HTTySize)
		
		Case TransA["Tooltip: `"Undid the last hotstring`""]:
			ini_UHTySize := 10
			V1_GuiControl("ChooseString", IdUHstyling_DDL4, ini_UHTySize)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

F_EventsStyling_B5()	;button: Test styling
{
	global ;assume-global mode of operation
	local 	Window1X := 0, Window1Y := 0, Window1W := 0, Window1H := 0
,			OutputVarTemp := 0, OutputVarTempX := 0, OutputVarTempY := 0, OutputVarTempW := 0, OutputVarTempH := 0
,			TTS_TTBgrColCus := "", TTS_TTTyFaceColCus := "" 
,			HMS_TTBgrColCus := "", HMS_TTTyFaceColCus := "" 
,			ATS_TTBgrColCus := "", ATS_TTTyFaceColCus := "" 
,			HTS_TTBgrColCus := "", HTS_TTTyFaceColCus := "" 
,			UHS_TTBgrColCus := "", UHS_TTTyFaceColCus := "" 
, 			a_TTMenuPos 	 := []
,			TempText := TransA["Hotstring was triggered!"] . A_Space . "[" . F_ParseHotkey(ini_HK_UndoLH) . "]" . A_Space . TransA["to undo."]

	IdHTDemo_LB1 := 0, IdHTDemo_T1 := 0	;global variables

	V1_Gui("EventsStyling: Submit", "NoHide")
	Switch EventsStylingTab3, false
	{
		Case TransA["Triggerstring tips styling"]:
			if (TTS_DDL1 = "custom")
			{
				OutputVarTemp := V1_GuiControlGet("", IdTTstyling_E1)
				if (!RegExMatch(OutputVarTemp, "^[[:xdigit:]]{6}$"))
				{
					V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["Incorrect value. Select custom RGB hex value. Please try again."] . A_Space . "`n")
					V1_Gui("TTDemo: Destroy")
					return
				}
				else 
					TTS_TTBgrColCus := OutputVarTemp
			}
			if (TTS_DDL2 = "custom")
			{
				OutputVarTemp := V1_GuiControlGet("", IdTTstyling_E2)
				if (!RegExMatch(OutputVarTemp, "^[[:xdigit:]]{6}$"))
				{
					V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["Incorrect value. Select custom RGB hex value. Please try again."] . A_Space . "`n")
					V1_Gui("TTDemo: Destroy")
					return
				}
				else 
					TTS_TTTyFaceColCus := OutputVarTemp
			}
			V1_P := V1_WinGetPos("ahk_id" . EvStylingHwnd), Window1X := V1_P.X, Window1Y := V1_P.Y, Window1W := V1_P.W, Window1H := V1_P.H
			V1_P := V1_ControlGetPos("", "ahk_id " . IdTTstyling_LB1), OutputVarTempX := V1_P.X, OutputVarTempY := V1_P.Y
			V1_Gui("TTDemo: New", "-Caption +ToolWindow +HwndTDemoHwnd")
			V1_Gui("TTDemo: Margin", "0", "0")
			if (TTS_DDL1 = "custom")
				V1_Gui("TTDemo: Color", "", TTS_TTBgrColCus)
			else
				V1_Gui("TTDemo: Color", "", TTS_DDL1)
			if (TTS_DDL2 = "custom")		
				V1_Gui("TTDemo: Font", "s" . TTS_DDL4 . A_Space . "c" . TTS_TTTyFaceColCus, TTS_DDL3)
			else
				V1_Gui("TTDemo: Font", "s" . TTS_DDL4 . A_Space . "c" . TTS_DDL2, TTS_DDL3)
			V1_Gui("TTDemo: Add", "Listbox", "HwndIdTDemo r5", TransA["Row"] . " 1|" . TransA["Row"] . " 2|" . TransA["Row"] . " 3|" . TransA["Row"] . " 4|" . TransA["Row"] . " 5")
			V1_Gui("TTDemo: Show", "x" . Window1X + OutputVarTempX . A_Space . "y" . Window1Y + OutputVarTempY . A_Space "NoActivate")	;future: prevent parent window from moving: https://autohotkey.com/board/topic/17759-window-system-menu-manipulator-library-v20/

		Case TransA["Hotstring menu styling"]:
			if (HMS_DDL1 = "custom")
			{
				OutputVarTemp := V1_GuiControlGet("", IdHMstyling_E1)
				if (!RegExMatch(OutputVarTemp, "^[[:xdigit:]]{6}$"))
				{
					V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["Incorrect value. Select custom RGB hex value. Please try again."] . A_Space . "`n")
					V1_Gui("HMDemo: Destroy")
					return
				}
				else 
					HMS_TTBgrColCus := OutputVarTemp
			}
			if (HMS_DDL2 = "custom")
			{
				OutputVarTemp := V1_GuiControlGet("", IdHMstyling_E2)
				if (!RegExMatch(OutputVarTemp, "^[[:xdigit:]]{6}$"))
				{
					V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["Incorrect value. Select custom RGB hex value. Please try again."] . A_Space . "`n")
					V1_Gui("HMDemo: Destroy")
					return
				}
				else 
					HMS_TTTyFaceColCus := OutputVarTemp
			}
			V1_P := V1_WinGetPos("ahk_id" . EvStylingHwnd), Window1X := V1_P.X, Window1Y := V1_P.Y, Window1W := V1_P.W, Window1H := V1_P.H
			V1_P := V1_ControlGetPos("", "ahk_id " . IdHMstyling_LB1), OutputVarTempX := V1_P.X, OutputVarTempY := V1_P.Y
			V1_Gui("HMDemo: New", "-Caption +ToolWindow +HwndHDemoHwnd")
			V1_Gui("HMDemo: Margin", "0", "0")
			if (HMS_DDL1 = "custom")
				V1_Gui("HMDemo: Color", "", HMS_TTBgrColCus)
			else
				V1_Gui("HMDemo: Color", "", HMS_DDL1)
			if (HMS_DDL2 = "custom")		
				V1_Gui("HMDemo: Font", "s" . HMS_DDL4 . A_Space . "c" . HMS_TTTyFaceColCus, HMS_DDL3)
			else
				V1_Gui("HMDemo: Font", "s" . HMS_DDL4 . A_Space . "c" . HMS_DDL2, HMS_DDL3)
			V1_Gui("HMDemo: Add", "Listbox", "HwndIdHDemo r5", TransA["Row"] . " 1|" . TransA["Row"] . " 2|" . TransA["Row"] . " 3|" . TransA["Row"] . " 4|" . TransA["Row"] . " 5")
			V1_Gui("HMDemo: Show", "x" . Window1X + OutputVarTempX . A_Space . "y" . Window1Y + OutputVarTempY . A_Space "NoActivate")	;future: prevent parent window from moving: https://autohotkey.com/board/topic/17759-window-system-menu-manipulator-library-v20/
		Case TransA["Active triggerstring tips styling"]:
			if (ATS_DDL1 = "custom")
			{
				OutputVarTemp := V1_GuiControlGet("", IdATstyling_E1)
				if (!RegExMatch(OutputVarTemp, "^[[:xdigit:]]{6}$"))
				{
					V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["Incorrect value. Select custom RGB hex value. Please try again."] . A_Space . "`n")
					V1_Gui("ATDemo: Destroy")
					return
				}
				else 
					ATS_TTBgrColCus := OutputVarTemp
			}
			if (ATS_DDL2 = "custom")
			{
				OutputVarTemp := V1_GuiControlGet("", IdATstyling_E2)
				if (!RegExMatch(OutputVarTemp, "^[[:xdigit:]]{6}$"))
				{
					V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["Incorrect value. Select custom RGB hex value. Please try again."] . A_Space . "`n")
					V1_Gui("ATDemo: Destroy")
					return
				}
				else 
					ATS_TTTyFaceColCus := OutputVarTemp
			}
			V1_P := V1_WinGetPos("ahk_id" . EvStylingHwnd), Window1X := V1_P.X, Window1Y := V1_P.Y, Window1W := V1_P.W, Window1H := V1_P.H
			V1_P := V1_ControlGetPos("", "ahk_id " . IdATstyling_LB1), OutputVarTempX := V1_P.X, OutputVarTempY := V1_P.Y
			V1_Gui("ATDemo: New", "-Caption +ToolWindow +HwndATDemoHwnd")
			V1_Gui("ATDemo: Margin", "0", "0")
			if (ATS_DDL1 = "custom")
				V1_Gui("ATDemo: Color", "", ATS_TTBgrColCus)
			else
				V1_Gui("ATDemo: Color", "", ATS_DDL1)
			if (ATS_DDL2 = "custom")		
				V1_Gui("ATDemo: Font", "s" . ATS_DDL4 . A_Space . "c" . ATS_TTTyFaceColCus, ATS_DDL3)
			else
				V1_Gui("ATDemo: Font", "s" . ATS_DDL4 . A_Space . "c" . ATS_DDL2, ATS_DDL3)
			V1_Gui("ATDemo: Add", "Listbox", "HwndIdATDemo r5", TransA["Row"] . " 1|" . TransA["Row"] . " 2|" . TransA["Row"] . " 3|" . TransA["Row"] . " 4|" . TransA["Row"] . " 5")
			V1_Gui("ATDemo: Show", "x" . Window1X + OutputVarTempX . A_Space . "y" . Window1Y + OutputVarTempY . A_Space "NoActivate")	;future: prevent parent window from moving: https://autohotkey.com/board/topic/17759-window-system-menu-manipulator-library-v20/
		Case TransA["Tooltip: `"Hotstring was triggered`""]:
			if (HTS_DDL1 = "custom")
			{
				OutputVarTemp := V1_GuiControlGet("", IdHTstyling_E1)
				if (!RegExMatch(OutputVarTemp, "^[[:xdigit:]]{6}$"))
				{
					V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["Incorrect value. Select custom RGB hex value. Please try again."] . A_Space . "`n")
					V1_Gui("HTDemo: Destroy")
					return
				}
				else 
					HTS_TTBgrColCus := OutputVarTemp
			}
			if (HTS_DDL2 = "custom")
			{
				OutputVarTemp := V1_GuiControlGet("", IdHTstyling_E2)
				if (!RegExMatch(OutputVarTemp, "^[[:xdigit:]]{6}$"))
				{
					V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["Incorrect value. Select custom RGB hex value. Please try again."] . A_Space . "`n")
					V1_Gui("HTDemo: Destroy")
					return
				}
				else 
					HTS_TTTyFaceColCus := OutputVarTemp
			}
			V1_P := V1_WinGetPos("ahk_id" . EvStylingHwnd), Window1X := V1_P.X, Window1Y := V1_P.Y, Window1W := V1_P.W, Window1H := V1_P.H
			V1_Gui("HTDemo: New", "-Caption +ToolWindow +HwndHTDemoHwnd")
			V1_Gui("HTDemo: Margin", "0", "0")
			if (HTS_DDL1 = "custom")
				V1_Gui("HTDemo: Color", "", HTS_TTBgrColCus)
			else
				V1_Gui("HTDemo: Color", "", HTS_DDL1)
			if (HTS_DDL2 = "custom")		
				V1_Gui("HTDemo: Font", "s" . HTS_DDL4 . A_Space . "c" . HTS_TTTyFaceColCus, HTS_DDL3)
			else
				V1_Gui("HTDemo: Font", "s" . HTS_DDL4 . A_Space . "c" . HTS_DDL2, HTS_DDL3)

			V1_Gui("HTDemo: Add", "Text", "HwndIdHTDemo_T1", TempText)
			V1_P := V1_ControlPos("Pos", IdHTDemo_T1), OutputVarTempX := V1_P.X, OutputVarTempY := V1_P.Y, OutputVarTempW := V1_P.W, OutputVarTempH := V1_P.H
			V1_GuiControl("Hide", IdHTDemo_T1)
			V1_Gui("HTDemo: Add", "ListBox", "HwndIdHTDemo_LB1" . A_Space . "r1" . A_Space . "x" . OutputVarTempX . A_Space . "y" . OutputVarTempX . A_Space . "w" . OutputVarTempW + 4, TempText)
			a_TTMenuPos := F_WhereDisplayMenu(ini_TTTP)
			F_FlipMenu(MenuX := a_TTMenuPos[1], MenuY := a_TTMenuPos[2], GuiName := "HTDemo")	

		Case TransA["Tooltip: `"Undid the last hotstring`""]:
			if (UHS_DDL1 = "custom")
			{
				OutputVarTemp := V1_GuiControlGet("", IdUHstyling_E1)
				if (!RegExMatch(OutputVarTemp, "^[[:xdigit:]]{6}$"))
				{
					V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["Incorrect value. Select custom RGB hex value. Please try again."] . A_Space . "`n")
					V1_Gui("UHDemo: Destroy")
					return
				}
				else 
					UHS_TTBgrColCus := OutputVarTemp
			}
			if (UHS_DDL2 = "custom")
			{
				OutputVarTemp := V1_GuiControlGet("", IdUHstyling_E2)
				if (!RegExMatch(OutputVarTemp, "^[[:xdigit:]]{6}$"))
				{
					V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["Incorrect value. Select custom RGB hex value. Please try again."] . A_Space . "`n")
					V1_Gui("UHDemo: Destroy")
					return
				}
				else 
					UHS_TTTyFaceColCus := OutputVarTemp
			}
			V1_P := V1_WinGetPos("ahk_id" . EvStylingHwnd), Window1X := V1_P.X, Window1Y := V1_P.Y, Window1W := V1_P.W, Window1H := V1_P.H
			V1_Gui("UHDemo: New", "-Caption +ToolWindow +HwndUHDemoHwnd")
			V1_Gui("UHDemo: Margin", "0", "0")
			if (UHS_DDL1 = "custom")
				V1_Gui("UHDemo: Color", "", UHS_TTBgrColCus)
			else
				V1_Gui("UHDemo: Color", "", UHS_DDL1)
			if (UHS_DDL2 = "custom")		
				V1_Gui("UHDemo: Font", "s" . UHS_DDL4 . A_Space . "c" . UHS_TTTyFaceColCus, UHS_DDL3)
			else
				V1_Gui("UHDemo: Font", "s" . UHS_DDL4 . A_Space . "c" . UHS_DDL2, UHS_DDL3)

			TempText := TransA["Undid the last hotstring"]
			V1_Gui("UHDemo: Add", "Text", "HwndIdUHDemo_T1", TempText)
			V1_P := V1_ControlPos("Pos", IdUHDemo_T1), OutputVarTempX := V1_P.X, OutputVarTempY := V1_P.Y, OutputVarTempW := V1_P.W, OutputVarTempH := V1_P.H
			V1_GuiControl("Hide", IdUHDemo_T1)
			V1_Gui("UHDemo: Add", "ListBox", "HwndIdUHDemo_LB1" . A_Space . "r1" . A_Space . "x" . OutputVarTempX . A_Space . "y" . OutputVarTempX . A_Space . "w" . OutputVarTempW + 4, TempText)
			a_TTMenuPos := F_WhereDisplayMenu(ini_TTTP)
			F_FlipMenu(MenuX := a_TTMenuPos[1], MenuY := a_TTMenuPos[2], GuiName := "UHDemo")	
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EventsStyling_Apply(WhichTab)
{
	global ;assume-global mode of operation
	local	DynVarRef1 := "", DynVarRef2 := ""		;dynamic variable: https://www.autohotkey.com/docs/Language.htm#dynamic-variables
		,	TTS_TTBgrColCus := "", TTS_TTTyFaceColCus := "" 
		,	HMS_TTBgrColCus := "", HMS_TTTyFaceColCus := ""  
		, 	ATS_TTBgrColCus := "", ATS_TTTyFaceColCus := ""  
		, 	HTS_TTBgrColCus := "", HTS_TTTyFaceColCus := ""  
		, 	UHS_TTBgrColCus := "", UHS_TTTyFaceColCus := ""  
		,	OutputVarTemp   := ""

	DynVarRef1 := WhichTab . "S_DDL1"
	if ( %DynVarRef1% = "custom")
	{
		DynVarRef1 := "Id" . WhichTab . "styling_E1"
		OutputVarTemp := V1_GuiControlGet("", %DynVarRef1%)
		if (!RegExMatch(OutputVarTemp, "^[[:xdigit:]]{6}$"))
			{
				V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["Incorrect value. Select custom RGB hex value. Please try again."] . A_Space . "`n")
				V1_Gui(WhichTab . "Demo: Destroy")
				return
			}
		else
		{
			DynVarRef1   := WhichTab . "S_TTBgrColCus"
,			%DynVarRef1% := OutputVarTemp
		}
	}

	DynVarRef1 := WhichTab . "S_DDL2"
	if (%DynVarRef1% = "custom")
	{
		DynVarRef1 := "Id" . WhichTab . "styling_E2"
		OutputVarTemp := V1_GuiControlGet("", %DynVarRef1%)
		if (!RegExMatch(OutputVarTemp, "^[[:xdigit:]]{6}$"))
			{
				V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["Incorrect value. Select custom RGB hex value. Please try again."] . A_Space . "`n")
				V1_Gui(WhichTab . "Demo: Destroy")
				return
			}
		else
		{
			DynVarRef1   := WhichTab . "S_TTTyFaceColCus"
,			%DynVarRef1% := OutputVarTemp			
		}
	}

	DynVarRef1 	:= "ini_" . WhichTab . "BgrCol"
,	DynVarRef2 	:= WhichTab . "S_DDL1"
,	%DynVarRef1% 	:= %DynVarRef2%

,	DynVarRef1 	:= "ini_" . WhichTab . "BgrColCus"
,	DynVarRef2 	:= WhichTab . "S_TTBgrColCus"
,	%DynVarRef1% 	:= %DynVarRef2%

,	DynVarRef1 	:= "ini_" . WhichTab . "TyFaceCol"
,	DynVarRef2 	:= WhichTab . "S_DDL2"
,	%DynVarRef1% 	:= %DynVarRef2%

,	DynVarRef1 	:= "ini_" . WhichTab . "TyFaceColCus"
,	DynVarRef2 	:= WhichTab . "S_TTTyFaceColCus"
,	%DynVarRef1% 	:= %DynVarRef2%

,	DynVarRef1 	:= "ini_" . WhichTab . "TyFaceFont"
,	DynVarRef2 	:= WhichTab . "S_DDL3"
,	%DynVarRef1% 	:= %DynVarRef2%

,	DynVarRef1 	:= "ini_" . WhichTab . "TySize"
,	DynVarRef2 	:= WhichTab . "S_DDL4"
,	%DynVarRef1% 	:= %DynVarRef2%

	DynVarRef1 	:= "ini_" . WhichTab . "BgrCol"
	V1_IniWrite(%DynVarRef1%, ini_HADConfig, "EvStyle_" . WhichTab, WhichTab . "BackgroundColor")
	DynVarRef1 	:= "ini_" . WhichTab . "BgrColCus"
	V1_IniWrite(%DynVarRef1%, ini_HADConfig, "EvStyle_" . WhichTab, WhichTab . "BackgroundColorCustom")
	DynVarRef1 	:= "ini_" . WhichTab . "TyFaceCol"
	V1_IniWrite(%DynVarRef1%, ini_HADConfig, "EvStyle_" . WhichTab, WhichTab . "TypefaceColor")
	DynVarRef1 	:= "ini_" . WhichTab . "TyFaceColCus"
	V1_IniWrite(%DynVarRef1%, ini_HADConfig, "EvStyle_" . WhichTab, WhichTab . "TypefaceColorCustom")
	DynVarRef1 	:= "ini_" . WhichTab . "TyFaceFont"
	V1_IniWrite(%DynVarRef1%, ini_HADConfig, "EvStyle_" . WhichTab, WhichTab . "TypefaceFont")
	DynVarRef1 	:= "ini_" . WhichTab . "TySize"
	V1_IniWrite(%DynVarRef1%, ini_HADConfig, "EvStyle_" . WhichTab, WhichTab . "TypefaceSize")

	V1_Gui(WhichTab . "Demo: Destroy")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EventsStyling_B6(Parameter*)	;button: Apply
{
	global ;assume-global mode of operation
	local 	Decision := "", IsInteger := false, var := Parameter[1]	;unfortunately this var is necessary

	if isNumber(var)
		IsInteger := true
	
	if (IsInteger)
		Decision := EventsStylingTab3
	else
		Decision := Parameter[1]

	V1_Gui("EventsStyling: 	Submit", "NoHide")
	Switch Decision, false
	{
		Case TransA["Triggerstring tips styling"]:				F_EventsStyling_Apply("TT")
		Case TransA["Hotstring menu styling"]:				F_EventsStyling_Apply("HM")
		Case TransA["Active triggerstring tips styling"]:		F_EventsStyling_Apply("AT")
		Case TransA["Tooltip: `"Hotstring was triggered`""]:		
			F_EventsStyling_Apply("HT")
			V1_Gui("Tt_HWT: Destroy")
			F_Tt_HWT()	;prepare Gui → Tt_HWT = Tooltip_Hostring Was Triggered
		Case TransA["Tooltip: `"Undid the last hotstring`""]:	
			F_EventsStyling_Apply("UH")
			V1_Gui("Tt_ULH: Destroy")
			F_Tt_ULH()	;prepare Gui → Tooltip (ULH = Undid the Last Hotstring)
	}
	F_EventsStylingTab3(true)	;something was changed
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EventsStyling_Close(WhichTab)
{
	global ;assume-global mode of operation
	local 	DynVarRef1 := "", DynVarRef2 := ""		;dynamic variable: https://www.autohotkey.com/docs/Language.htm#dynamic-variables
,			OutputVarTemp := ""
,			TTS_TTBgrColCus := "", TTS_TTTyFaceColCus := "" 
,			HMS_TTBgrColCus := "", HMS_TTTyFaceColCus := ""  
,			ATS_TTBgrColCus := "", ATS_TTTyFaceColCus := ""  
,			HTS_TTBgrColCus := "", HTS_TTTyFaceColCus := ""  
,			UHS_TTBgrColCus := "", UHS_TTTyFaceColCus := ""  

	DynVarRef1 := WhichTab . "S_DDL1"
	if (%DynVarRef1% = "custom")
	{
		DynVarRef1 := "Id" . WhichTab . "styling_E1"
		OutputVarTemp := V1_GuiControlGet("", %DynVarRef1%)
		if (!RegExMatch(OutputVarTemp, "^[[:xdigit:]]{6}$"))
		{
			V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["Incorrect value. Select custom RGB hex value. Please try again."] . A_Space . "`n")
			V1_Gui(WhichTab . "Demo: Destroy")
			return
		}
		else
		{
			DynVarRef1 	:= WhichTab . "S_TTBgrColCus"
,			%DynVarRef1% 	:= OutputVarTemp
		}
	}

	DynVarRef1 := WhichTab . "S_DDL2"
	if (%DynVarRef1% = "custom")
	{
		DynVarRef1 := "Id" . WhichTab . "styling_E2"
		OutputVarTemp := V1_GuiControlGet("", %DynVarRef1%)
		if (!RegExMatch(OutputVarTemp, "^[[:xdigit:]]{6}$"))
		{
			V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["Incorrect value. Select custom RGB hex value. Please try again."] . A_Space . "`n")
			V1_Gui(WhichTab . "Demo: Destroy")
			return
		}
		else
		{
			DynVarRef1 	:= WhichTab . "S_TTTyFaceColCus"
,			%DynVarRef1% 	:= OutputVarTemp
		}
	}

	DynVarRef1 	:= "ini_" . WhichTab . "BgrCol"
,	DynVarRef2 	:= WhichTab . "S_DDL1"
,	%DynVarRef1%	:= %DynVarRef2%

,	DynVarRef1	:= "ini_" . WhichTab . "BgrColCus"
,	DynVarRef2	:= WhichTab . "S_TTBgrColCus"
,	%DynVarRef1%	:= %DynVarRef2%

,	DynVarRef1	:= "ini_" . WhichTab . "TyFaceCol"
,	DynVarRef2	:= WhichTab . "S_DDL2"
,	%DynVarRef1%	:= %DynVarRef2%

,	DynVarRef1	:= "ini_" . WhichTab . "TyFaceColCus"
,	DynVarRef2	:= WhichTab . "S_TTTyFaceColCus"
,	%DynVarRef1%	:= %DynVarRef2%

,	DynVarRef1	:= "ini_" . WhichTab . "TyFaceFont"
,	DynVarRef2	:= WhichTab . "S_DDL3"
,	%DynVarRef1%	:= %DynVarRef2%

,	DynVarRef1	:= "ini_" . WhichTab . "TySize"
,	DynVarRef2	:= WhichTab . "S_DDL4"
,	%DynVarRef1%	:= %DynVarRef2%

	DynVarRef1 	:= "ini_" . WhichTab . "BgrCol"
	V1_IniWrite(%DynVarRef1%, ini_HADConfig, "EvStyle_" . WhichTab, WhichTab . "BackgroundColor")
	DynVarRef1 	:= "ini_" . WhichTab . "BgrColCus"
	V1_IniWrite(%DynVarRef1%, ini_HADConfig, "EvStyle_" . WhichTab, WhichTab . "BackgroundColorCustom")
	DynVarRef1 	:= "ini_" . WhichTab . "TyFaceCol"
	V1_IniWrite(%DynVarRef1%, ini_HADConfig, "EvStyle_" . WhichTab, WhichTab . "TypefaceColor")
	DynVarRef1 	:= "ini_" . WhichTab . "TyFaceColCus"
	V1_IniWrite(%DynVarRef1%, ini_HADConfig, "EvStyle_" . WhichTab, WhichTab . "TypefaceColorCustom")
	DynVarRef1 	:= "ini_" . WhichTab . "TyFaceFont"
	V1_IniWrite(%DynVarRef1%, ini_HADConfig, "EvStyle_" . WhichTab, WhichTab . "TypefaceFont")
	DynVarRef1 	:= "ini_" . WhichTab . "TySize"
	V1_IniWrite(%DynVarRef1%, ini_HADConfig, "EvStyle_" . WhichTab, WhichTab . "TypefaceSize")
	V1_Gui("EventsStyling: Hide")
	F_DestroySubGui(WhatGuiToDestroy := WhichTab . "Demo")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EventsStyling_B7()	;button: Close
{
	global ;assume-global mode of operation

	V1_Gui("EventsStyling: 	Submit", "NoHide")	;it is hidden by F_EventsStyling_Close, if values are right
	Switch EventsStylingTab3, false
	{
		Case TransA["Triggerstring tips styling"]:				F_EventsStyling_Close("TT")
		Case TransA["Hotstring menu styling"]:				F_EventsStyling_Close("HM")
		Case TransA["Active triggerstring tips styling"]:		F_EventsStyling_Close("AT")
		Case TransA["Tooltip: `"Hotstring was triggered`""]:		
			F_EventsStyling_Close("HT")
			V1_Gui("Tt_HWT: Destroy")
			F_Tt_HWT()	;prepare Gui → Tt_HWT = Tooltip_Hostring Was Triggered
		Case TransA["Tooltip: `"Undid the last hotstring`""]:	
			F_EventsStyling_Close("UH")
			V1_Gui("Tt_ULH: Destroy")
			F_Tt_ULH()	;prepare Gui → Tooltip (ULH = Undid the Last Hotstring)
 	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EventsStyling_B8()	;button: Cancel
{
	global ;assume-global mode of operation
	Switch EventsStylingTab3, false
	{
		Case TransA["Triggerstring tips styling"]:				
			F_DestroySubGui(WhatGuiToDestroy := "TTDemo")
			F_DestroySubGui(WhatGuiToDestroy := "EventsStyling")
		Case TransA["Hotstring menu styling"]:				
			F_DestroySubGui(WhatGuiToDestroy := "HMDemo")
			F_DestroySubGui(WhatGuiToDestroy := "EventsStyling")
		Case TransA["Active triggerstring tips styling"]:		
			F_DestroySubGui(WhatGuiToDestroy := "ATDemo")
			F_DestroySubGui(WhatGuiToDestroy := "EventsStyling")
		Case TransA["Tooltip: `"Hotstring was triggered`""]:		
			F_DestroySubGui(WhatGuiToDestroy := "HTDemo")
			F_DestroySubGui(WhatGuiToDestroy := "EventsStyling")
		Case TransA["Tooltip: `"Undid the last hotstring`""]:	
			F_DestroySubGui(WhatGuiToDestroy := "UHDemo")
			F_DestroySubGui(WhatGuiToDestroy := "EventsStyling")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiEventsStyling_CreateObjects()
{
	global ;assume-global mode of operation
	local	TabId := ""
	V1_Gui("EventsStyling: New", "-Resize +HwndEvStylingHwnd +Owner +OwnDialogs -MaximizeBox -MinimizeBox")	;+OwnDialogs: for tooltips.
	V1_Gui("EventsStyling: Margin", c_xmarg, c_ymarg)
	V1_Gui("EventsStyling: Color", c_WindowColor, c_ControlColor)
	V1_Gui("EventsStyling: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("EventsStyling: Add", "Tab3", "vEventsStylingTab3 gF_EventsStylingTab3", TransA["Triggerstring tips styling"] . "||" . TransA["Hotstring menu styling"] . "|" . TransA["Active triggerstring tips styling"] . "|" . TransA["Tooltip: `"Hotstring was triggered`""] . "|" . TransA["Tooltip: `"Undid the last hotstring`""] . "|")

	V1_Gui("EventsStyling: Tab", TransA["Triggerstring tips styling"])
	F_GuiStyling_Section(TabId := "TT")
	V1_Gui("EventsStyling: Tab", TransA["Hotstring menu styling"])
	F_GuiStyling_Section(TabId := "HM")
	V1_Gui("EventsStyling: Tab", TransA["Active triggerstring tips styling"])
 	F_GuiStyling_Section(TabId := "AT")
	V1_Gui("EventsStyling: Tab", TransA["Tooltip: `"Hotstring was triggered`""])
 	F_GuiStyling_Section(TabId := "HT")
	V1_Gui("EventsStyling: Tab", TransA["Tooltip: `"Undid the last hotstring`""])
 	F_GuiStyling_Section(TabId := "UH")
 }
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EventsStylingTab3_Update(WhichItem, OneTime*)
{
	global ;assume-global mode of operation
	local 	DynVarRef1 := "", DynVarRef2 := "", DynVarRef3 := "", DynVarRef4 := "", DynVarRef5 := "", DynVarRef6 := "", DynVarRef7 := "", DynVarRef8 := ""		;dynamic variable: https://www.autohotkey.com/docs/Language.htm#dynamic-variables
	static PreviousTTS_DDL1 := "", PreviousTTS_DDL2 := "", PreviousTTS_DDL3 := "", PreviousTTS_DDL4 := ""
		, PreviousHMS_DDL1 := "", PreviousHMS_DDL2 := "", PreviousHMS_DDL3 := "", PreviousHMS_DDL4 := ""
		, PreviousATS_DDL1 := "", PreviousATS_DDL2 := "", PreviousATS_DDL3 := "", PreviousATS_DDL4 := ""
		, PreviousHTS_DDL1 := "", PreviousHTS_DDL2 := "", PreviousHTS_DDL3 := "", PreviousHTS_DDL4 := ""
		, PreviousUHS_DDL1 := "", PreviousUHS_DDL2 := "", PreviousUHS_DDL3 := "", PreviousUHS_DDL4 := ""

	if (OneTime[1] = true)
	{
		  PreviousTTS_DDL1 := TTS_DDL1, PreviousTTS_DDL2 := TTS_DDL2, PreviousTTS_DDL3 := TTS_DDL3, PreviousTTS_DDL4 := TTS_DDL4
		, PreviousHMS_DDL1 := HMS_DDL1, PreviousHMS_DDL2 := HMS_DDL2, PreviousHMS_DDL3 := HMS_DDL3, PreviousHMS_DDL4 := HMS_DDL4
		, PreviousATS_DDL1 := ATS_DDL1, PreviousATS_DDL2 := ATS_DDL2, PreviousATS_DDL3 := ATS_DDL3, PreviousATS_DDL4 := ATS_DDL4
		, PreviousHTS_DDL1 := HTS_DDL1, PreviousHTS_DDL2 := HTS_DDL2, PreviousHTS_DDL3 := HTS_DDL3, PreviousHTS_DDL4 := HTS_DDL4
		, PreviousUHS_DDL1 := UHS_DDL1, PreviousUHS_DDL2 := UHS_DDL2, PreviousUHS_DDL3 := UHS_DDL3, PreviousUHS_DDL4 := UHS_DDL4
		return
	}

	DynVarRef1 := WhichItem . "S_DDL1"
,	DynVarRef2 := "Previous"	. WhichItem . "S_DDL1"
,	DynVarRef3 := WhichItem . "S_DDL2"
,	DynVarRef4 := "Previous"	. WhichItem . "S_DDL2"
,	DynVarRef5 := WhichItem . "S_DDL3"
,	DynVarRef6 := "Previous"	. WhichItem . "S_DDL3"
,	DynVarRef7 := WhichItem . "S_DDL4"
,	DynVarRef8 := "Previous"	. WhichItem . "S_DDL4"

	if (%DynVarRef1% != %DynVarRef2%) or (%DynVarRef3% != %DynVarRef4%) or (%DynVarRef5% != %DynVarRef6%) or (%DynVarRef7% != %DynVarRef8%)
	or (%DynVarRef2% = "custom" and V1_GuiControlGet("", Id%WhichItem%styling_E1) != ini_%WhichItem%BgrColCus) or (%DynVarRef4% = "custom" and V1_GuiControlGet("", Id%WhichItem%styling_E2) != ini_%WhichItem%TyFaceColCus)
	{
		V1_MsgBox("68", SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["warning"], TransA["You've changed at least one configuration parameter, but didn't yet apply it."] . A_Space . TransA["If you don't apply it, previous changes will be lost."] . "`n`n" . TransA["Do you wish to apply your changes?"])
		if (V1_MsgResult = "Yes")	;here MsgBox threadis over
			F_EventsStyling_Apply(WhichItem), F_EventsStylingTab3_Update(WhichItem, true)	;button: Apply
		if (V1_MsgResult = "No")	;restore previous values to each GuiControl
		{
			if (%DynVarRef1% != %DynVarRef2% or %DynVarRef2% = "custom")	;if (TTS_DDL1 != PreviousTTS_DDL1)
			{
				DynVarRef1 := "Id" . WhichItem . "styling_DDL1"
				V1_GuiControl("ChooseString", %DynVarRef1%, %DynVarRef2%)
				F_EventsStyling_DDL_BackgCol(WhichItem)
				if (%DynVarRef2% = "custom")
				{
					DynVarRef1 := "Id" . WhichItem . "styling_E1", DynVarRef2 := "ini_" . WhichItem . "BgrColCus"
					V1_GuiControl("", %DynVarRef1%, %DynVarRef2%)
				}
			}
			if (%DynVarRef3% != %DynVarRef4% or %DynVarRef4% = "custom")	;if (TTS_DDL2 != PreviousTTS_DDL2)
			{
				DynVarRef3 := "Id" . WhichItem . "styling_DDL2"
				V1_GuiControl("ChooseString", %DynVarRef3%, %DynVarRef4%)
				F_EventsStyling_DDL_TypefaceCol(WhichItem)
				if (%DynVarRef4% = "custom")
				{
					DynVarRef3 := "Id" . WhichItem . "styling_E2", DynVarRef4 := "ini_" . WhichItem . "TyFaceColCus"
					V1_GuiControl("", %DynVarRef3%, %DynVarRef4%)
				}
			}
			if (%DynVarRef5% != %DynVarRef6%) ;if (TTS_DDL3 != PreviousTTS_DDL3)
			{
				DynVarRef5 := "Id" . WhichItem . "styling_DDL3"
				V1_GuiControl("ChooseString", %DynVarRef5%, %DynVarRef6%)
			}
			if (%DynVarRef7% != %DynVarRef8%) ;if (TTS_DDL4 != PreviousTTS_DDL4)
			{
				DynVarRef7 := "Id" . WhichItem . "styling_DDL4" 
				V1_GuiControl("ChooseString", %DynVarRef7%, %DynVarRef8%)	;GuiControl, ChooseString, % IdTTstyling_DDL4, % PreviousTTS_DDL4
			}
		}
	}
	else
	{
		F_GS_LV_Dynamic("TT")
		F_GS_LV_Dynamic("HM")
		F_GS_LV_Dynamic("AT")	
		F_GS_LV_Dynamic("HT")
		F_GS_LV_Dynamic("UH")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EventsStylingTab3(OneTime*)
{
	global ;assume-global mode
	static PreviousTab3 := "", OneTimeTTS := true
	if (OneTime[1] = true)
	{
		PreviousTab3 := EventsStylingTab3
		F_EventsStylingTab3_Update("TT", true)
		OneTimeTTS := false
		return
	}
	if (WinExist("ahk_id" TDemoHwnd))
		V1_Gui("TTDemo: 		Destroy")
	if (WinExist("ahk_id" HDemoHwnd))
		V1_Gui("HMDemo: 		Destroy")
	if (WinExist("ahk_id" ATDemoHwnd))
		V1_Gui("ATDemo: 		Destroy")
	if (WinExist("ahk_id" HTDemoHwnd))
		V1_Gui("HTDemo: 		Destroy")
	if (WinExist("ahk_id" UHDemoHwnd))
		V1_Gui("UHDemo: 		Destroy")
	
	V1_Gui("EventsStyling: Submit", "NoHide")
	if (EventsStylingTab3 != PreviousTab3)
	{
		Switch PreviousTab3, false
		{
			Case TransA["Triggerstring tips styling"]:				F_EventsStylingTab3_Update("TT")
			Case TransA["Hotstring menu styling"]:				F_EventsStylingTab3_Update("HM")
			Case TransA["Active triggerstring tips styling"]:		F_EventsStylingTab3_Update("AT")
			Case TransA["Tooltip: `"Hotstring was triggered`""]:		F_EventsStylingTab3_Update("HT")
			Case TransA["Tooltip: `"Undid the last hotstring`""]:	F_EventsStylingTab3_Update("UH")
		}
		PreviousTab3 := EventsStylingTab3
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

EventsStylingGuiClose()
{
	global	;assume-global mode of operation
	if (WinExist("ahk_id" HS3GuiHwnd))
		V1_Gui("HS3: -Disabled")
	if (WinExist("ahk_id" HS4GuiHwnd))
		V1_Gui("HS4: -Disabled")
	V1_Gui("EventsStyling: 	Destroy")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
EventsStylingGuiEscape()
{
	global	;assume-global mode of operation
	if (WinExist("ahk_id" HS3GuiHwnd))
		V1_Gui("HS3: -Disabled")
	if (WinExist("ahk_id" HS4GuiHwnd))
		V1_Gui("HS4: -Disabled")
	V1_Gui("EventsStyling: 	Destroy")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiEventsStyling_DetermineConstants(Which)
{
	global ;assume-global mode of operation
	local v_OutVarTemp := 0, 	v_OutVarTempX := 0, 	v_OutVarTempY := 0, 	v_OutVarTempW := 0, 	v_OutVarTempH := 0
		,v_OutVarTemp1 := 0, 	v_OutVarTemp1X := 0, 	v_OutVarTemp1Y := 0, 	v_OutVarTemp1W := 0, 	v_OutVarTemp1H := 0
		,v_OutVarTemp2 := 0, 	v_OutVarTemp2X := 0, 	v_OutVarTemp2Y := 0, 	v_OutVarTemp2W := 0, 	v_OutVarTemp2H := 0
		,v_OutVarTemp3 := 0, 	v_OutVarTemp3X := 0, 	v_OutVarTemp3Y := 0, 	v_OutVarTemp3W := 0, 	v_OutVarTemp3H := 0
		,v_OutVarTemp4 := 0, 	v_OutVarTemp4X := 0, 	v_OutVarTemp4Y := 0, 	v_OutVarTemp4W := 0, 	v_OutVarTemp4H := 0
							,v_xNext := 0, 		v_yNext := 0, 			v_wNext := 0, 			v_hNext := 0
		,TheWidestText := 0, DynVarRef := ""	;dynamic variable: https://www.autohotkey.com/docs/Language.htm#dynamic-variables

	DynVarRef := "Id" . Which . "styling_T3"
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTemp2X := V1_P.X, v_OutVarTemp2Y := V1_P.Y, v_OutVarTemp2W := V1_P.W, v_OutVarTemp2H := V1_P.H
	DynVarRef := "Id" . Which . "styling_T5"
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTemp3X := V1_P.X, v_OutVarTemp3Y := V1_P.Y, v_OutVarTemp3W := V1_P.W, v_OutVarTemp3H := V1_P.H
	DynVarRef := "Id" . Which . "styling_T7"
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTemp4X := V1_P.X, v_OutVarTemp4Y := V1_P.Y, v_OutVarTemp4W := V1_P.W, v_OutVarTemp4H := V1_P.H
	TheWidestText := Max(v_OutVarTemp1W, v_OutVarTemp2W, v_OutVarTemp3W, v_OutVarTemp4W)
	
	v_xNext := c_xmarg
,	v_yNext := c_ymarg
,	DynVarRef := "Id" . Which . "styling_T1"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext += TheWidestText + 2 * c_xmarg
,	DynVarRef := "Id" . Which . "styling_T2"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg
,	v_yNext += c_HofText
,	DynVarRef := "Id" . Which . "styling_DDL1"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
,	DynVarRef := "Id" . Which . "styling_E1"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_GuiControl("Move", Id%Which%styling_T11, "x+" . v_xNext . A_Space . "y+" . v_yNext - c_HofText)	;label over the field
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
,	DynVarRef := "Id" . Which . "styling_B1"	
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	
	v_xNext := c_xmarg
,	DynVarRef := "Id" . Which . "styling_B1"
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_yNext += v_OutVarTempH + 2 * c_ymarg
,	DynVarRef := "Id" . Which . "styling_T3"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext += TheWidestText + 2 * c_xmarg
,	DynVarRef := "Id" . Which . "styling_T4"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg
,	v_yNext += c_HofText
,	DynVarRef := "Id" . Which . "styling_DDL2"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
,	DynVarRef := "Id" . Which . "styling_E2"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_GuiControl("Move", Id%Which%styling_T12, "x+" . v_xNext . A_Space . "y+" . v_yNext - c_HofText)	;label over the field
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
,	DynVarRef := "Id" . Which . "styling_B2"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	
	v_xNext := c_xmarg
,	DynVarRef := "Id" . Which . "styling_B1"
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_yNext += v_OutVarTempH + 2 * c_ymarg
,	DynVarRef := "Id" . Which . "styling_T5"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext += TheWidestText + 2 * c_xmarg
,	DynVarRef := "Id" . Which . "styling_T6"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg
,	v_yNext += c_HofText
,	DynVarRef := "Id" . Which . "styling_DDL3"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
,	DynVarRef := "Id" . Which . "styling_B3"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H

	v_xNext := v_OutVarTempX + v_OutVarTempW + 5 * c_xmarg
,	DynVarRef := "Id" . Which . "styling_T9"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
,	DynVarRef := "Id" . Which . "styling_T10"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	DynVarRef := "Id" . Which . "styling_B3"
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := v_OutVarTempX + v_OutVarTempW + 5 * c_xmarg
,	v_yNext += c_HofText
,	DynVarRef := "Id" . Which . "styling_LB1"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	
	v_xNext := c_xmarg
,	DynVarRef := "Id" . Which . "styling_B1"
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_yNext += v_OutVarTempH + 2 * c_ymarg
,	DynVarRef := "Id" . Which . "styling_T7"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext += TheWidestText + 2 * c_xmarg
,	DynVarRef := "Id" . Which . "styling_T8"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	v_xNext := c_xmarg
,	v_yNext += c_HofText
,	DynVarRef := "Id" . Which . "styling_DDL4"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
,	DynVarRef := "Id" . Which . "styling_B4"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	
	v_xNext := c_xmarg
,	DynVarRef := "Id" . Which . "styling_B1"
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_yNext += v_OutVarTempH + 2 * c_ymarg
,	DynVarRef := "Id" . Which . "styling_B5"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
,	DynVarRef := "Id" . Which . "styling_B6"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
,	DynVarRef := "Id" . Which . "styling_B7"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	V1_P := V1_ControlPos("Pos", %DynVarRef%), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
,	DynVarRef := "Id" . Which . "styling_B8"
	V1_GuiControl("Move", %DynVarRef%, "x+" . v_xNext . A_Space . "y+" . v_yNext)
	
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GS_LV_Dynamic(TabId)
{
	global	;assume-global mode of operation
	local	DynVarRef1 := "", DynVarRef2 := "", DynVarRef3 := "", DynVarRef4 := ""

	DynVarRef1 := "Id" . 	TabId . "styling_DDL1"
,	DynVarRef2 := "ini_" . 	TabId . "BgrCol"
,	DynVarRef3 := "Id" .  	TabId . "styling_E1"
,	DynVarRef4 := "ini_" . 	TabId . "BgrColCus"
	V1_GuiControl("ChooseString", %DynVarRef1%, %DynVarRef2%)
	if (%DynVarRef2% = "custom")
		V1_GuiControl("", %DynVarRef3%, %DynVarRef4%)
	else
		F_ColorField(TabId, 1)

	DynVarRef1 := "Id" . 	TabId . "styling_DDL2"
,	DynVarRef2 := "ini_" . 	TabId . "TyFaceCol"
,	DynVarRef3 := "Id" .  	TabId . "styling_E2"
,	DynVarRef4 := "ini_" . 	TabId . "TyFaceColCus"
	V1_GuiControl("ChooseString", %DynVarRef1%, %DynVarRef2%)
	if (%DynVarRef2% = "custom")
		V1_GuiControl("", %DynVarRef3%, %DynVarRef4%)
	else
		F_ColorField(TabId, 2)

	DynVarRef1 := "Id" . 	TabId . "styling_DDL3"
,	DynVarRef2 := "ini_" . 	TabId . "TyFaceFont"
	V1_GuiControl("ChooseString", %DynVarRef1%, %DynVarRef2%)

	DynVarRef1 := "Id" . 	TabId . "styling_DDL4"
,	DynVarRef2 := "ini_" . 	TabId . "TySize"
	V1_GuiControl("ChooseString", %DynVarRef1%, %DynVarRef2%)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EventsStyling(OneTime*)
{
	global	;assume-global mode
	local 	Window1X := 0, Window1Y := 0, Window1W := 0, Window1H := 0
		,	Window2X := 0, Window2Y := 0, Window2W := 0, Window2H := 0
		,	NewWinPosX := 0, NewWinPosY := 0
	
	if (OneTime[3])
		V1_Gui(V1_A_Gui . ": +Disabled")	;thanks to this line user won't be able to interact with main hotstring window if TTStyling window is available
	F_GuiEventsStyling_CreateObjects()
	F_GuiEventsStyling_DetermineConstants("TT")	;TT = Triggerstring Tips
	F_GuiEventsStyling_DetermineConstants("HM")	;HM = Hotsring Menu
	F_GuiEventsStyling_DetermineConstants("AT")	;AT = Active Triggerstring
	F_GuiEventsStyling_DetermineConstants("HT")	;HT = Tooltip: Hostring is triggered
	F_GuiEventsStyling_DetermineConstants("UH")	;UH = Tooltip: Unid the last hostring
	F_GS_LV_Dynamic("TT")
	F_GS_LV_Dynamic("HM")
	F_GS_LV_Dynamic("AT")
	F_GS_LV_Dynamic("HT")
	F_GS_LV_Dynamic("UH")

	V1_Gui("EventsStyling: Submit")	;this line is necessary to correctly initialize some global variables
	F_EventsStylingTab3(OneTime[1])			;OneTime is used now
	
	if (WinExist("ahk_id" . HS3GuiHwnd) or WinExist("ahk_id" . HS4GuiHwnd))
		V1_P := V1_WinGetPos("A"), Window1X := V1_P.X, Window1Y := V1_P.Y, Window1W := V1_P.W, Window1H := V1_P.H
	V1_Gui("EventsStyling: Show", "Hide")
	
	if (OneTime[3])
	{
		DetectHiddenWindows(true)
		V1_P := V1_WinGetPos("ahk_id" . EvStylingHwnd), Window2X := V1_P.X, Window2Y := V1_P.Y, Window2W := V1_P.W, Window2H := V1_P.H
		DetectHiddenWindows(false)
		if (Window1W)
		{
			NewWinPosX := Round(Window1X + (Window1W / 2) - (Window2W / 2))
			NewWinPosY := Round(Window1Y + (Window1H / 2) - (Window2H / 2))
			V1_Gui("EventsStyling: Show", "AutoSize" . A_Space . "x" . NewWinPosX . A_Space . "y" . NewWinPosY, A_ScriptName . ":" . A_Space . TransA["Events: styling"])
		}
		else
		{
			V1_Gui("EventsStyling: Show", "Center AutoSize", A_ScriptName . ":" . A_Space . TransA["Events: styling"])
		}
		V1_GuiControl("Hide", IdTTstyling_LB1)
		V1_GuiControl("Hide", IdHMstyling_LB1)
		V1_GuiControl("Hide", IdATstyling_LB1)
		V1_GuiControl("Hide", IdHTstyling_LB1)
		V1_GuiControl("Hide", IdUHstyling_LB1)
		V1_Gui("TTDemo: Hide")
		V1_Gui("HMDemo: Hide")
		V1_Gui("ATDemo: Hide")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShowTriggerstringTips2(a_Tips, a_TipsOpt, a_TipsEnDis, a_TipsHS, ini_TTCn)
{
	global ;assume-global mode of operation
	local a_TTMenuPos 		:= []
	
	Switch ini_TTCn, false
	{
		Case 1:
			V1_Gui("TT_C1: Destroy")	;this line is necessary to display new menu each time this function is called.
			F_GuiTrigTipsMenuDefC1(a_Tips.Count, F_LongestTrigTipString(a_Tips))	;Each time new list of triggerstring tips is created also new gui is created. as a consequence new set of hotkeys is created.
			V1_GuiControl("", IdTT_C1_LB1, F_ConvertArrayToString(a_Tips))
			a_TTMenuPos := F_WhereDisplayMenu(ini_TTTP)
			F_FlipMenu(a_TTMenuPos[1], a_TTMenuPos[2], "TT_C1")

		Case 2:
			V1_Gui("TT_C2: Destroy")
			F_GuiTrigTipsMenuDefC2(a_Tips.Count, F_LongestTrigTipString(a_Tips))	;Each time new list of triggerstring tips is created also new gui is created. as a consequence new set of hotkeys is created.
			V1_GuiControl("", IdTT_C2_LB1, F_ConvertArrayToString(a_Tips))
			V1_GuiControl("", IdTT_C2_LB2, F_TrigTipsSecondColumn(a_TipsOpt, a_TipsEnDis))
			a_TTMenuPos := F_WhereDisplayMenu(ini_TTTP)
			F_FlipMenu(a_TTMenuPos[1], a_TTMenuPos[2], "TT_C2")

		Case 3: 
			V1_Gui("TT_C3: Destroy")
			F_GuiTrigTipsMenuDefC3(a_Tips.Count, F_LongestTrigTipString(a_Tips), F_LongestTrigTipString(a_TipsHS))	;Each time new list of triggerstring tips is created also new gui is created. as a consequence new set of hotkeys is created.
			V1_GuiControl("", IdTT_C3_LB1, F_ConvertArrayToString(a_Tips))
			V1_GuiControl("", IdTT_C3_LB2, F_TrigTipsSecondColumn(a_TipsOpt, a_TipsEnDis))
			V1_GuiControl("", IdTT_C3_LB3, F_ConvertArrayToString(a_TipsHS))
			a_TTMenuPos := F_WhereDisplayMenu(ini_TTTP)
			F_FlipMenu(a_TTMenuPos[1], a_TTMenuPos[2], "TT_C3")	

		Case 4:
			PreviousWindowID := WinExist("A")
			V1_GuiControl("", IdTT_C4_LB1, F_ConvertArrayToString(a_Tips))
			V1_GuiControl("", IdTT_C4_LB2, F_TrigTipsSecondColumn(a_TipsOpt, a_TipsEnDis))
			V1_GuiControl("", IdTT_C4_LB3, F_ConvertArrayToString(a_TipsHS))
			V1_GuiControl("Choose", IdTT_C4_LB1, "1")
			V1_GuiControl("Choose", IdTT_C4_LB2, "1")
			V1_GuiControl("Choose", IdTT_C4_LB3, "1")
			V1_Gui("TT_C4: Show", "NoActivate AutoSize")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_UpdateTT_C3()
{
	global ;assume-global mode of operation
	local a_TTMenuPos 		:= [], LongestValue := 0, CurrentValue := 0, key := 0, value := ""
,		ControlPosition := 0, ControlPositionX := 0, ControlPositionY := 0, ControlPositionW := 0, ControlPositionH := 0
,		ControlHeight 		:= RHpx * a_Tips.Count
,		NoOfRows 			:= a_Tips.Count

	V1_GuiControl("", IdTT_C3_LB1, "¦¦")
	V1_GuiControl("", IdTT_C3_LB2, "¦¦")
	V1_GuiControl("", IdTT_C3_LB3, "¦¦")
	for key, value in a_Tips
	{
		CurrentValue := StrLen(a_Tips[key])
		if (CurrentValue > LongestValue)
			LongestValue := CurrentValue
	}
	V1_GuiControl("Move", IdTT_C3_LB1, "w" . A_Space . WLpx * LongestValue . A_Space . "r" . A_Space . NoOfRows)
	V1_GuiControl("", IdTT_C3_LB1, F_ConvertArrayToString(a_Tips))
	V1_P := V1_ControlPos("Pos", IdTT_C3_LB1), ControlPositionX := V1_P.X, ControlPositionY := V1_P.Y, ControlPositionW := V1_P.W, ControlPositionH := V1_P.H
	V1_GuiControl("Move", IdTT_C3_LB2, "x" . A_Space . ControlPositionX + ControlPositionW . A_Space . "w" . A_Space . WLpx . A_Space . "r" . A_Space . NoOfRows)
	V1_GuiControl("", IdTT_C3_LB2, F_TrigTipsSecondColumn(a_TipsOpt, a_TipsEnDis))
	V1_P := V1_ControlPos("Pos", IdTT_C3_LB2), ControlPositionX := V1_P.X, ControlPositionY := V1_P.Y, ControlPositionW := V1_P.W, ControlPositionH := V1_P.H
	V1_GuiControl("Move", IdTT_C3_LB3, "x" . A_Space . ControlPositionX + ControlPositionW . A_Space . "w" . A_Space . WLpx * LongestValue . A_Space . "r" . A_Space . NoOfRows)
	V1_GuiControl("", IdTT_C3_LB3, F_ConvertArrayToString(a_TipsHS))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
TT_C4GuiEscape()
{
	if (WinActive("ahk_id" TT_C4Hwnd))
		V1_Gui("TT_C4: Hide")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiVersionUpdate()
{
	global ;assume-global mode
	local Window1X := 0, Window1Y := 0, Window1W := 0, Window1H := 0
		,Window2X := 0, Window2Y := 0, Window2W := 0, Window2H := 0
		,NewWinPosX := 0, NewWinPosY := 0
	
	if (WinExist("ahk_id" . HS3GuiHwnd) or WinExist("ahk_id" . HS3GuiHwnd) or WinExist("ahk_id" . HS4GuiHwnd) or WinExist("ahk_id" . HS4GuiHwnd))
		V1_P := V1_WinGetPos("A"), Window1X := V1_P.X, Window1Y := V1_P.Y, Window1W := V1_P.W, Window1H := V1_P.H
	V1_Gui("VersionUpdate: Show", "Hide")
	
	DetectHiddenWindows(true)
	V1_P := V1_WinGetPos("ahk_id" . VersionUpdateHwnd), Window2X := V1_P.X, Window2Y := V1_P.Y, Window2W := V1_P.W, Window2H := V1_P.H
	DetectHiddenWindows(false)
	V1_Gui(V1_A_Gui . ": +Disabled")	;thanks to this line user won't be able to interact with main hotstring window if TTStyling window is available
	if (Window1W)
	{
		NewWinPosX := Round(Window1X + (Window1W / 2) - (Window2W / 2))
		NewWinPosY := Round(Window1Y + (Window1H / 2) - (Window2H / 2))
		V1_Gui("VersionUpdate: Show", "AutoSize" . A_Space . "x" . NewWinPosX . A_Space . "y" . NewWinPosY, A_ScriptName . ":" . A_Space . TransA["Version / Update"])
	}
	else
	{
		V1_Gui("VersionUpdate: Show", "Center AutoSize", A_ScriptName . ":" . A_Space . TransA["Version / Update"])
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiVersionUpdate_DetermineConstraints()
{
	global	;assume-global mode
;Within a function, to create a set of variables that is local instead of global, declare OutputVar as a local variable prior to using command GuiControlGet, Pos. However, it is often also necessary to declare each variable in the set, due to a common source of confusion.
	local v_OutVarTemp := 0, 	v_OutVarTempX := 0, 	v_OutVarTempY := 0, 	v_OutVarTempW := 0, 	v_OutVarTempH := 0
		,v_OutVarTemp1 := 0, 	v_OutVarTemp1X := 0, 	v_OutVarTemp1Y := 0, 	v_OutVarTemp1W := 0, 	v_OutVarTemp1H := 0
		,v_OutVarTemp2 := 0, 	v_OutVarTemp2X := 0, 	v_OutVarTemp2Y := 0, 	v_OutVarTemp2W := 0, 	v_OutVarTemp2H := 0
		,v_OutVarTemp3 := 0, 	v_OutVarTemp3X := 0, 	v_OutVarTemp3Y := 0, 	v_OutVarTemp3W := 0, 	v_OutVarTemp3H := 0
							,v_xNext := 0, 		v_yNext := 0, 			v_wNext := 0, 			v_hNext := 0
		,WhichIsWider := 0
	
; Determine constraints, according to mock-up
	v_xNext := c_xmarg
	v_yNext := c_ymarg
	V1_GuiControl("Move", IdVerUpd1, "x" . v_xNext . "y" . v_yNext)
	v_yNext += c_HofText
	V1_GuiControl("Move", IdVerUpd3, "x" . v_xNext . "y" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdVerUpd3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := v_OutVarTempX + v_OutVarTempW + c_xmarg
	V1_GuiControl("Move", IdVerUpd4, "x" . v_xNext . "y" . v_yNext)
	v_yNext := c_ymarg
	V1_GuiControl("Move", IdVerUpd2, "x" . v_xNext . "y" . v_yNext)
	v_yNext := v_OutVarTempY + c_HofText + c_ymarg
	v_xNext := c_xmarg
	V1_GuiControl("Move", IdVerUpdCheckServ, "x" . v_xNext . "y" . v_yNext)
	v_yNext += c_HofButton + c_ymarg
	V1_GuiControl("Move", IdVerUpdDownload, "x" . v_xNext . "y" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdVerUpdCheckServ), v_OutVarTemp1X := V1_P.X, v_OutVarTemp1Y := V1_P.Y, v_OutVarTemp1W := V1_P.W, v_OutVarTemp1H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdVerUpdDownload), v_OutVarTemp2X := V1_P.X, v_OutVarTemp2Y := V1_P.Y, v_OutVarTemp2W := V1_P.W, v_OutVarTemp2H := V1_P.H
	WhichIsWider := Max(v_OutVarTemp1W, v_OutVarTemp2W)
	v_xNext := v_OutVarTemp1X + WhichIsWider + 2 * c_xmarg
	v_yNext := v_OutVarTemp1Y
	V1_GuiControl("Move", IdVerUpdCheckOnStart, "x" . v_xNext . "y" . v_yNext)
	v_yNext := v_OutVarTemp2Y
	V1_GuiControl("Move", IdVerUpdDwnlOnStart, "x" . v_xNext . "y" . v_yNext)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiVersionUpdate_CreateObjects()
{
	global	;assume-global mode
	local	ServerVer := "?.??.??"
	
	;1. Prepare MyAbout Gui
	V1_Gui("VersionUpdate: New", "-Resize +HwndVersionUpdateHwnd +Owner -MaximizeBox -MinimizeBox")
	V1_Gui("VersionUpdate: Margin", c_xmarg, c_ymarg)
	V1_Gui("VersionUpdate: Color", c_WindowColor, c_ControlColor)
	
	;2. Prepare all text objects according to mock-up.
	V1_Gui("VersionUpdate: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("VersionUpdate: Add", "Text", "x0 y0 HwndIdVerUpd1", TransA["Local version"] . ":")
	V1_Gui("VersionUpdate: Add", "Text", "x0 y0 HwndIdVerUpd2", AppVersion)
	V1_Gui("VersionUpdate: Add", "Text", "x0 y0 HwndIdVerUpd3", TransA["Repository version"] . ":")
	V1_Gui("VersionUpdate: Add", "Text", "x0 y0 HwndIdVerUpd4", ServerVer)
	V1_Gui("VersionUpdate: Add", "Button", "x0 y0 HwndIdVerUpdCheckServ gF_VerUpdCheckServ", TransA["Check repository version"])
	V1_Gui("VersionUpdate: Add", "Button", "x0 y0 HwndIdVerUpdDownload  gF_VerUpdDownload", TransA["Download repository version"])
	V1_Gui("VersionUpdate: Add", "Checkbox", "x0 y0 HwndIdVerUpdCheckOnStart gF_CheckUpdOnStart Checked" . ini_CheckRepo, TransA["Check if update is available on startup?"])
	V1_Gui("VersionUpdate: Add", "Checkbox", "x0 y0 HwndIdVerUpdDwnlOnStart gF_DwnlUpdOnStart Checked" . ini_DownloadRepo, TransA["Download if update is available on startup?"])
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiShortDef_DetermineConstraints() 
{
	global	;assume-global mode
;Within a function, to create a set of variables that is local instead of global, declare OutputVar as a local variable prior to using command GuiControlGet, Pos. However, it is often also necessary to declare each variable in the set, due to a common source of confusion.
	local v_OutVarTemp := 0, 	v_OutVarTempX := 0, 	v_OutVarTempY := 0, 	v_OutVarTempW := 0, 	v_OutVarTempH := 0
		,v_OutVarTemp1 := 0, 	v_OutVarTemp1X := 0, 	v_OutVarTemp1Y := 0, 	v_OutVarTemp1W := 0, 	v_OutVarTemp1H := 0
		,v_OutVarTemp2 := 0, 	v_OutVarTemp2X := 0, 	v_OutVarTemp2Y := 0, 	v_OutVarTemp2W := 0, 	v_OutVarTemp2H := 0
		,v_OutVarTemp3 := 0, 	v_OutVarTemp3X := 0, 	v_OutVarTemp3Y := 0, 	v_OutVarTemp3W := 0, 	v_OutVarTemp3H := 0
							,v_xNext := 0, 		v_yNext := 0, 			v_wNext := 0, 			v_hNext := 0
		,WhichIsWider := 0
	
; Determine constraints, according to mock-up
	v_xNext := c_xmarg
,	v_yNext := c_ymarg
	V1_GuiControl("Move", IdShortDefT1, "x" . v_xNext . "y" . v_yNext)	;Call Graphical User Interface
	V1_P := V1_ControlPos("Pos", IdShortDefT1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := v_OutVarTempX + v_OutVarTempW + c_xmarg
	V1_GuiControl("Move", IdShortDefT4, "x" . v_xNext . "y" . v_yNext)	;ⓘ
	v_xNext := c_xmarg
,	v_yNext += 2 * c_HofText
	V1_GuiControl("Move", IdShortDefT2, "x" . v_xNext . "y" . v_yNext)	;Current shortcut (hotkey):
	V1_P := V1_ControlPos("Pos", IdShortDefT2), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdShortDefT3, "x" . v_xNext . "y" . v_yNext)	;% ShortcutLong
	v_xNext := c_xmarg
,	v_yNext += c_HofText
	V1_GuiControl("Move", IdShortDefT9, "x" . v_xNext . "y" . v_yNext)	;Default shortcut (hotkey):
	v_xNext := v_OutVarTempX + v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdShortDefT10, "x" . v_xNext . "y" . v_yNext)	;Default shortcut (hotkey):
	V1_P := V1_ControlPos("Pos", IdShortDefT10), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := c_xmarg
	v_yNext += 2 * c_HofText
	V1_GuiControl("Move", IdShortDefT5, "x" . v_xNext . "y" . v_yNext)	;New shortcut (hotkey)
	V1_P := V1_ControlPos("Pos", IdShortDefT5), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := v_OutVarTempX + v_OutVarTempW + c_xmarg
	V1_GuiControl("Move", IdShortDefT6, "x" . v_xNext . "y" . v_yNext)	;ⓘ
	v_xNext := c_xmarg
,	v_yNext += 2 * c_HofText
	V1_GuiControl("Move", IdShortDefCB1, "x" . v_xNext . "y" . v_yNext)	;Windows key modifier
	V1_P := V1_ControlPos("Pos", IdShortDefCB1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := v_OutVarTempX + v_OutVarTempW + c_xmarg
	V1_GuiControl("Move", IdShortDefH1, "x" . v_xNext . "y" . v_yNext)	;HotkeyVar
	v_xNext := c_xmarg
,	v_yNext := v_OutVarTempY + v_OutVarTempH
	V1_GuiControl("Move", IdShortDefCB2, "x" . v_xNext . "y" . v_yNext)	;Tilde (~) key modifier
	V1_P := V1_ControlPos("Pos", IdShortDefH1), v_OutVarTemp1X := V1_P.X, v_OutVarTemp1Y := V1_P.Y, v_OutVarTemp1W := V1_P.W, v_OutVarTemp1H := V1_P.H	;reserve more space for text string
	v_wNext := v_OutVarTemp1W
	V1_GuiControl("Move", IdShortDefT3, "w" . v_wNext)
	V1_P := V1_ControlPos("Pos", IdShortDefCB2), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := v_OutVarTempX + v_OutVarTempW 
,	v_yNext := v_OutVarTempY 
	V1_GuiControl("Move", IdShortDefT7, "x" . v_xNext . "y" . v_yNext)
	v_xNext := c_xmarg
,	v_yNext := v_OutVarTempY + v_OutVarTempH + c_HofText

	V1_GuiControl("Move", IdShortDefCB3, "x" . v_xNext . "y" . v_yNext)	;ScrollLock
	V1_P := V1_ControlPos("Pos", IdShortDefCB3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdShortDefCB4, "x" . v_xNext . "y" . v_yNext)	;CapsLock
	V1_P := V1_ControlPos("Pos", IdShortDefCB4), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext += v_OutVarTempW + 2 * c_xmarg
	V1_GuiControl("Move", IdShortDefCB5, "x" . v_xNext . "y" . v_yNext)	;NumLock
	v_xNext := c_xmarg
,	v_yNext += 2 * c_HofText

	V1_GuiControl("Move", IdShortDefB1, "x" . v_xNext . "y" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdShortDefB1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := v_OutVarTempX + v_OutVarTempW + c_xmarg
	V1_GuiControl("Move", IdShortDefB2, "x" . v_xNext . "y" . v_yNext)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiShortDef_WhichModifier(WhichItem)
{
	global	;assume-global mode of operation
	local	IfWinModifier := false, IfTildeModifier := false, HotkeyVar := ""
,			IfScrollLock := false, IfCapsLock := false, IfNumLock := false
,			DynVarRef1 := "", a_ReturnVector := []

	DynVarRef1 := "ini_HK_" . WhichItem
	if (%DynVarRef1% != "")
	{
		if (InStr(%DynVarRef1%, "#"))
		{
			IfWinModifier 		:= true
,			HotkeyVar 		:= StrReplace(%DynVarRef1%, "#")
		}
		else
			HotkeyVar 		:= %DynVarRef1%
		if (InStr(%DynVarRef1%, "~"))
		{
			IfTildeModifier 	:= true
,			HotkeyVar 		:= StrReplace(%DynVarRef1%, "~")
		}
		else
			HotkeyVar 		:= %DynVarRef1%
		if (InStr(%DynVarRef1%, "CapsLock"))
		{
			IfCapsLock 		:= true
,			HotkeyVar			:= "none"				
		}
		if (InStr(%DynVarRef1%, "ScrollLock"))
		{
			IfScrollLock		:= true
,			HotkeyVar			:= "none"				
		}
		if (InStr(%DynVarRef1%, "NumLock"))
		{
			IfNumLock			:= true
,			HotkeyVar			:= "none"			
		}
	}
	a_ReturnVector[1] := IfWinModifier
,	a_ReturnVector[2] := IfTildeModifier
, 	a_ReturnVector[3] := IfCapsLock 
,	a_ReturnVector[4] := IfScrollLock
,	a_ReturnVector[5] := IfNumLock
,	a_ReturnVector[6] := HotkeyVar
	return a_ReturnVector
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiShortDef_CreateObjects(ItemName)
{
	global	;assume-global mode of operation
	local	IfWinModifier := false, IfTildeModifier := false, Mini := false, HotkeyVar := ""
,			IfScrollLock := false, IfCapsLock := false, IfNumLock := false
,			a_WhichKeys := []	;a_WhichKeys[1] := IfWinModifier, a_WhichKeys[2] := IfTildeModifer, a_WhichKeys[3] := IfCapsLock, a_WhichKeys[4] := IfScrollLock, a_WhichKeys[5] := HotkeyVar
	
	;1. Prepare Gui
	V1_Gui("ShortDef: New", "-Resize +HwndShortDefHwnd +Owner -MaximizeBox -MinimizeBox")
	V1_Gui("ShortDef: Margin", c_xmarg, c_ymarg)
	V1_Gui("ShortDef: Color", c_WindowColor, c_ControlColor)
	
	;2. Prepare all text objects according to mock-up.
	V1_Gui("ShortDef: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	
	if (InStr(ItemName, TransA["Call Graphical User Interface"]))
		V1_Gui("ShortDef: Add", "Text", "x0 y0 HwndIdShortDefT1", TransA["Call Graphical User Interface"])
	if (InStr(ItemName, TransA["Copy clipboard content into `"Enter hotstring`""]))
		V1_Gui("ShortDef: Add", "Text", "x0 y0 HwndIdShortDefT1", TransA["Copy clipboard content into `"Enter hotstring`""])
	if (InStr(ItemName, TransA["Undo the last hotstring"]))
		V1_Gui("ShortDef: Add", "Text", "x0 y0 HwndIdShortDefT1", TransA["Undo the last hotstring"])
	if (InStr(ItemName, TransA["Toggle triggerstring tips"]))
		V1_Gui("ShortDef: Add", "Text", "x0 y0 HwndIdShortDefT1", TransA["Toggle triggerstring tips"])
	
	V1_Gui("ShortDef: Add", "Text", "x0 y0 HwndIdShortDefT2", TransA["Current shortcut (hotkey):"])
	V1_Gui("ShortDef: Add", "Text", "x0 y0 HwndIdShortDefT9", TransA["Default shortcut (hotkey):"])
	
	if (InStr(ItemName, TransA["Call Graphical User Interface"]))
	{
		V1_Gui("ShortDef: Add", "Text", "x0 y0 HwndIdShortDefT3", F_ParseHotkey(ini_HK_Main, 		"space"))
		V1_Gui("ShortDef: Add", "Text", "x0 y0 HwndIdShortDefT10", F_ParseHotkey(c_dHK_CallGUI, 	"space"))
	}	
	if (InStr(ItemName, TransA["Copy clipboard content into `"Enter hotstring`""]))
	{
		V1_Gui("ShortDef: Add", "Text", "x0 y0 HwndIdShortDefT3", F_ParseHotkey(ini_HK_IntoEdit, 	"space"))
		V1_Gui("ShortDef: Add", "Text", "x0 y0 HwndIdShortDefT10", F_ParseHotkey(c_dHK_CopyClip, 	"space"))
	}	
	if (InStr(ItemName, TransA["Undo the last hotstring"]))
	{
		V1_Gui("ShortDef: Add", "Text", "x0 y0 HwndIdShortDefT3", F_ParseHotkey(ini_HK_UndoLH, 	"space"))
		V1_Gui("ShortDef: Add", "Text", "x0 y0 HwndIdShortDefT10", F_ParseHotkey(c_dHK_UndoLH, 	"space"))
	}	
	if (InStr(ItemName, TransA["Toggle triggerstring tips"]))
	{
		V1_Gui("ShortDef: Add", "Text", "x0 y0 HwndIdShortDefT3", F_ParseHotkey(ini_HK_ToggleTt, 	"space"))
		V1_Gui("ShortDef: Add", "Text", "x0 y0 HwndIdShortDefT10", F_ParseHotkey(c_dHK_ToggleTt, 	"space"))
	}	

	V1_Gui("ShortDef: Font", "s" . c_FontSize + 2 . A_Space . "cBlue", c_FontType)
	V1_Gui("ShortDef: Add", "Text", "x0 y0 HwndIdShortDefT4", "ⓘ")
	V1_Gui("ShortDef: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	
	if (InStr(ItemName, TransA["Call Graphical User Interface"]))
	{
		F_HK_CallGUIInfo := F_ShowLongTooltip.bind(TransA["F_HK_CallGUIInfo"])
		V1_GuiControl("+g", IdShortDefT4, F_HK_CallGUIInfo)
		a_WhichKeys := F_GuiShortDef_WhichModifier("Main")
	}
	if (InStr(ItemName, TransA["Copy clipboard content into `"Enter hotstring`""]))
	{
		F_HK_ClipCopyInfo := F_ShowLongTooltip.bind(TransA["F_HK_ClipCopyInfo"])
		V1_GuiControl("+g", IdShortDefT4, F_HK_ClipCopyInfo)
		a_WhichKeys := F_GuiShortDef_WhichModifier("IntoEdit")
	}
	if (InStr(ItemName, TransA["Undo the last hotstring"]))
	{
		F_HK_UndoInfo := F_ShowLongTooltip.bind(TransA["F_HK_UndoInfo"])
		V1_GuiControl("+g", IdShortDefT4, F_HK_UndoInfo)
		a_WhichKeys := F_GuiShortDef_WhichModifier("UndoLH")
	}
	if (InStr(ItemName, TransA["Toggle triggerstring tips"]))
	{
		F_HK_UndoInfo := F_ShowLongTooltip.bind(TransA["F_HK_ToggleTtInfo"])
		V1_GuiControl("+g", IdShortDefT4, F_HK_UndoInfo)
		a_WhichKeys := F_GuiShortDef_WhichModifier("ToggleTt")	
	}
	
	IfWinModifier 	 := a_WhichKeys[1]
, 	IfTildeModifier := a_WhichKeys[2]
, 	IfCapsLock 	 := a_WhichKeys[3]
, 	IfScrollLock 	 := a_WhichKeys[4]
,	IfNumLock		 := a_WhichKeys[5]
, 	HotkeyVar 	 := a_WhichKeys[6]
	
	V1_Gui("ShortDef: Add", "Text", "x0 y0 HwndIdShortDefT5", TransA["New shortcut (hotkey)"] . ":")
	V1_Gui("ShortDef: Font", "s" . c_FontSize + 2 . A_Space . "cBlue", c_FontType)
	V1_Gui("ShortDef: Add", "Text", "x0 y0 HwndIdShortDefT6", "ⓘ")
	V1_Gui("ShortDef: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	F_HK_GeneralInfo := F_ShowLongTooltip.bind(TransA["F_HK_GeneralInfo"])
	V1_GuiControl("+g", IdShortDefT6, F_HK_GeneralInfo)
	V1_Gui("ShortDef: Add", "Checkbox", "x0 y0 HwndIdShortDefCB1 Checked" . IfWinModifier, TransA["Windows key modifier"])
	V1_Gui("ShortDef: Add", "Hotkey", "x0 y0 HwndIdShortDefH1", HotkeyVar)
	V1_Gui("ShortDef: Add", "Checkbox", "x0 y0 HwndIdShortDefCB2 Checked" . IfTildeModifier, TransA["Tilde (~) key modifier"])
	V1_Gui("ShortDef: Add", "Checkbox", "x0 y0 HwndIdShortDefCB3 Checked" . IfScrollLock, "Scroll Lock")
	V1_Gui("ShortDef:	Add", "Checkbox", "x0 y0 HwndIdShortDefCB4 Checked" . IfCapsLock, "Caps Lock")
	V1_Gui("ShortDef:	Add", "Checkbox", "x0 y0 HwndIdShortDefCB5 Checked" . IfNumLock, "Num Lock")
	V1_Gui("ShortDef: Font", "s" . c_FontSize + 2 . A_Space . "cBlue", c_FontType)
	V1_Gui("ShortDef: Add", "Text", "x0 y0 HwndIdShortDefT7", "ⓘ")
	V1_Gui("ShortDef: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	F_HK_TildeModInfo := F_ShowLongTooltip.bind(TransA["F_HK_TildeModInfo"])
	V1_GuiControl("+g", IdShortDefT7, F_HK_TildeModInfo)
	V1_Gui("ShortDef: Add", "Button", "x0 y0 HwndIdShortDefB1 gF_ShortDefB1_SaveHotkey", TransA["Apply new hotkey"])
	V1_Gui("ShortDef: Add", "Button", "x0 y0 HwndIdShortDefB2 gF_ShortDefB2_RestoreHotkey", TransA["Restore default hotkey"])
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

F_ChangeMainWindowTitle()
{
	global	;assume-global mode of operation

	Switch F_WhichGui(), false
	{
		Case "HS3":
			V1_Gui("HS3: Show", "Hide", A_ScriptName . A_Space . A_Space . A_Space . A_Space . A_Space . "(" . F_ParseHotkey(ini_HK_Main, "space") . ")")
			V1_Gui("HS3: Show")
			V1_Gui("HS4: Show", "Hide", A_ScriptName . A_Space . A_Space . A_Space . A_Space . A_Space . "(" . F_ParseHotkey(ini_HK_Main, "space") . ")")
		Case "HS4": 
			V1_Gui("HS4: Show", "Hide", A_ScriptName . A_Space . A_Space . A_Space . A_Space . A_Space . "(" . F_ParseHotkey(ini_HK_Main, "space") . ")")
			V1_Gui("HS4: Show")
			V1_Gui("HS3: Show", "Hide", A_ScriptName . A_Space . A_Space . A_Space . A_Space . A_Space . "(" . F_ParseHotkey(ini_HK_Main, "space") . ")")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_PresentShortcut()	;of the function chosen in the menu, as in Config.ini. It was calculated from the displayed text, which does not contain all details (Shift, ~)
{
	global	;assume-global mode of operation
	if (InStr(V1_A_ThisMenuItem, TransA["Call Graphical User Interface"]))
		return ini_HK_Main
	if (InStr(V1_A_ThisMenuItem, TransA["Copy clipboard content into `"Enter hotstring`""]))
		return ini_HK_IntoEdit
	return InStr(V1_A_ThisMenuItem, TransA["Undo the last hotstring"]) ? ini_HK_UndoLH : ini_HK_ToggleTt
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShortDefB2_RestoreHotkey()
{
	global	;assume-global mode of operation
	local	OldHotkey := "", WindowKey := false
	
	OldHotkey := F_PresentShortcut()

	if (InStr(V1_A_ThisMenuItem, TransA["Call Graphical User Interface"]))
	{
		if (OldHotkey != "none")	
			V1_Hotkey(OldHotkey, "F_GUIInit", "Off")
		ini_HK_Main := c_dHK_CallGUI
		V1_GuiControl("", IdShortDefCB3, "0")
		V1_GuiControl("", IdShortDefCB4, "0")
		V1_GuiControl("", IdShortDefCB5, "0")
		V1_HotkeyIf(V1_NotSilent)
		V1_Hotkey(ini_HK_Main, "F_GUIInit", "On")
		V1_HotkeyIf()	;To turn off context sensitivity (that is, to make subsequently-created hotkeys work in all windows)
		V1_GuiControl("", IdShortDefT3, F_ParseHotkey(ini_HK_Main, "space"))
		V1_IniWrite(ini_HK_Main, ini_HADConfig, "Configuration", "HK_Main")
		V1_Menu("Submenu1Shortcuts", "Rename", V1_A_ThisMenuItem, TransA["Call Graphical User Interface"] . "`t" . F_ParseHotkey(ini_HK_Main, 	"space"))
		F_ChangeMainWindowTitle()
	}

	if (InStr(V1_A_ThisMenuItem, TransA["Copy clipboard content into `"Enter hotstring`""]))
	{
		if (OldHotkey != "none")
		{
			V1_Hotkey("IfWinExist", "ahk_id" HS3GuiHwnd)
			V1_Hotkey(OldHotkey, "F_PasteFromClipboard", "Off")
			V1_Hotkey("IfWinExist", "ahk_id" HS4GuiHwnd)
			V1_Hotkey(OldHotkey, "F_PasteFromClipboard", "Off")
			V1_Hotkey("IfWinExist")	;To turn off context sensitivity (that is, to make subsequently-created hotkeys work in all windows)
		}
		ini_HK_IntoEdit := c_dHK_CopyClip
		V1_GuiControl("", IdShortDefCB3, "0")
		V1_GuiControl("", IdShortDefCB4, "0")
		V1_GuiControl("", IdShortDefCB5, "0")
		V1_Hotkey("IfWinExist", "ahk_id" HS3GuiHwnd)
		V1_Hotkey(ini_HK_IntoEdit, "F_PasteFromClipboard", "On")
		V1_Hotkey("IfWinExist", "ahk_id" HS4GuiHwnd)
		V1_Hotkey(ini_HK_IntoEdit, "F_PasteFromClipboard", "On")
		V1_Hotkey("IfWinExist")	;To turn off context sensitivity (that is, to make subsequently-created hotkeys work in all windows)
		V1_GuiControl("", IdShortDefT3, F_ParseHotkey(ini_HK_IntoEdit, "space"))
		V1_IniWrite(ini_HK_IntoEdit, ini_HADConfig, "Configuration", "HK_IntoEdit")
		V1_Menu("Submenu1Shortcuts", "Rename", V1_A_ThisMenuItem, TransA["Copy clipboard content into `"Enter hotstring`""] . "`t" . F_ParseHotkey(ini_HK_IntoEdit, "space"))
	}

	if (InStr(V1_A_ThisMenuItem, TransA["Undo the last hotstring"]))
	{
		if (ini_HotstringUndo)
		{
			; OutputDebug, % "OldHotkey:" . A_Space . OldHotkey . "`n"
			if (OldHotkey != "none")
				V1_Hotkey(OldHotkey, "F_Undo", "Off")
			ini_HK_UndoLH := c_dHK_UndoLH	;set default (d) hotkey (HK)
			V1_Hotkey(ini_HK_UndoLH, "F_Undo", "On")
		}
		else
		{
			if (OldHotkey != "none")
				V1_Hotkey(OldHotkey, "F_Undo", "Off")
			ini_HK_UndoLH := c_dHK_UndoLH	;set default (d) hotkey (HK)
			V1_Hotkey(ini_HK_UndoLH, "F_Undo", "Off")
		}
		V1_GuiControl("", IdShortDefCB3, "0")
		V1_GuiControl("", IdShortDefCB4, "0")
		V1_GuiControl("", IdShortDefCB5, "0")
		V1_GuiControl("", IdShortDefT3, F_ParseHotkey(ini_HK_UndoLH, "space"))
		V1_IniWrite(ini_HK_UndoLH, ini_HADConfig, "Configuration", "HK_UndoLH")
		; OutputDebug, % "V1_A_ThisMenuItem:" . A_Space . V1_A_ThisMenuItem . "ini_HK_UndoLH:" . A_Space . ini_HK_UndoLH . "`n"
		V1_Menu("Submenu1Shortcuts", "Rename", V1_A_ThisMenuItem, TransA["Undo the last hotstring"] . "`t" . F_ParseHotkey(ini_HK_UndoLH, "space"))
	}

	if (InStr(V1_A_ThisMenuItem, TransA["Toggle triggerstring tips"]))
	{
		if (OldHotkey != "none")	
			V1_Hotkey(OldHotkey, "F_ToggleTt", "Off")
		ini_HK_ToggleTt := "none"
		V1_GuiControl("", IdShortDefT3, F_ParseHotkey(ini_HK_ToggleTt, "space"))
		V1_GuiControl("", IdShortDefCB1, "0")
		V1_GuiControl("", IdShortDefCB2, "0")
		V1_GuiControl("", IdShortDefCB3, "0")
		V1_GuiControl("", IdShortDefCB4, "0")
		V1_GuiControl("", IdShortDefCB5, "0")
		V1_IniWrite(ini_HK_ToggleTt, ini_HADConfig, "Configuration", "HK_ToggleTt")
		V1_Menu("Submenu1Shortcuts", "Rename", V1_A_ThisMenuItem, TransA["Toggle triggerstring tips"] . "`t" . F_ParseHotkey(ini_HK_ToggleTt, "space"))
	}
	ShortDefGuiEscape()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShortDefB1_SaveHotkey()
{
	global	;assume-global mode of operation
	local	OldHotkey := "", WindowKey := false, TildeKey := false
	
	OldHotkey := F_PresentShortcut()	;before it is changed
	if (InStr(V1_A_ThisMenuItem, TransA["Call Graphical User Interface"]))
		F_InterpretNewDynHK(WhichHK := "Main")
	if (InStr(V1_A_ThisMenuItem, TransA["Copy clipboard content into `"Enter hotstring`""]))
		F_InterpretNewDynHK(WhichHK := "IntoEdit")
	if (InStr(V1_A_ThisMenuItem, TransA["Undo the last hotstring"]))
		F_InterpretNewDynHK(WhichHK := "UndoLH")
	if (InStr(V1_A_ThisMenuItem, TransA["Toggle triggerstring tips"]))
		F_InterpretNewDynHK(WhichHK := "ToggleTt")


	if (InStr(V1_A_ThisMenuItem, TransA["Call Graphical User Interface"]))
	{
		V1_GuiControl("", IdShortDefT3, F_ParseHotkey(ini_HK_Main, "space"))
		if (ini_HK_Main != "none")
		{
			V1_HotkeyIf(V1_NotSilent)
			if (OldHotkey != "None")
				V1_Hotkey(OldHotkey, "F_GUIInit", "Off")
			V1_Hotkey(ini_HK_Main, "F_GUIInit", "On")
			V1_HotkeyIf()	;To turn off context sensitivity (that is, to make subsequently-created hotkeys work in all windows)
		}
		else
		{
			V1_HotkeyIf(V1_NotSilent)
			V1_Hotkey(OldHotkey, "F_GUIInit", "Off")
			V1_HotkeyIf()	;To turn off context sensitivity (that is, to make subsequently-created hotkeys work in all windows)
		}	
		V1_Menu("Submenu1Shortcuts", "Rename", V1_A_ThisMenuItem, TransA["Call Graphical User Interface"] . "`t" . F_ParseHotkey(ini_HK_Main, "space"))
		F_ChangeMainWindowTitle()
	}

	if (InStr(V1_A_ThisMenuItem, TransA["Copy clipboard content into `"Enter hotstring`""]))
	{
		V1_GuiControl("", IdShortDefT3, F_ParseHotkey(ini_HK_IntoEdit, "space"))
		if (ini_HK_IntoEdit != "none")
		{
			V1_Hotkey("IfWinExist", "ahk_id" HS3GuiHwnd)
			if (OldHotkey != "None")
				V1_Hotkey(OldHotkey, "F_PasteFromClipboard", "Off")
			V1_Hotkey(ini_HK_IntoEdit, "F_PasteFromClipboard", "On")
			V1_Hotkey("IfWinExist", "ahk_id" HS4GuiHwnd)
			if (OldHotkey != "None")
				V1_Hotkey(OldHotkey, "F_PasteFromClipboard", "Off")
			V1_Hotkey(ini_HK_IntoEdit, "F_PasteFromClipboard", "On")
			V1_Hotkey("IfWinExist")	;To turn off context sensitivity (that is, to make subsequently-created hotkeys work in all windows)
		}
		else
		{
			V1_Hotkey("IfWinExist", "ahk_id" HS3GuiHwnd)
			if (OldHotkey != "None")
				V1_Hotkey(OldHotkey, "F_PasteFromClipboard", "Off")
			V1_Hotkey("IfWinExist", "ahk_id" HS4GuiHwnd)
			if (OldHotkey != "None")
				V1_Hotkey(OldHotkey, "F_PasteFromClipboard", "Off")
			V1_Hotkey("IfWinExist")	;To turn off context sensitivity (that is, to make subsequently-created hotkeys work in all windows)
		}
		V1_Menu("Submenu1Shortcuts", "Rename", V1_A_ThisMenuItem, TransA["Copy clipboard content into `"Enter hotstring`""] . "`t" . F_ParseHotkey(ini_HK_IntoEdit, "space"))
	}

	if (InStr(V1_A_ThisMenuItem, TransA["Undo the last hotstring"]))
	{
		V1_GuiControl("", IdShortDefT3, F_ParseHotkey(ini_HK_UndoLH, "space"))
		; OutputDebug, % "ini_HK_UndoLH:" . ini_HK_UndoLH . "`n"
		if (ini_HK_UndoLH != "none")
		{
			if (OldHotkey != "None")
				V1_Hotkey(OldHotkey, "F_Undo", "Off")
			V1_Hotkey(ini_HK_UndoLH, "F_Undo", "On")
		}
		else
		{
			if (OldHotkey != "None")
				V1_Hotkey(OldHotkey, "F_Undo", "Off")
		}	
		V1_Menu("Submenu1Shortcuts", "Rename", V1_A_ThisMenuItem, TransA["Undo the last hotstring"] . "`t" . F_ParseHotkey(ini_HK_UndoLH, "space"))
	}

	if (InStr(V1_A_ThisMenuItem, TransA["Toggle triggerstring tips"]))
	{
		V1_GuiControl("", IdShortDefT3, F_ParseHotkey(ini_HK_ToggleTt, "space"))
		if (ini_HK_ToggleTt != "none")
		{
			V1_Hotkey(OldHotkey, "F_ToggleTt", "Off")
			V1_Hotkey(ini_HK_ToggleTt, "F_ToggleTt", "On")
			F_UpdateStateOfLockKeys(ini_HK_ToggleTt, ini_TTTtEn)
			Switch ini_HK_ToggleTt, false
			{
				Case "ScrollLock":	SetScrollLockState("AlwaysOff")
				Case "CapsLock":	SetCapsLockState("AlwaysOff")
				Case "NumLock":	SetNumLockState("AlwaysOff")
			}
		}
		else
		{
			V1_Hotkey(OldHotkey, "F_ToggleTt", "Off")
			Switch OldHotkey, false
			{
				Case "ScrollLock":	SetScrollLockState()	;If last parameter is omitted, the AlwaysOn/Off attribute of the key is removed (if present). 
				Case "CapsLock":	SetCapsLockState()	;If last parameter is omitted, the AlwaysOn/Off attribute of the key is removed (if present). 
				Case "NumLock":	SetNumLockState()	;If last parameter is omitted, the AlwaysOn/Off attribute of the key is removed (if present). 
			}	
		}
		V1_Menu("Submenu1Shortcuts", "Rename", V1_A_ThisMenuItem, TransA["Toggle triggerstring tips"] . "`t" . F_ParseHotkey(ini_HK_ToggleTt, "space"))
	}
	ShortDefGuiEscape()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiShortDef(ItemName)
{
	global	;assume-global mode of operation
	local Window1X := 0, Window1Y := 0, Window1W := 0, Window1H := 0
		,Window2X := 0, Window2Y := 0, Window2W := 0, Window2H := 0
		,NewWinPosX := 0, NewWinPosY := 0
	
	; OutputDebug, % "ItemName:" . A_Space . ItemName . "`n"
	F_GuiShortDef_CreateObjects(ItemName)
	F_GuiShortDef_DetermineConstraints()
	
	V1_Gui(V1_A_Gui . ": +Disabled")	;thanks to this line user won't be able to interact with main hotstring window if TTStyling window is available
	if (WinExist("ahk_id" . HS3GuiHwnd) or WinExist("ahk_id" . HS3GuiHwnd) or WinExist("ahk_id" . HS4GuiHwnd) or WinExist("ahk_id" . HS4GuiHwnd))
		V1_P := V1_WinGetPos("A"), Window1X := V1_P.X, Window1Y := V1_P.Y, Window1W := V1_P.W, Window1H := V1_P.H
	V1_Gui("ShortDef: Show", "Hide")
	
	DetectHiddenWindows(true)
	V1_P := V1_WinGetPos("ahk_id" . ShortDefHwnd), Window2X := V1_P.X, Window2Y := V1_P.Y, Window2W := V1_P.W, Window2H := V1_P.H
	DetectHiddenWindows(false)
	if (Window1W)
	{
		NewWinPosX := Round(Window1X + (Window1W / 2) - (Window2W / 2))
		NewWinPosY := Round(Window1Y + (Window1H / 2) - (Window2H / 2))
		V1_Gui("ShortDef: Show", "AutoSize" . A_Space . "x" . NewWinPosX . A_Space . "y" . NewWinPosY, A_ScriptName . ":" . A_Space . TransA["Shortcut (hotkey) definition"])
	}
	else
	{
		V1_Gui("ShortDef: Show", "Center AutoSize", A_ScriptName . ":" . A_Space . TransA["Shortcut (hotkey) definition"])
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiShowIntro()
{
	global	;assume-global mode
	local	v_xNext := 0,	v_yNext := 0, v_wNext := 0,	v_hNext := 0
			,v_OutVarTemp := 0, 	v_OutVarTempX := 0, 	v_OutVarTempY := 0, 	v_OutVarTempW := 0, 	v_OutVarTempH := 0
			,v_OutVarTemp1 := 0, 	v_OutVarTemp1X := 0, 	v_OutVarTemp1Y := 0, 	v_OutVarTemp1W := 0, 	v_OutVarTemp1H := 0
			,WhichGui := ""
	
	;1. Prepare MyAbout Gui
	V1_Gui("ShowIntro: New", "-Resize +HwndShowIntroGuiHwnd +Owner -MaximizeBox -MinimizeBox", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Introduction"])
	V1_Gui("ShowIntro: Margin", c_xmarg, c_ymarg)
	V1_Gui("ShowIntro: Color", c_WindowColor, c_ControlColor)
	
	TransA["ShowInfoText"] := StrReplace(TransA["ShowInfoText"], "``n", "`n")
	;2. Prepare all text objects according to mock-up.
	V1_Gui("ShowIntro: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("ShowIntro: Add", "Text", "x0 y0 HwndIdIntroLine1", TransA["Welcome to Hotstrings application!"])
	V1_Gui("ShowIntro: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("ShowIntro: Add", "Text", "x0 y0 HwndIdIntroLine2", TransA["ShowInfoText"])
	V1_Gui("ShowIntro: Add", "Text", "x0 y0 HwndIdIntroLine3", TransA["I wish you good work with Hotstrings and DFTBA (Don't Forget to be Awsome)!"])
	V1_Gui("ShowIntro: Add", "Button", "x0 y0 HwndIdIntroOkButton gShowIntroGuiClose", TransA["OK"])
	if (A_IsCompiled)
		V1_Gui("ShowIntro: Add", "Picture", "x0 y0 HwndIdIntroPicture w96 h96 Icon", A_ScriptFullPath)
	else
		V1_Gui("ShowIntro: Add", "Picture", "x0 y0 HwndIdIntroPicture w96 h96", AppIcon)

	V1_Gui("ShowIntro: Add", "CheckBox", "x0 y0 HwndIdIntroCheckbox vIntroCheckbox gF_ShowIntroCheckbox", TransA["Show Introduction window after application is restarted?"])

	;3. Determine constraints
	v_xNext := c_xmarg
,	v_yNext := c_ymarg
	V1_GuiControl("Move", IdIntroLine1, "x" . v_xNext . "y" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdIntroLine1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_yNext := v_OutVarTempY + v_OutVarTempH + 2 * c_ymarg
	V1_GuiControl("Move", IdIntroLine2, "x" . v_xNext . "y" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdIntroLine2), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_yNext := v_OutVarTempY + v_OutVarTempH + 2 * c_ymarg
	V1_GuiControl("Move", IdIntroLine3, "x" . v_xNext . "y" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdIntroLine3), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := v_OutVarTempW // 2
,	v_yNext := v_OutVarTempY + v_OutVarTempH + 2 * c_ymarg
	V1_P := V1_ControlPos("Pos", IdIntroOkButton), v_OutVarTemp1X := V1_P.X, v_OutVarTemp1Y := V1_P.Y, v_OutVarTemp1W := V1_P.W, v_OutVarTemp1H := V1_P.H
	v_wNext := v_OutVarTemp1W + 2 * c_xmarg
	V1_GuiControl("Move", IdIntroOkButton, "x" . v_xNext . "y" . v_yNext . "w" . v_wNext)
	v_xNext := v_OutVarTempX + v_OutVarTempW + 10 * c_xmarg
,	v_yNext := v_OutVarTempY
	V1_GuiControl("Move", IdIntroPicture, "x" . v_xNext . "y" . v_yNext)
	V1_P := V1_ControlPos("Pos", IdIntroOkButton), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := c_xmarg
,	v_yNext := v_OutVarTempY + v_OutVarTempH + c_ymarg
	V1_GuiControl("Move", IdIntroCheckbox, "x" . v_xNext . "y" . v_yNext)
	
	V1_GuiControl("", IdIntroCheckbox, ini_ShowIntro)	;load initial value
	if (WhichGui := F_WhichGui() )
		V1_Gui(WhichGui . ": +Disabled")	;thanks to this line user won't be able to interact with main hotstring window if TTStyling window is available
	V1_Gui("ShowIntro: Show", "AutoSize Center")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShowIntroCheckbox()
{
	global	;assume-global mode
	V1_Gui("ShowIntro: Submit", "NoHide")
	ini_ShowIntro := IntroCheckbox
	V1_IniWrite(ini_ShowIntro, ini_HADConfig, "Configuration", "ShowIntro")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShowLongTooltip(string, *)
{
	ToolTip(StrReplace(string, "``n", "`n"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
UpdateLibraryCounter(v_LibHotstringCnt, v_TotalHotstringCnt)	;definitions in the selected library / all definitions / all definitions together with positions of hotstring menus
{
	global	;assume-global mode of operation
	local	Counter := v_LibHotstringCnt . " / " . v_TotalHotstringCnt . " / " . v_TotalHotstringCnt + F_CountMenuPositions()
	V1_GuiControl("", IdText12, Counter)	;Text: Puts new contents into the control.
	V1_GuiControl("", IdText12b, Counter)	;Text: Puts new contents into the control.
}

F_CountMenuPositions()	;of all definitions loaded into memory
{
	global	;assume-global mode of operation
	local	Count := 0, key := 0, value := ""
	for key, value in a_OutputFunction
		if (value = "MSI") or (value = "MCL")
			Count += StrSplit(a_Hotstring[key], c_MHDelimiter).Length
	return Count
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ReadUserInputs(&TextInsert, &NewOptions, &SendFun) ;return true (1) in case of any problem. 
{
	global 	;assume-global mode of operation
	local	WhichGUI := F_WhichGui()

	V1_Gui(WhichGUI . ":" . A_Space . "Submit", "NoHide")	;I don't know how to combine these 2x lines into 1.
	V1_Gui(WhichGUI . ":" . A_Space . "+OwnDialogs")

	if (v_Triggerstring = "")
	{
		V1_MsgBox(64, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Triggerstring cannot be empty if you wish to add new hotstring"] . ".")
		return true
	}
	if (Trim(v_Triggerstring) = "")
	{
		V1_MsgBox(48 + 4, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Triggerstring contains only white characters. Are you sure to continue?"])
		if (V1_MsgResult = "No")
			return true
	}
	if InStr(v_SelectFunction, "Menu")
	{
		if ((RTrim(v_EnterHotstring) = "") and (RTrim(v_EnterHotstring1) = "") and (RTrim(v_EnterHotstring2) = "") and (RTrim(v_EnterHotstring3) = "") and (RTrim(v_EnterHotstring4) = "") and (RTrim(v_EnterHotstring5) = "") and (RTrim(v_EnterHotstring6) = "")) ;hotstring can start from white character
		{
			V1_MsgBox("324", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Hotstring text is blank. Do you want to proceed?"])
			if (V1_MsgResult = "No")
				return true
		}
		v_EnterHotstring := RTrim(v_EnterHotstring) ;hotstring can start from white character
		if (v_EnterHotstring != "")
		{
			v_EnterHotstring := StrReplace(v_EnterHotstring, "`n", "``n")	;in case of multiline content all CR & LF are automatically converted to `n
			TextInsert .=  v_EnterHotstring
		}
		v_EnterHotstring1 := RTrim(v_EnterHotstring1) ;hotstring can start from white character
		if (v_EnterHotstring1 != "")
		{
			v_EnterHotstring1 := StrReplace(v_EnterHotstring1, "`n", "``n")	;in case of multiline content all CR & LF are automatically converted to `n
			TextInsert .= c_MHDelimiter . v_EnterHotstring1
		}
		v_EnterHotstring2 := RTrim(v_EnterHotstring2) ;hotstring can start from white character
		if (v_EnterHotstring2 != "")
		{
			v_EnterHotstring2 := StrReplace(v_EnterHotstring2, "`n", "``n")	;in case of multiline content all CR & LF are automatically converted to `n
			TextInsert .= c_MHDelimiter . v_EnterHotstring2
		}
		v_EnterHotstring3 := RTrim(v_EnterHotstring3) ;hotstring can start from white character
		if (v_EnterHotstring3 != "")
		{
			v_EnterHotstring3 := StrReplace(v_EnterHotstring3, "`n", "``n")	;in case of multiline content all CR & LF are automatically converted to `n
			TextInsert .= c_MHDelimiter . v_EnterHotstring3
		}
		v_EnterHotstring4 := RTrim(v_EnterHotstring4) ;hotstring can start from white character
		if (v_EnterHotstring4 != "")
		{
			v_EnterHotstring4 := StrReplace(v_EnterHotstring4, "`n", "``n")	;in case of multiline content all CR & LF are automatically converted to `n
			TextInsert .= c_MHDelimiter . v_EnterHotstring4
		}
		v_EnterHotstring5 := RTrim(v_EnterHotstring5) ;hotstring can start from white character
		if (v_EnterHotstring5 != "")
		{
			v_EnterHotstring5 := StrReplace(v_EnterHotstring5, "`n", "``n")	;in case of multiline content all CR & LF are automatically converted to `n
			TextInsert .= c_MHDelimiter . v_EnterHotstring5
		}
		v_EnterHotstring6 := RTrim(v_EnterHotstring6) ;hotstring can start from white character
		if (v_EnterHotstring6 != "")
		{
			v_EnterHotstring6 := StrReplace(v_EnterHotstring6, "`n", "``n")	;in case of multiline content all CR & LF are automatically converted to `n
			TextInsert .= c_MHDelimiter . v_EnterHotstring6
		}
	}
	else
	{
		v_EnterHotstring := RTrim(v_EnterHotstring)
		if (v_EnterHotstring = "") and (v_SelectFunction != TransA["Picture (P)"]) and (v_SelectFunction != TransA["Run (R)"])
		{
			V1_MsgBox(c_MB_I_Question + c_MB_B_YesNo, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Hotstring text is blank. Do you want to proceed?"])
			if (V1_MsgResult = "No")
				return true
		}
		else
		{
			v_EnterHotstring := StrReplace(v_EnterHotstring, "`n", "``n")	;in case of multiline content all CR & LF are automatically converted to `n
		,	TextInsert := v_EnterHotstring
		}
	}
	if (v_SelectFunction == TransA["Picture (P)"])	;validation of v_EnterHotstring
	{
		if (v_EnterHotstring = "")
		{
			V1_MsgBox(c_MB_I_Question + c_MB_B_YesNo, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Path to picture file is blank. Do you want to select it now from inteactive GUI?"])
			if (V1_MsgResult = "No")
				return true
			if (V1_MsgResult = "Yes")
				v_EnterHotstring := V1_FileSelectFile("3", A_MyDocuments, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Select picture filename"], "*.jpg; *.png; *.gif")	;3 = 1 (File Must Exist) + 2 (Path Must Exist)
			TextInsert := v_EnterHotstring
		}
		else
		{
			v_EnterHotstring := Trim(v_EnterHotstring)
		,	TextInsert := v_EnterHotstring
		}
		if (!FileExist(v_EnterHotstring))
		{
			V1_MsgBox(c_MB_I_Question, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Content of this text field is not file path or file wasn't found. For ouput function `"Picture (P)`" it is required to enter correct filepath."] . "`n`n" . TransA["Leave this field empty and then press `"Add/Edit hotstring (F9)`" again to get GUI enabling file selection."])
			return true
		}	
	}
	if (v_SelectFunction == TransA["Run (R)"])
	{
		if (v_EnterHotstring = "")
		{
			V1_MsgBox(c_MB_I_Question + c_MB_B_YesNo, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Path to executable file is blank. Do you want to select it now from inteactive GUI?"])
			if (V1_MsgResult = "No")
				return true
			if (V1_MsgResult = "Yes")
				v_EnterHotstring := V1_FileSelectFile("3", A_MyDocuments, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Select executable file"], "*.exe")	;3 = 1 (File Must Exist) + 2 (Path Must Exist)
			TextInsert := v_EnterHotstring
		}
		else
		{
			v_EnterHotstring := Trim(v_EnterHotstring)
		,	TextInsert := v_EnterHotstring
		}
		if (!FileExist(v_EnterHotstring))
		{
			V1_MsgBox(c_MB_I_Question + c_MB_B_YesNo, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Content of this text field is not recognized as file path or file wasn't found."] . "`n`n" . TransA["Do you want to continue?"] . "`n`n" . TransA["If you answer `"Yes`", new definition will be added just as you've entered it."] . "`n" . TransA["If you answer `"No`", you'll get a chance to try again."] . "`n`n" . TransA["Leave this field empty and then press `"Add/Edit hotstring (F9)`" again to get GUI enabling file selection."])
			if (V1_MsgResult = "No")
				return true
		}	
	}	
	if (!v_SelectHotstringLibrary) or (v_SelectHotstringLibrary = TransA["↓ Click here to select hotstring library ↓"])
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Choose existing hotstring library file before saving new (triggerstring, hotstring) definition!"])
		return true
	}
	if (v_OptionImmediateExecute)
		NewOptions .= "*"
	Switch v_RadioCaseGroup, false
	{
		Case 2: NewOptions .= "C"
		Case 3: NewOptions .= "C1"
		Case 4: NewOptions .= "C2"
	}
	if (v_OptionNoBackspace)
		NewOptions .= "B0"
	if (v_OptionInsideWord)
		NewOptions .= "?"
	if (v_OptionNoEndChar)
		NewOptions .= "O"
	if (v_OptionReset)
		NewOptions .= "Z"

	if (NewOptions == "")
		V1_MsgBox(c_MB_I_Question + c_MB_B_YesNo, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["You've left no triggerstring option selected. It is strongly recommended to mark at least `"Z`". Unless you know what you're doing."] . "`n`n" . TransA["Do you want to continue?"] . "`n`n" . TransA["If you answer `"Yes`", new definition will be added with no triggerstring option selected."] . "`n" . TransA["If you answer `"No`", you'll get a chance to try again."])
		if (V1_MsgResult = "No")
			return true

	Switch v_SelectFunction, false
	{
		Case "Clipboard (CL)":				SendFun := "CL"
		Case "SendInput (SI)": 				SendFun := "SI"
		Case "Menu & Clipboard (MCL)": 		SendFun := "MCL"
		Case "Menu & SendInput (MSI)": 		SendFun := "MSI"
		Case "SendRaw (SR)":				SendFun := "SR"
		Case "SendPlay (SP)":				SendFun := "SP"
		Case "SendEvent (SE)":				SendFun := "SE"
		Case TransA["Special function 1 (S1)"]: SendFun := "S1"
		Case TransA["Special function 2 (S2)"]: SendFun := "S2"
		Case TransA["Picture (P)"]:			SendFun := "P"
		Case TransA["Run (R)"]:				SendFun := "R"
	}

	if (SendFun = "SI") or (SendFun = "MSI") or (SendFun = "SE") or (SendFun = "S1") or (SendFun = "S2")
		{	; provide warning to user if definition contains one of the escaped characters: {}^!+#
			WhichEscape := "{"
			if (InStr(TextInsert, WhichEscape))
				{
					if (RegExMatch(TextInsert, "[^{]\" . WhichEscape . "|\" . WhichEscape . "[^}]|[^}]\" . WhichEscape . "$"))
						return F_MessageAboutEscapedCharacter(WhichEscape)
				}
			WhichEscape := "}"
			if (InStr(TextInsert, WhichEscape))
				{
					if (RegExMatch(TextInsert, "[^{]\" . WhichEscape . "|\" . WhichEscape . "[^}]|[^}]\" . WhichEscape . "$"))
						return F_MessageAboutEscapedCharacter(WhichEscape)
				}
			WhichEscape := "^"
			if (InStr(TextInsert, WhichEscape))
				{
					if (RegExMatch(TextInsert, "[^{]\" . WhichEscape . "|\" . WhichEscape . "[^}]|[^}]\" . WhichEscape . "$"))
						return F_MessageAboutEscapedCharacter(WhichEscape)
				}
			WhichEscape := "!"
			if (InStr(TextInsert, WhichEscape))
				{
					if (RegExMatch(TextInsert, "[^{]\" . WhichEscape . "|\" . WhichEscape . "[^}]|[^}]\" . WhichEscape . "$"))
						return F_MessageAboutEscapedCharacter(WhichEscape)
				}
			WhichEscape := "+"
			if (InStr(TextInsert, WhichEscape))
				{
					if (RegExMatch(TextInsert, "[^{]\" . WhichEscape . "|\" . WhichEscape . "[^}]|[^}]\" . WhichEscape . "$"))
						return F_MessageAboutEscapedCharacter(WhichEscape)
				}
			WhichEscape := "#"
			if (InStr(TextInsert, WhichEscape))
				{
					if (RegExMatch(TextInsert, "[^{]\" . WhichEscape . "|\" . WhichEscape . "[^}]|[^}]\" . WhichEscape . "$"))
						return F_MessageAboutEscapedCharacter(WhichEscape)
				}
		}
	if (SendFun = "SP")
		{
			V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], TransA["`"SP`" or SendPlay may have no effect at all if UAC is enabled, even if the script is running as an administrator. For more information, refer to the AutoHotkey FAQ (help)."])
			WhichEscape := "{"
			if (InStr(TextInsert, WhichEscape))
				{
					if (RegExMatch(TextInsert, "[^{]\" . WhichEscape . "|\" . WhichEscape . "[^}]|[^}]\" . WhichEscape . "$"))
						return F_MessageAboutEscapedCharacter(WhichEscape)
				}
			WhichEscape := "}"
			if (InStr(TextInsert, WhichEscape))
				{
					if (RegExMatch(TextInsert, "[^{]\" . WhichEscape . "|\" . WhichEscape . "[^}]|[^}]\" . WhichEscape . "$"))
						return F_MessageAboutEscapedCharacter(WhichEscape)
				}
			WhichEscape := "^"
			if (InStr(TextInsert, WhichEscape))
				{
					if (RegExMatch(TextInsert, "[^{]\" . WhichEscape . "|\" . WhichEscape . "[^}]|[^}]\" . WhichEscape . "$"))
						return F_MessageAboutEscapedCharacter(WhichEscape)
				}
			WhichEscape := "!"
			if (InStr(TextInsert, WhichEscape))
				{
					if (RegExMatch(TextInsert, "[^{]\" . WhichEscape . "|\" . WhichEscape . "[^}]|[^}]\" . WhichEscape . "$"))
						return F_MessageAboutEscapedCharacter(WhichEscape)
				}
			WhichEscape := "+"
			if (InStr(TextInsert, WhichEscape))
				{
					if (RegExMatch(TextInsert, "[^{]\" . WhichEscape . "|\" . WhichEscape . "[^}]|[^}]\" . WhichEscape . "$"))
						return F_MessageAboutEscapedCharacter(WhichEscape)
				}
			WhichEscape := "#"
			if (InStr(TextInsert, WhichEscape))
				{
					if (RegExMatch(TextInsert, "[^{]\" . WhichEscape . "|\" . WhichEscape . "[^}]|[^}]\" . WhichEscape . "$"))
						return F_MessageAboutEscapedCharacter(WhichEscape)
				}
		}
	return false
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

F_MessageAboutEscapedCharacter(WhichEscape)
{
	global	;assume-global mode of operation
	V1_MsgBox(4 + 32 + 256, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["question"], TransA["If you apply `"SI`" or `"MSI`" or `"SE`" output function then some characters like"] . A_Space . WhichEscape . A_Space . TransA["have to be escaped in the following form:"] . A_Space . "{" . WhichEscape . "}" . "." . "`n`n" . TransA["Do you want to proceed?"] . "`n`n" . TransA["If you answer `"Yes`", then new definition will be created, but seleced special character will not be visible."] . "`n`n" . TransA["If you answer `"No`", then you will get a chance to fix your new created definition."])
		if (V1_MsgResult = "No")
			return 1
		if (V1_MsgResult = "Yes")
			return 0
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Clear()
{
	global	;assume-global mode of operation
	V1_Gui("HS3: Font", "c" . c_FontColor)
	V1_GuiControl("HS3:", IdEdit1, "")	;v_Triggerstring
	V1_GuiControl("HS3: Font", IdCheckBox1)
	V1_GuiControl("HS3:", IdCheckBox1, "0")
	V1_GuiControl("HS3: Font", IdRadioCaseCC)
	V1_GuiControl("HS3: Font", IdRadioCaseCS)
	V1_GuiControl("HS3: Font", IdRadioCaseC1)
	V1_GuiControl("HS3:", "v_RadioCaseGroup", "1")
	V1_GuiControl("HS3: Font", IdCheckBox3)
	V1_GuiControl("HS3:", IdCheckBox3, "0")
	V1_GuiControl("HS3: Font", IdCheckBox4)
	V1_GuiControl("HS3:", IdCheckBox4, "0")
	V1_GuiControl("HS3: Font", IdCheckBox5)
	V1_GuiControl("HS3:", IdCheckBox5, "0")
	; GuiControl, HS3: Font, % IdCheckBox6
	; GuiControl, HS3:, % IdCheckBox6, 0
	V1_GuiControl("HS3: Font", IdCheckBox8)
	V1_GuiControl("HS3:", IdCheckBox8, "0")
	V1_GuiControl("HS3: Choose", IdDDL1, "SendInput (SI)")	;v_SelectFunction
	V1_GuiControl("HS3:", IdEdit2, "")	;v_EnterHotstring
	V1_GuiControl("HS3:", IdEdit3, "")	;v_EnterHotstring1
	V1_GuiControl("HS3: Disable", IdEdit3)	;v_EnterHotstring1
	V1_GuiControl("HS3:", IdEdit4, "")	;v_EnterHotstring2
	V1_GuiControl("HS3: Disable", IdEdit4)	;v_EnterHotstring2
	V1_GuiControl("HS3:", IdEdit5, "")	;v_EnterHotstring3
	V1_GuiControl("HS3: Disable", IdEdit5)	;v_EnterHotstring3
	V1_GuiControl("HS3:", IdEdit6, "")	;v_EnterHotstring4
	V1_GuiControl("HS3: Disable", IdEdit6)	;v_EnterHotstring4
	V1_GuiControl("HS3:", IdEdit7, "")	;v_EnterHotstring5
	V1_GuiControl("HS3: Disable", IdEdit7)	;v_EnterHotstring5
	V1_GuiControl("HS3:", IdEdit8, "")	;v_EnterHotstring6
	V1_GuiControl("HS3: Disable", IdEdit8)	;v_EnterHotstring6
	V1_GuiControl("HS3:", IdEdit9, "")	;Comment
	V1_GuiControl("HS3:", IdEdit10, "")	;Sandbox
	V1_GuiControl("HS3: ChooseString", IdDDL2, TransA["↓ Click here to select hotstring library ↓"])
	V1_Gui("HS3: Default")	;no library is selected, so the table is empty and the first number of the counter is 0, also if the small window is displayed
	V1_LV_Delete()
	UpdateLibraryCounter(v_LibHotstringCnt := 0, v_TotalHotstringCnt)
	
	V1_Gui("HS4: Font", "c" . c_FontColor)
	V1_GuiControl("HS4:", IdEdit1b, "")	;v_Triggerstring
	V1_GuiControl("HS4: Font", IdCheckBox1b)
	V1_GuiControl("HS4: Font", IdRadioCaseCCb)
	V1_GuiControl("HS4: Font", IdRadioCaseCSb)
	V1_GuiControl("HS4:", "v_RadioCaseGroup", "1")
	V1_GuiControl("HS4: Font", IdRadioCaseC1b)
	V1_GuiControl("HS4:", IdRadioCaseC1b, "0")
	V1_GuiControl("HS4: Font", IdCheckBox3b)
	V1_GuiControl("HS4:", IdCheckBox3b, "0")
	V1_GuiControl("HS4: Font", IdCheckBox4b)
	V1_GuiControl("HS4:", IdCheckBox4b, "0")
	V1_GuiControl("HS4: Font", IdCheckBox5b)
	V1_GuiControl("HS4:", IdCheckBox5b, "0")
	; GuiControl, HS4: Font, % IdCheckBox6b
	; GuiControl, HS4:, % IdCheckBox6b, 0
	V1_GuiControl("HS4: Font", IdCheckBox8b)
	V1_GuiControl("HS4:", IdCheckBox8b, "0")
	V1_GuiControl("HS4: Choose", IdDDL1b, "SendInput (SI)")	;v_SelectFunction
	V1_GuiControl("HS4:", IdEdit2b, "")	;v_EnterHotstring
	V1_GuiControl("HS4:", IdEdit3b, "")	;v_EnterHotstring1
	V1_GuiControl("HS4: Disable", IdEdit3b)	;v_EnterHotstring1
	V1_GuiControl("HS4:", IdEdit4b, "")	;v_EnterHotstring2
	V1_GuiControl("HS4: Disable", IdEdit4b)	;v_EnterHotstring2
	V1_GuiControl("HS4:", IdEdit5b, "")	;v_EnterHotstring3
	V1_GuiControl("HS4: Disable", IdEdit5b)	;v_EnterHotstring3
	V1_GuiControl("HS4:", IdEdit6b, "")	;v_EnterHotstring4
	V1_GuiControl("HS4: Disable", IdEdit6b)	;v_EnterHotstring4
	V1_GuiControl("HS4:", IdEdit7b, "")	;v_EnterHotstring5
	V1_GuiControl("HS4: Disable", IdEdit7b)	;v_EnterHotstring5
	V1_GuiControl("HS4:", IdEdit8b, "")	;v_EnterHotstring6
	V1_GuiControl("HS4: Disable", IdEdit8b)	;v_EnterHotstring6
	V1_GuiControl("HS4:", IdEdit9b, "")	;Comment
	V1_GuiControl("HS4:", IdEdit10b, "")	;Sandbox
	V1_GuiControl("HS4: ChooseString", IdDDL2b, TransA["↓ Click here to select hotstring library ↓"])
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiMoveLibs_CreateDetermine()
{
	global	;assume-global mode
	local v_OutVarTemp1 := 0, 	v_OutVarTemp1X := 0, 	v_OutVarTemp1Y := 0, 	v_OutVarTemp1W := 0, 	v_OutVarTemp1H := 0
		,v_OutVarTemp2 := 0, 	v_OutVarTemp2X := 0, 	v_OutVarTemp2Y := 0, 	v_OutVarTemp2W := 0, 	v_OutVarTemp2H := 0
		,v_OutVarTemp3 := 0, 	v_OutVarTemp3X := 0, 	v_OutVarTemp3Y := 0, 	v_OutVarTemp3W := 0, 	v_OutVarTemp3H := 0
							,v_xNext := 0, 		v_yNext := 0, 			v_wNext := 0, 			v_hNext := 0
		,v_WB1 := 0,			v_WB2 := 0,			v_DB := 0
		,key := "",			value := 0,			v_SelectedRow := 0
	,	SourceLibrary := ""	
	
	V1_Gui("MoveLibs: New", "-Caption +Border -Resize +HwndMoveLibsHwnd +Owner")
	V1_Gui("MoveLibs: Margin", c_xmarg, c_ymarg)
	V1_Gui("MoveLibs: Color", c_WindowColor, c_ControlColor)
	V1_Gui("MoveLibs: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("MoveLibs: Default")
	
	V1_Gui("MoveLibs: Add", "Text", "x0 y0 HwndIdMoveLibs_T1", TransA["Select the target library:"])
	V1_Gui("MoveLibs: Add", "ListView", "x0 y0 HwndIdMoveLibs_LV LV0x1 +AltSubmit -Hdr -Multi", TransA["Library"])	;-Hdr (minus Hdr) to omit the header (the special top row that contains column titles). One column only. ;LV0x1 +/-Grid. Displays gridlines around rows and columns.
	V1_Gui("MoveLibs: Add", "Button", "x0 y0 HwndIdMoveLibs_B1 Default gF_Move", TransA["Move (F8)"])
	V1_Gui("MoveLibs: Add", "Button", "x0 y0 HwndIdMoveLibs_B2 gMoveLibsGuiCancel", TransA["Cancel"])
	
	v_xNext := c_xmarg
,	v_yNext := c_ymarg
	V1_GuiControl("Move", IdMoveLibs_T1, "x" v_xNext "y" v_yNext)

	; Fill in IdMoveLibs_LV with values
	SourceLibrary := V1_GuiControlGet("", IdDDL2)
	for key, value in ini_LoadLib
		if (value) and (key != SourceLibrary)
			V1_LV_Add("", key)
	if (V1_LV_GetCount())		;By default select the first position in list-view.
		V1_LV_Modify(1, "Select")
	V1_LV_ModifyCol(1, "Auto")	;as wide as the longest name
	V1_SendMessage(0x101D, 0, 0, "", "ahk_id " . IdMoveLibs_LV)	;LVM_GETCOLUMNWIDTH
	v_wNext := Ceil((V1_ErrorLevel + SysGet(2) + 2 * SysGet(45)) * 96 / A_ScreenDPI)	;2 = SM_CXVSCROLL, 45 = SM_CXEDGE; from pixels to units of controls

	V1_P := V1_ControlPos("Pos", IdMoveLibs_LV), v_OutVarTemp2X := V1_P.X, v_OutVarTemp2Y := V1_P.Y, v_OutVarTemp2W := V1_P.W, v_OutVarTemp2H := V1_P.H
	v_yNext := c_HofText + c_ymarg
,	v_hNext := v_OutVarTemp2H * 4
,	v_wNext := Max(v_wNext, v_OutVarTemp2W)
	V1_GuiControl("Move", IdMoveLibs_LV, "x" v_xNext "y" v_yNext "w" v_wNext "h" v_hNext)	; by default ListView shows just 5 rows
	V1_LV_ModifyCol(1, "AutoHdr")	;the only column takes the whole width of the list

	V1_P := V1_ControlPos("Pos", IdMoveLibs_LV), v_OutVarTemp1X := V1_P.X, v_OutVarTemp1Y := V1_P.Y, v_OutVarTemp1W := V1_P.W, v_OutVarTemp1H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdMoveLibs_B1), v_OutVarTemp2X := V1_P.X, v_OutVarTemp2Y := V1_P.Y, v_OutVarTemp2W := V1_P.W, v_OutVarTemp2H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdMoveLibs_B2), v_OutVarTemp3X := V1_P.X, v_OutVarTemp3Y := V1_P.Y, v_OutVarTemp3W := V1_P.W, v_OutVarTemp3H := V1_P.H
	
	v_WB1 := v_OutVarTemp2W + 2 * c_xmarg
,	v_WB2 := v_OutVarTemp3W + 2 * c_xmarg
,	v_DB  := v_OutVarTemp1W - (v_WB1 + v_WB2)
	
,	v_xNext := c_xmarg
,	v_yNext := v_OutVarTemp1Y + v_OutVarTemp1H + c_ymarg
,	v_wNext := v_WB1
	V1_GuiControl("Move", IdMoveLibs_B1, "x" v_xNext "y" v_yNext "w" v_wNext)
	
	v_xNext := c_xmarg + v_WB1 + v_DB
,	v_wNext := v_WB2
	V1_GuiControl("Move", IdMoveLibs_B2, "x" v_xNext "y" v_yNext "w" v_wNext)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_MoveList()
{
	global	;assume-global mode
	local 	v_SelectedRow := 0
		,	Window1X := 0, Window1Y := 0, Window1W := 0, Window1H := 0
		,	Window2X := 0, Window2Y := 0, Window2W := 0, Window2H := 0
		,	NewWinPosX := 0, NewWinPosY := 0
	
	V1_P := V1_WinGetPos("A"), Window1X := V1_P.X, Window1Y := V1_P.Y, Window1W := V1_P.W, Window1H := V1_P.H
	F_GuiMoveLibs_CreateDetermine()
	V1_Gui("MoveLibs: Show", "Hide")
	
	DetectHiddenWindows(true)
	V1_P := V1_WinGetPos("ahk_id" . MoveLibsHwnd), Window2X := V1_P.X, Window2Y := V1_P.Y, Window2W := V1_P.W, Window2H := V1_P.H
	DetectHiddenWindows(false)
	NewWinPosX := Round(Window1X + (Window1W / 2) - (Window2W / 2))
	NewWinPosY := Round(Window1Y + (Window1H / 2) - (Window2H / 2))
	
	V1_Gui("MoveLibs: Show", "AutoSize" . A_Space . "X" . NewWinPosX . A_Space . "Y" . NewWinPosY . A_Space)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_HSLV2() ; copy content of List View 1 to editable fields of HS3 Gui
{
	global	;assume-global mode
	; OutputDebug, % "A_ThisFunc:" . A_Space . A_ThisFunc . A_Tab . "V1_A_GuiEvent:" . A_Space . V1_A_GuiEvent . A_Tab . "V1_A_GuiControl:" . A_Space . V1_A_GuiControl . A_Tab . "A_EventInfo:" . A_Space . A_EventInfo . A_Tab . "V1_ErrorLevel:" . A_Space . V1_ErrorLevel . "`n"
	Switch V1_A_GuiEvent, false
	{
		Default:
			return
		Case "Normal":
			if (V1_LV_GetNext())
				LV2_CopyContentToHS3LV()
			else	;if just Enter is pressed, without selecting any row
			{
				V1_LV_Modify(1, "Vis +Select +Focus")
				V1_GuiControl("Focus", IdSearchLV1)
				return
			}
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
LV2_CopyContentToHS3LV() ;load content of chosen row from Search Gui into HS3 Gui
{
	global	;assume-global mode
	local SelectedRow := 0, Library := "", Triggerstring := "", SearchedTriggerString := "", SelectHotstringLibrary := ""
	
	SelectedRow 		:= V1_LV_GetNext()
	Switch v_RadioGroup, false
	{
		Case 1:	;search by Triggerstring
			Library := V1_LV_GetText(SelectedRow, 3)
			Triggerstring := V1_LV_GetText(SelectedRow, 1)
		Case 2:	;search by Hotstring
			Library := V1_LV_GetText(SelectedRow, 3)
			Triggerstring := V1_LV_GetText(SelectedRow, 4)
		Case 3:	;search by Library
			Library := V1_LV_GetText(SelectedRow, 1)
			Triggerstring := V1_LV_GetText(SelectedRow, 3)
	}
	SelectHotstringLibrary := Library . ".csv"
	V1_GuiControl("Choose", IdDDL2, SelectHotstringLibrary)
	V1_Gui("HS3: 		Submit", "NoHide")	;this line is necessary to v_SelectHotstringLibrary <- SelectHotstringLibrary
	F_SelectLibrary()
	V1_Gui("HS3: 		-Disabled")
	V1_Gui("HS3Search:	Hide")
	V1_GuiControl("Focus", IdListView1)
	
	SearchedTriggerString := Triggerstring
	Loop
	{
		Triggerstring := V1_LV_GetText(A_Index, 2)
		if (Triggerstring == SearchedTriggerString)
		{
			V1_LV_Modify(A_Index, "Vis +Select +Focus")
			break
		}
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_HS3Search_PlotWindow()
{
	global	;assume-global mode
	local	PreviousGui := ""

	PreviousGui := F_WhichGui()
	V1_P := V1_WinGetPos("A"), Window1X := V1_P.X, Window1Y := V1_P.Y, Window1W := V1_P.W, Window1H := V1_P.H	;Retrieves the position of the active window.
	V1_Gui(PreviousGui . ": +Disabled")	;thanks to this line user won't be able to interact with main hotstring window if TTStyling window is available
	V1_Gui("HS3Search: -Disabled")
	V1_Gui("HS3Search: Default")
	Switch PreviousGui, false
	{
		Case "HS3": V1_Gui("HS3Search: Show", "x" . Window1X + 2 * c_xmarg . "y" . Window1Y + 2 * c_ymarg . "w" . HS3_GuiWidth . "h" . HS3_GuiHeight)
		Case "HS4": V1_Gui("HS3Search: Show", "x" . Window1X + 2 * c_xmarg . "y" . Window1Y + 2 * c_ymarg . "w" . HS4_GuiWidth * 2 . "h" . HS4_GuiHeight)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_HS3Search_LoadLV()
{	;code separation: here LV is loaded with data accordingly to user choice, with specific order of columns
	global	;assume-global mode
	local	index := 0, value := ""

	Switch v_RadioGroup, false
	{
		Case 1:	;search by Triggerstring which is default
			for index, value in a_Triggerstring
			{
				if (v_SearchTerm)
				{
					if (InStr(value, v_SearchTerm) = 1) ; for matching at the start ;for overall matching without = 1
						V1_LV_Add("", value, a_EnableDisable[index], a_Library[index], a_Options[index], a_OutputFunction[index], a_Hotstring[index], a_Comment[index])
				}
				else
					V1_LV_Add("", value, a_EnableDisable[index], a_Library[index], a_Options[index], a_OutputFunction[index], a_Hotstring[index], a_Comment[index])
			}
		Case 2:	;search by Hotstring
			for index, value in a_Hotstring
			{
				if (v_SearchTerm)
				{
					if (InStr(value, v_SearchTerm)) ; for overall matching
						V1_LV_Add("", value, a_EnableDisable[index], a_Library[index], a_Triggerstring[index], a_Options[index], a_OutputFunction[index], a_Comment[index])
				}
				else
					V1_LV_Add("", value, a_EnableDisable[index], a_Library[index], a_Triggerstring[index], a_Options[index], a_OutputFunction[index], a_Comment[index])
			}
		Case 3:	;search by Library
			for index, value in a_Library
			{
				if (v_SearchTerm)
				{
					if (InStr(value, v_SearchTerm)) ; for overall matching
						V1_LV_Add("", value, a_EnableDisable[index], a_Triggerstring[index], a_Options[index], a_OutputFunction[index], a_Hotstring[index], a_Comment[index])
				}
				else
					V1_LV_Add("", value, a_EnableDisable[index], a_Triggerstring[index], a_Options[index], a_OutputFunction[index], a_Hotstring[index], a_Comment[index])
			}
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiHS3Search_LVcolumnScale()
{	;changes width and order of columns depending on user decision (choice of radio button)
	global	;assume-global mode
	local	ListViewWidth := 0, OutVarTemp := 0, OutVarTempX := 0, OutVarTempY := 0, OutVarTempW := 0, OutVarTempH := 0 ;Within a function, to create a set of variables that is local instead of global, declare OutputVar as a local variable prior to using command GuiControlGet, Pos. However, it is often also necessary to declare each variable in the set, due to a common source of confusion.		
,			c1 := 0, c2 := 0, c3 := 0, c4 := 0, c5 := 0, c6 := 0, c7 := 0, LVM_GETCOLUMNWIDTH := 0x1000 + 29,			SM_CXVSCROLL := 2, WidthVerScrollBar := 0 ;https://www.autohotkey.com/boards/viewtopic.php?p=25857#p25857
,			ListViewWidth := 0, TheRest := 0 ;Width of a vertical scroll bar, in pixels

	WidthVerScrollBar := V1_SysGet(SM_CXVSCROLL)	;returns value 26
	V1_Gui("HS3Search: -DPIScale")	;switch off dpiscale temporarily to get the same values from SendMessage command
	V1_P := V1_ControlPos("Pos", IdSearchLV1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H	;This line will be used for "if" and "else" statement.
	ListViewWidth := OutVarTempW
	
	Switch v_RadioGroup, false
	{
		Case 1:	;search by Triggerstring which is default
			V1_LV_ModifyCol(2, "AutoHdr" . A_Space . "Center", TransA["En. / Dis."])	;Adjusts the column's width to fit its contents and the column's header text, whichever is wider.
			V1_SendMessage(LVM_GETCOLUMNWIDTH, 1, 0, "", "ahk_id " . IdSearchLV1)
			c2 := V1_ErrorLevel
			V1_LV_ModifyCol(4, "AutoHdr" . A_Space . "Center", TransA["Trigger Opt."])
			V1_SendMessage(LVM_GETCOLUMNWIDTH, 3, 0, "", "ahk_id " . IdSearchLV1)
			c4 := V1_ErrorLevel
			V1_LV_ModifyCol(5, "AutoHdr" . A_Space . "Center", TransA["Out. Fun."])
			V1_SendMessage(LVM_GETCOLUMNWIDTH, 4, 0, "", "ahk_id " . IdSearchLV1)
			c5 := V1_ErrorLevel

			TheRest := ListViewWidth - (c2 + c4 + c5 + WidthVerScrollBar + 4)
			V1_LV_ModifyCol(1, TheRest / 4 . A_Space . "Left", TransA["Triggerstring"])
			V1_LV_ModifyCol(3, TheRest / 4 . A_Space . "Left", TransA["Library"])
			V1_LV_ModifyCol(6, TheRest / 4 . A_Space . "Left", TransA["Hotstring"])
			V1_LV_ModifyCol(7, TheRest / 4 . A_Space . "Left", TransA["Comment"])

		Case 2:	;search by Hotstring
			V1_LV_ModifyCol(2, "AutoHdr" . A_Space . "Center", TransA["En. / Dis."])
			V1_SendMessage(LVM_GETCOLUMNWIDTH, 1, 0, "", "ahk_id " . IdSearchLV1)
			c2 := V1_ErrorLevel
			V1_LV_ModifyCol(5, "AutoHdr" . A_Space . "Center", TransA["Trigger Opt."])
			V1_SendMessage(LVM_GETCOLUMNWIDTH, 4, 0, "", "ahk_id " . IdSearchLV1)
			c5 := V1_ErrorLevel
			V1_LV_ModifyCol(6, "AutoHdr" . A_Space . "Center", TransA["Out. Fun."])
			V1_SendMessage(LVM_GETCOLUMNWIDTH, 5, 0, "", "ahk_id " . IdSearchLV1)
			c6 := V1_ErrorLevel

			TheRest := ListViewWidth - (c2 + c5 + c6 + WidthVerScrollBar + 4)
			V1_LV_ModifyCol(1, TheRest / 4 . A_Space . "Left", TransA["Hotstring"])
			V1_LV_ModifyCol(3, TheRest / 4 . A_Space . "Left", TransA["Library"])
			V1_LV_ModifyCol(4, TheRest / 4 . A_Space . "Left", TransA["Triggerstring"])
			V1_LV_ModifyCol(7, TheRest / 4 . A_Space . "Left", TransA["Comment"])

		Case 3:	;search by Library
			V1_LV_ModifyCol(2, "AutoHdr" . A_Space . "Center", TransA["En. / Dis."])
			V1_SendMessage(LVM_GETCOLUMNWIDTH, 1, 0, "", "ahk_id " . IdSearchLV1)
			c2 := V1_ErrorLevel
			V1_LV_ModifyCol(4, "AutoHdr" . A_Space . "Center", TransA["Trigger Opt."])
			V1_SendMessage(LVM_GETCOLUMNWIDTH, 3, 0, "", "ahk_id " . IdSearchLV1)
			c4 := V1_ErrorLevel
			V1_LV_ModifyCol(5, "AutoHdr" . A_Space . "Center", TransA["Out. Fun."])
			V1_SendMessage(LVM_GETCOLUMNWIDTH, 4, 0, "", "ahk_id " . IdSearchLV1)
			c5 := V1_ErrorLevel

			TheRest := ListViewWidth - (c2 + c4 + c5 + WidthVerScrollBar + 4)
			V1_LV_ModifyCol(1, TheRest / 4 . A_Space . "Left", TransA["Library"])
			V1_LV_ModifyCol(3, TheRest / 4 . A_Space . "Left", TransA["Triggerstring"])
			V1_LV_ModifyCol(6, TheRest / 4 . A_Space . "Left", TransA["Hotstring"])
			V1_LV_ModifyCol(7, TheRest / 4 . A_Space . "Left", TransA["Comment"])
	}
	V1_Gui("HS3Search: +DPIScale")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SearchPhrase()	;handles 2x GUI events: HS3Search: Edit and Radio.
{
	global	;assume-global mode

	; OutputDebug, % A_ThisFunc . "`n"
	V1_Gui("HS3Search: Submit", "NoHide")
	V1_LV_Delete()
	V1_GuiControl("-Redraw", IdSearchLV1)
	F_HS3Search_LoadLV()
	F_GuiHS3Search_LVcolumnScale()
	V1_LV_ModifyCol(1, "Sort")
	V1_GuiControl("+Redraw", IdSearchLV1)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Searching()	;after pressing F3
{
	DetectHiddenWindows(true)
	Suspend(true)			;To disable all hotstrings definitions within search window.
	if (A_IsCompiled)
		V1_Menu("Tray", "Icon", A_ScriptFullPath, "", "1")	;When a script's hotkeys are suspended, its tray icon changes to the letter S. This can be avoided by freezing the icon, which is done by specifying 1 for the last parameter of the Menu command.
	else 
		V1_Menu("Tray", "Icon", AppIcon, "", "1")	;When a script's hotkeys are suspended, its tray icon changes to the letter S. This can be avoided by freezing the icon, which is done by specifying 1 for the last parameter of the Menu command.
	if (WinExist("ahk_id" HS3SearchHwnd))
		{
			V1_Gui("HS3: 		+Disabled")
			V1_Gui("HS3Search:	-Disabled")
			V1_Gui("HS3Search: 	Show")
		}
	else	;if not exists, create it
	{
		F_Gui_HS3Search_Create()
		F_HS3Search_DetermineConstraints()
		F_HS3Search_PlotWindow()
		F_SearchPhrase()
	}
	DetectHiddenWindows(false)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Gui_HS3Search_Create()
{
	global	;assume-global mode
	
	;1. Prepare Gui general parameters
	V1_Gui("HS3Search: New", "+Resize +HwndHS3SearchHwnd +OwnerHS3", TransA["Search Hotstrings"])
	V1_Gui("HS3Search: Margin", c_xmarg, c_ymarg)
	V1_Gui("HS3Search: Color", c_WindowColor, c_ControlColor)
	
	;2. Prepare alll Gui objects
	V1_Gui("HS3Search: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("HS3Search: Add", "Text", "x0 y0 HwndIdSearchT1", TransA["Phrase to search for:"])
	V1_Gui("HS3Search: Add", "Text", "x0 y0 HwndIdSearchT2", TransA["Search by:"])
	V1_Gui("HS3Search: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("HS3Search: Add", "Edit", "x0 y0 HwndIdSearchE1 vv_SearchTerm gF_SearchPhrase Limit")	;Restricts the user's input to the visible width of the edit field.
	V1_Gui("HS3Search: Add", "Radio", "x0 y0 HwndIdSearchR1 vv_RadioGroup gF_SearchPhrase Checked", TransA["Triggerstring"])
	V1_Gui("HS3Search: Add", "Radio", "x0 y0 HwndIdSearchR2 gF_SearchPhrase", TransA["Hotstring"])
	V1_Gui("HS3Search: Add", "Radio", "x0 y0 HwndIdSearchR3 gF_SearchPhrase", TransA["Library"])
	V1_Gui("HS3Search: Add", "ListView", "x0 y0 HwndIdSearchLV1 gF_HSLV2 +AltSubmit Grid BackgroundE1E1E1 -Multi", TransA["En. / Dis."] . "|" . TransA["Library"] . "|" . TransA["Triggerstring"] . "|" . TransA["Trigger Opt."] . "|" . TransA["Out. Fun."] . "|" . TransA["Hotstring"] . "|" . TransA["Comment"])	;Trick with "BackgroundE1E1E1": There is no simple way to distinguish ListView header from the rest of table, but to change background color.
	V1_Gui("HS3Search: Add", "Text", "x0 y0 HwndIdSearchT4", TransA["F3 or Esc: Close Search hotstrings | ↓ ↑ → ←: to change position | Enter: Select definition and close"])
	V1_Gui("HS3Search: Add", "Button", "Hidden Default gF_HSLV2")	;trick to catch if user presses Enter on ListView
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_HS3Search_DetermineConstraints()
{
	global	;assume-global mode
	local 	OutVarTemp := 0, 	OutVarTempX := 0, 	OutVarTempY := 0, 	OutVarTempW := 0, 	OutVarTempH := 0
,			xNext := 0, 		yNext := 0, 			wNext := 0, 			hNext := 0
	
	xNext := c_xmarg
,	yNext := c_ymarg
	V1_GuiControl("Move", IdSearchT1, "x" . xNext . "y" . yNext)	;Phrase to search
	V1_P := V1_ControlPos("Pos", IdSearchT1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	yNext += c_HofText
	wNext := OutVarTempW * 2
	V1_GuiControl("Move", IdSearchE1, "x" xNext "y" yNext "w" wNext)

	V1_P := V1_ControlPos("Pos", IdSearchE1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	xNext := c_xmarg + OutVarTempW + 2 * c_xmarg
,	yNext := c_ymarg
	V1_GuiControl("Move", IdSearchT2, "x" xNext "y" yNext)	;Search by
	yNext += c_HofText
	V1_GuiControl("Move", IdSearchR1, "x" xNext "y" yNext)
	
	V1_P := V1_ControlPos("Pos", IdSearchR1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	xNext += OutVarTempW + c_xmarg
	V1_GuiControl("Move", IdSearchR2, "x" xNext "y" yNext)
	V1_P := V1_ControlPos("Pos", IdSearchR2), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	xNext += OutVarTempW + c_xmarg
	V1_GuiControl("Move", IdSearchR3, "x" xNext "y" yNext)
	
	HofRadio 		:= OutVarTempH
,	OutVarTemp 	:= Max(HofRadio, c_HofEdit)
,	xNext 		:= c_xmarg
,	yNext 		+= OutVarTemp + c_ymarg
	Switch F_WhichGui(), false
	{
		Case "HS3": 
			wNext := HS3_GuiWidth - 2 * c_ymarg
			hNext := HS3_GuiHeight - (c_ymarg + c_HofText + OutVarTemp + c_ymarg + c_HofText * 2)
		Case "HS4": 
			wNext := HS4_GuiWidth * 2 - 2 * c_ymarg
			hNext := HS4_GuiHeight - (c_ymarg + c_HofText + OutVarTemp + c_ymarg + c_HofText * 2)
	}
	; OutputDebug, % "wNext:" . A_Space . wNext . A_Space . "hNext:" . A_Space . wNext . "`n"
	V1_GuiControl("MoveDraw", IdSearchLV1, "x" xNext "y" yNext "w" wNext "h" hNext)
	
	V1_Gui("HS3Search: Default")	;in order to enable LV_ModifyCol
	V1_P := V1_ControlPos("Pos", IdSearchLV1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	xNext 	:= c_xmarg
,	yNext 	:= OutVarTempY + OutVarTempH + c_ymarg
	V1_GuiControl("Move", IdSearchT4, "x" xNext "y" yNext)	;information about shortcuts
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
HS3SearchGuiSize(GuiHwnd, EventInfo, Width, Height)	;Gui event (automatically generated)
{
	global	;assume-global mode
	local 	OutVarTemp1 := 0, OutVarTemp1X := 0, OutVarTemp1Y := 0, OutVarTemp1W := 0, OutVarTemp1H := 0
,			OutVarTemp2 := 0, OutVarTemp2X := 0, OutVarTemp2Y := 0, OutVarTemp2W := 0, OutVarTemp2H := 0
,			xNext := 0, 		yNext := 0, 			wNext := 0, 			hNext := 0

	; OutputDebug, % A_ThisFunc . A_Space . " EventInfo:" . A_Space .  EventInfo . "`n" 
	Switch EventInfo, false
	{
		Case 1: 		;The window has been minimized.
		Case 2: 		;The window has been maximized.
			F_AutoXYWH("*wh", 	IdSearchLV1)
			F_AutoXYWH("*y", 	IdSearchT4)
		Default:		;Any other case, e.g. manual window size manipulation or window is restored
			F_AutoXYWH("*wh", 	IdSearchLV1)
			F_AutoXYWH("*y", 	IdSearchT4)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Checkbox()	
{
	global	;assume-global
	local v_OutputVar := 0
	v_OutputVar := V1_GuiControlGet(V1_A_Gui . ":", V1_A_GuiControl)
	
	if (v_OutputVar)
	{
		if (V1_A_GuiControl = "v_EnDis")
		{
			V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "cRed Norm", c_FontType)
			V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "cRed Norm", c_FontType)
		}
		else
		{
			V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
			V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
		}
	}
	else 
	{
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
	}
	V1_GuiControl("HS3: Font", V1_A_GuiControl)
	V1_GuiControl("HS3:", V1_A_GuiControl, v_OutputVar)
	V1_GuiControl("HS4: Font", V1_A_GuiControl)
	V1_GuiControl("HS4:", V1_A_GuiControl, v_OutputVar)
	;OutputDebug, F_Checkbox()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiHSdelay()
{
	global	;assume-global mode
	local Window1X := 0, Window1Y := 0, Window1W := 0, Window1H := 0
		,Window2X := 0, Window2Y := 0, Window2W := 0, Window2H := 0
		,NewWinPosX := 0, NewWinPosY := 0
		,v_OutVarTemp := 0, 	v_OutVarTempX := 0, 	v_OutVarTempY := 0, 	v_OutVarTempW := 0, 	v_OutVarTempH := 0
		,v_xNext := 0, 		v_yNext := 0, 			v_wNext := 0, 			v_hNext := 0
	;+Owner to prevent display of a taskbar button
	V1_Gui("HSDel: New", "-MinimizeBox -MaximizeBox +Owner +HwndHotstringDelay", TransA["Set Clipboard Delay"])
	V1_Gui("HSDel: Margin", c_xmarg, c_ymarg)
	V1_Gui("HSDel: Color", c_WindowColor, c_ControlColor)
	V1_Gui("HSDel: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	
	V1_Gui("HSDel: Add", "Slider", "x0 y0 HwndIdHD_S1 vini_CPDelay gF_HSdelay Range100-1000 ToolTipBottom Buddy1999", ini_CPDelay)
	TransA["This option is valid"] := StrReplace(TransA["This option is valid"], "``n", "`n")
	V1_Gui("HSDel: Add", "Text", "HwndIdHD_T1", TransA["Clipboard paste delay in [ms]:"] . A_Space . ini_CPDelay . "`n`n" . TransA["This option is valid"])
	V1_P := V1_ControlPos("Pos", IdHD_T1), v_OutVarTempX := V1_P.X, v_OutVarTempY := V1_P.Y, v_OutVarTempW := V1_P.W, v_OutVarTempH := V1_P.H
	v_xNext := c_xmarg
,	v_yNext := c_ymarg
,	v_wNext := v_OutVarTempW
	V1_GuiControl("Move", IdHD_S1, "x" v_xNext . A_Space . "y" v_yNext . A_Space "w" v_wNext)
	V1_GuiControl("Move", IdHD_T1, "x" v_xNext)
	
	V1_P := V1_WinGetPos("A"), Window1X := V1_P.X, Window1Y := V1_P.Y, Window1W := V1_P.W, Window1H := V1_P.H
	V1_Gui("HSDel: Show", "Hide")
	DetectHiddenWindows(true)
	V1_P := V1_WinGetPos("ahk_id" . HotstringDelay), Window2X := V1_P.X, Window2Y := V1_P.Y, Window2W := V1_P.W, Window2H := V1_P.H
	DetectHiddenWindows(false)
	
	NewWinPosX := Round(Window1X + (Window1W / 2) - (Window2W / 2))
,	NewWinPosY := Round(Window1Y + (Window1H / 2) - (Window2H / 2))
	
	V1_Gui("HSDel: Show", "x" . NewWinPosX . A_Space . "y" . NewWinPosY . A_Space . "AutoSize")
	OnMessage(0x200, F_SliderTip)	;WM_MOUSEMOVE
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_HSdelay()
{
	global	;assume-global mode
	ini_CPDelay := V1_GuiControlGet("", IdHD_S1)	;in AutoHotkey 1.1 variable of a slider was changed together with the slider
	V1_GuiControl("", IdHD_T1, TransA["Clipboard paste delay in [ms]:"] . A_Space . ini_CPDelay . "`n`n" . TransA["This option is valid"])
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_WhichGui()
{	;This version is more robust: it doesn't take into account just "last active window" (A parameter), but just checks if there are active windows.
	global	;assume-global mode
	local	WinHWND := 0
	
	WinHWND := V1_WinGet("ID", "ahk_id" HS3GuiHwnd)
	if (WinHWND)
	{
		V1_Gui("HS3: Default")
		return "HS3"
	}
	WinHWND := V1_WinGet("ID", "ahk_id" HS4GuiHwnd)
	if (WinHWND)
	{
		V1_Gui("HS4: Default")
		return "HS4"
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiAddLibrary(TextString*)
{
	global	;assume-global mode
	local OutVarTemp := 0, OutVarTempX := 0, OutVarTempY := 0, OutVarTempW := 0, OutVarTempH := 0
		,OutVarTemp2 := 0, OutVarTemp2X := 0, OutVarTemp2Y := 0, OutVarTemp2W := 0, OutVarTemp2H := 0
		,TempWidth := 2 * c_xmarg, WidthButt1 := 0, WidthButt2 := 0, xButt2 := 0
		,Window1X := 0, Window1Y := 0, Window1W := 0, Window1H := 0
		,Window2X := 0, Window2Y := 0, Window2W := 0, Window2H := 0
		,NewWinPosX := 0, NewWinPosY := 0
	
	;+Owner to prevent display of a taskbar button
	V1_Gui("ALib: New", "-Caption +Border +Owner +HwndAddLibrary")
	V1_Gui("ALib: Margin", c_xmarg, c_ymarg)
	V1_Gui("ALib: Color", c_WindowColor, c_ControlColor)
	V1_Gui("ALib: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	
	Switch TextString[1], false
	{
		Case "": V1_Gui("ALib: Add", "Text", "HwndIdALibText1", TransA["Enter a name for the new library"])
		Default: V1_Gui("ALib: Add", "Text", "HwndIdALibText1", TextString[1])
	}
	V1_Gui("ALib: Add", "Edit", "HwndIdALibEdit1 vv_NewLib")
	
	V1_P := V1_ControlPos("ALib: Pos", IdALibText1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	V1_GuiControl("ALib: Move", IdALibEdit1, "w" c_xmarg + OutVarTempW)
	
	V1_Gui("ALib: Add", "Text", "HwndIdALibText2", ".csv")
	V1_P := V1_ControlPos("ALib: Pos", IdALibEdit1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	TempWidth += OutVarTempW
	V1_GuiControl("ALib: Move", IdALibText2, "x" OutVarTempX + OutVarTempW . A_Space . "y" OutVarTempY)
	V1_P := V1_ControlPos("ALib: Pos", IdALibText2), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	TempWidth += OutVarTempW
	
	Switch TextString[1], false
	{
		Case "Choose new library file name:": 	V1_Gui("ALib: Add", "Button", "HwndIdALibButt1 Default gF_ChangeLibNameOK", TransA["OK"])
		Default: 							V1_Gui("ALib: Add", "Button", "HwndIdALibButt1 Default gF_ALibOK", TransA["OK"])
	}
	V1_Gui("ALib: Add", "Button", "HwndIdALibButt2 gALibGuiClose", TransA["Cancel"])
	V1_P := V1_ControlPos("ALib: Pos", IdALibButt1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	V1_P := V1_ControlPos("ALib: Pos", IdALibButt2), OutVarTemp2X := V1_P.X, OutVarTemp2Y := V1_P.Y, OutVarTemp2W := V1_P.W, OutVarTemp2H := V1_P.H
	
	WidthButt1 := OutVarTempW + 2 * c_xmarg
,	WidthButt2 := OutVarTemp2W + 2 * c_xmarg
,	xButt2	   := c_xmarg + WidthButt1 + TempWidth - (2 * c_xmarg + WidthButt1 + WidthButt2)
	
	V1_GuiControl("ALib: Move", IdALibButt1, "x" c_xmarg . A_Space . "w" WidthButt1)
	V1_GuiControl("ALib: Move", IdALibButt2, "x" xButt2  . A_Space . "y" OutVarTempY . A_Space . "w" WidthButt2)
	
	V1_P := V1_WinGetPos("A"), Window1X := V1_P.X, Window1Y := V1_P.Y, Window1W := V1_P.W, Window1H := V1_P.H
	V1_Gui("ALib: Show", "Hide")
	DetectHiddenWindows(true)
	V1_P := V1_WinGetPos("ahk_id" . AddLibrary), Window2X := V1_P.X, Window2Y := V1_P.Y, Window2W := V1_P.W, Window2H := V1_P.H
	DetectHiddenWindows(false)
	
	NewWinPosX := Round(Window1X + (Window1W / 2) - (Window2W / 2))
,	NewWinPosY := Round(Window1Y + (Window1H / 2) - (Window2H / 2))
	V1_Gui(V1_A_Gui . ": +Disabled")	;thanks to this line user won't be able to interact with main hotstring window if TTStyling window is available
	V1_Gui("ALib: Show", "x" . NewWinPosX . A_Space . "y" . NewWinPosY . A_Space . "AutoSize")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

F_ToggleRightColumn() ;Label of Button IdButton5, to toggle left part of gui
{
	global 	;assume-global mode
	local 	WinX := 0, WinY := 0
	
	Switch F_WhichGui(), false
	{
		Case "HS3":
			V1_P := V1_WinGetPos("ahk_id" . HS3GuiHwnd), WinX := V1_P.X, WinY := V1_P.Y
			V1_Gui("HS3: Submit", "NoHide")
			V1_Gui("HS4: Default")
			F_UpdateSelHotLibDDL()
			V1_GuiControl("", IdEdit1b, v_Triggerstring)
			V1_GuiControl("", IdEdit2b, v_EnterHotstring)
			V1_GuiControl("ChooseString", IdDDL2b, v_SelectHotstringLibrary)
			V1_Gui("HS3: Show", "Hide")
			HS4GuiSize(GuiHwnd := HS4GuiHwnd, EventInfo := 0, Width := LeftColumnW + c_ymarg + c_WofMiddleButton, Height := ini_Sandbox ? LeftColumnH + 2 * c_ymarg + c_HofText + c_HofSandbox : LeftColumnH + 2 * c_ymarg + c_HofText)
			V1_Gui("HS4: Show", "X" . WinX . A_Space . "Y" . WinY . A_Space . "AutoSize")
			F_HS4RadioCaseGroup(v_RadioCaseGroup)
			ini_WhichGui := "HS4"
		Case "HS4":
			V1_P := V1_WinGetPos("ahk_id" . HS4GuiHwnd), WinX := V1_P.X, WinY := V1_P.Y
			V1_Gui("HS4: Submit", "NoHide")
			V1_Gui("HS3: Default")
			F_UpdateSelHotLibDDL()
			V1_GuiControl("", IdEdit1, v_Triggerstring)
			V1_GuiControl("", IdEdit2, v_EnterHotstring)
			V1_GuiControl("ChooseString", IdDDL2, v_SelectHotstringLibrary)
			V1_Gui("HS4: Show", "Hide")
			V1_Gui("HS3: Show", "X" WinX . A_Space . "Y" WinY . A_Space . "AutoSize")
			F_HS3RadioCaseGroup(v_RadioCaseGroup)
			ini_WhichGui := "HS3"
	}
	if (ini_WhichGui = "HS3")
		V1_Menu("ConfGUI", "Check", TransA["Toggle main GUI"] . "`tF4")
	else
		V1_Menu("ConfGUI", "UnCheck", TransA["Toggle main GUI"] . "`tF4")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
HS4GuiSize(GuiHwnd, EventInfo, Width, Height) ;Gui event (automatically generated)
{
	global 	;assume-global mode of operation
	local	xNext := 0, yNext := 0, hNext := 0

	; OutputDebug, 	% A_ThisFunc . A_Space . "EventInfo:" . A_Space . EventInfo . "`n"
	HS4_GuiWidth  	:= Width	;used by F_SaveGUIPos() Width 	is local variable, HS4_GuiWidth 	is global
,	HS4_GuiHeight 	:= Height	;used by F_SaveGUIPos() Height	is local variable, HS4_GuiHeight 	is global

	Switch EventInfo, false
	{
		Case 1: ini_WhichGui := "HS4"		;The window has been minimized.
		Default:
			xNext := LeftColumnW
,			yNext := c_ymarg
,			hNext := Height - 2 * c_ymarg 
			V1_GuiControl("MoveDraw", IdButton5b, "x" . xNext . "y" . yNext . "h" . hNext)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiHS3_LVcolumnScale()
{ ;future: https://www.autohotkey.com/board/topic/30486-listview-tooltip-on-mouse-hover/
	global ;assume-global mode
	local OutVarTemp := 0, OutVarTempX := 0, OutVarTempY := 0, OutVarTempW := 0, OutVarTempH := 0 ;Within a function, to create a set of variables that is local instead of global, declare OutputVar as a local variable prior to using command GuiControlGet, Pos. However, it is often also necessary to declare each variable in the set, due to a common source of confusion.		
		, c1 := 0, c2 := 0, c3 := 0, c4 := 0, c5 := 0, c6 := 0, LVM_GETCOLUMNWIDTH := 0x1000 + 29 ;https://www.autohotkey.com/boards/viewtopic.php?p=25857#p25857
		, SM_CXVSCROLL := 2, WidthVerScrollBar := 0 ;Width of a vertical scroll bar, in pixels
		, ListViewWidth := 0, TheRest := 0

	WidthVerScrollBar := V1_SysGet(SM_CXVSCROLL)	;returns value 26
	V1_Gui("HS3: -DPIScale")	;switch off dpiscale temporarily to get the same values from SendMessage command
	V1_P := V1_ControlPos("Pos", IdListView1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H	;This line will be used for "if" and "else" statement.
	ListViewWidth := OutVarTempW

	V1_LV_ModifyCol(1, "AutoHdr" . A_Space . "Center", TransA["En/Dis"])	;EnDis
	V1_SendMessage(LVM_GETCOLUMNWIDTH, 0, 0, "", "ahk_id " . IdListView1)	;columns are counted from 0 (not from 1); result (column width) is returned within V1_ErrorLevel system variable
	c1 := V1_ErrorLevel
	V1_LV_ModifyCol(3, "AutoHdr" . A_Space . "Center", TransA["Trigger Opt."])	;Trigg Opt
	V1_SendMessage(LVM_GETCOLUMNWIDTH, 2, 0, "", "ahk_id " . IdListView1)
	c3 := V1_ErrorLevel
	V1_LV_ModifyCol(4, "AutoHdr" . A_Space . "Center", TransA["Out. Fun."])	;Out Fun
	V1_SendMessage(LVM_GETCOLUMNWIDTH, 3, 0, "", "ahk_id " . IdListView1)
	c4 := V1_ErrorLevel

	TheRest := ListViewWidth - (c1 + c3 + c4 + WidthVerScrollBar + 4)
	V1_LV_ModifyCol(2, TheRest / 3 . A_Space . "Left", TransA["Triggerstring"])
	V1_LV_ModifyCol(5, TheRest / 3 . A_Space . "Left", TransA["Hotstring"])
	V1_LV_ModifyCol(6, TheRest / 3 . A_Space . "Left", TransA["Comment"])
	V1_LV_ModifyCol(7, 0)	;number of definition in the database, not displayed
	V1_Gui("HS3: +DPIScale")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiHS3_Resize2(Width, Height)	;if (ini_Sandbox) and (!SbAtLeft)
{
	global ;assume-global mode
	local OutVarTemp := 0, OutVarTempX := 0, OutVarTempY := 0, OutVarTempW := 0, OutVarTempH := 0 ;Within a function, to create a set of variables that is local instead of global, declare OutputVar as a local variable prior to using command GuiControlGet, Pos. However, it is often also necessary to declare each variable in the set, due to a common source of confusion.	
		,xNext := 0, yNext := 0, wNext := 0, hNext := 0

	; OutputDebug, % A_ThisFunc . "`n"
	;Place TABLE (ListView)
	xNext := LeftColumnW + c_WofMiddleButton + c_xmarg
,	yNext := c_ymarg + c_HofText
,	wNext := Width - (2 * c_xmarg + LeftColumnW + c_WofMiddleButton)
,	hNext := Height - (c_ymarg + c_HofText + c_ymarg + c_HofText + c_HofSandbox + c_ymarg)
	V1_GuiControl("MoveDraw", IdListView1, "x" . xNext . "y" . yNext . "w" . wNext . "h" . hNext)

	;Place SANDBOX LABEL + info
	xNext := LeftColumnW + c_xmarg + c_WofMiddleButton
,	yNext := Height - (c_ymarg + c_HofText + c_HofSandbox)
	V1_GuiControl("MoveDraw", IdText10, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdText10), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	xNext := OutVarTempX + OutVarTempW + c_xmarg
	V1_GuiControl("MoveDraw", IdTextInfo17, "x" . xNext . "y" . yNext)

	;Place SANDBOX
	V1_P := V1_ControlPos("Pos", IdText10), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	xNext := OutVarTempX
,	yNext := OutVarTempY + OutVarTempH
,	wNext := Width - (2 * c_xmarg + LeftColumnW + c_WofMiddleButton)
	V1_GuiControl("MoveDraw", IdEdit10, "x" . xNext . "y" . yNext . "w" . wNext)

	;PLACE MB (Middle Button)
	xNext := LeftColumnW
,	yNext := c_ymarg
,	hNext := Height - 2 * c_ymarg 
	V1_GuiControl("MoveDraw", IdButton5, "x" . xNext . "y" . yNext . "h" . hNext)

	F_GuiHS3_LVcolumnScale()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiHS3_Resize4(Width, Height)	;(ini_Sandbox) and (SbAtLeft)
{
	global ;assume-global mode
	local wNext := 0, hNext := 0
	
	; OutputDebug, % A_ThisFunc . "`n"
	;Place TABLE (ListView)
	xNext := LeftColumnW + c_WofMiddleButton + c_xmarg
,	yNext := c_ymarg + c_HofText
,	wNext := Width - (2 * c_xmarg + LeftColumnW + c_WofMiddleButton)
,	hNext := Height - (c_ymarg + c_HofText + c_ymarg)
	V1_GuiControl("MoveDraw", IdListView1, "x" . xNext . "y" . yNext . "w" . wNext . "h" . hNext)

	;Place SANDBOX LABEL + info
	xNext := c_xmarg
,	yNext := LeftColumnH + c_ymarg
	V1_GuiControl("MoveDraw", IdText10, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdText10), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	xNext := OutVarTempX + OutVarTempW + c_xmarg
	V1_GuiControl("MoveDraw", IdTextInfo17, "x" . xNext . "y" . yNext)
	
	;Place SANDBOX
	xNext := c_xmarg
,	yNext := LeftColumnH + c_ymarg + c_HofText
,	wNext := LeftColumnW - 2 * c_ymarg
	V1_GuiControl("MoveDraw", IdEdit10, "x" . xNext . "y" . yNext . "w" . wNext)

	;PLACE MB (Middle Button)
	xNext := LeftColumnW
,	yNext := c_ymarg
,	hNext := Height - 2 * c_ymarg 
	V1_GuiControl("MoveDraw", IdButton5, "x" . xNext . "y" . yNext . "h" . hNext)

	F_GuiHS3_LVcolumnScale()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiHS3_Resize6(Width, Height)	;(!ini_Sandbox and !SbAtLeft)
{
	global ;assume-global mode
	local	xNext := 0, yNext := 0, wNext := 0, hNext := 0
		,	OutVarTemp := 0, 	OutVarTempX := 0, 	OutVarTempY := 0, 	OutVarTempW := 0, 	OutVarTempH := 0

	; OutputDebug, % A_ThisFunc . "`n"
	;Place TABLE (ListView)
	xNext := LeftColumnW + c_WofMiddleButton + c_xmarg
,	yNext := c_ymarg + c_HofText
,	wNext := Width - (2 * c_xmarg + LeftColumnW + c_WofMiddleButton)
,	hNext := Height - (c_ymarg + 2 * c_HofText + 2 * c_ymarg)
	V1_GuiControl("MoveDraw", IdListView1, "x" . xNext . "y" . yNext . "w" . wNext . "h" . hNext)

	;Place SANDBOX LABEL + info
	xNext := LeftColumnW + c_WofMiddleButton + c_xmarg
,	yNext := Height - (c_ymarg + c_HofText)
	V1_GuiControl("MoveDraw", IdText10, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdText10), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	xNext := OutVarTempX + OutVarTempW + c_xmarg
	V1_GuiControl("MoveDraw", IdTextInfo17, "x" . xNext . "y" . yNext)

	;Place SANDBOX (void)

	;PLACE MB (Middle Button)
	xNext := LeftColumnW
,	yNext := c_ymarg
,	hNext := Height - 2 * c_ymarg 
	V1_GuiControl("MoveDraw", IdButton5, "x" . xNext . "y" . yNext . "h" . hNext)

	F_GuiHS3_LVcolumnScale()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiHS3_Resize8(Width, Height)	;(!ini_Sandbox and SbAtLeft)
{
	global ;assume-global mode
	local	xNext := 0, yNext := 0, wNext := 0, hNext := 0
		,	OutVarTemp := 0, 	OutVarTempX := 0, 	OutVarTempY := 0, 	OutVarTempW := 0, 	OutVarTempH := 0

	; OutputDebug, % A_ThisFunc . "`n"
	;Place TABLE (ListView)
	xNext := LeftColumnW + c_WofMiddleButton + c_xmarg
,	yNext := c_ymarg + c_HofText
,	wNext := Width - (2 * c_xmarg + LeftColumnW + c_WofMiddleButton)
,	hNext := Height - (c_ymarg + c_HofText + c_ymarg)
	V1_GuiControl("MoveDraw", IdListView1, "x" . xNext . "y" . yNext . "w" . wNext . "h" . hNext)

	;Place SANDBOX LABEL + info
	xNext := c_ymarg
,	yNext := LeftColumnH + c_ymarg
	V1_GuiControl("MoveDraw", IdText10, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdText10), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	xNext := OutVarTempX + OutVarTempW + c_xmarg
	V1_GuiControl("MoveDraw", IdTextInfo17, "x" . xNext . "y" . yNext)

	;Place SANDBOX (void)

	;Place MB (Middle Button)
	xNext := LeftColumnW
,	yNext := c_ymarg
,	hNext := Height - 2 * c_ymarg 
	V1_GuiControl("MoveDraw", IdButton5, "x" . xNext . "y" . yNext . "h" . hNext)
	
	F_GuiHS3_LVcolumnScale()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
HS3GuiSize(GuiHwnd, EventInfo, Width, Height) ;Gui event (automatically generated)
{	;This function toggles static flag f_SbAtLeft
	global 	;assume-global mode of operation
	static	f_SbAtLeft := false

	; OutputDebug, 	% A_ThisFunc . A_Space . "EventInfo:" . A_Space . EventInfo . "`n"
	HS3_GuiWidth  	:= Width	;used by F_SaveGUIPos() Width 	is local variable, HS3_GuiWidth 	is global
,	HS3_GuiHeight 	:= Height	;used by F_SaveGUIPos() Height	is local variable, HS3_GuiHeight 	is global

	Switch EventInfo, false
	{
		Case 1: 
			ini_HS3GuiMaximized := false
,			ini_WhichGui 		:= "HS3"		;The window has been minimized.
			Critical("Off")
			Sleep(-1)

		Case 2: 
			ini_HS3GuiMaximized 	:= true		;The window has been maximized.
			if (ini_Sandbox)
			{
				if (Height < LeftColumnH + 2 * c_ymarg + c_HofText + c_HofSandbox)
				{
					f_SbAtLeft := false
					F_GuiHS3_Resize2(Width, Height)
					return
				}
				else	;if (Height >= LeftColumnH + 2 * c_ymarg + c_HofText + c_HofSandbox)
				{
					f_SbAtLeft := true
					F_GuiHS3_Resize4(Width, Height)
					return
				}
			}
			else		;(!iniSandbox)
			{
				if (Height < LeftColumnH + c_ymarg + c_HofText + c_ymarg)
				{
					f_SbAtLeft := false
					F_GuiHS3_Resize6(Width, Height)
					return
				}
				else	;if (Height > LeftColumnH + c_ymarg + c_HofText)
				{
					f_SbAtLeft := true
					F_GuiHS3_Resize8(Width, Height)
					return
				}
			}
		Default:	;E.G. window has been restored
			ini_HS3GuiMaximized := false
			if (ini_Sandbox)
			{
				if (Height < LeftColumnH + 2 * c_ymarg + c_HofText + c_HofSandbox)
				{
					f_SbAtLeft := false
					F_GuiHS3_Resize2(Width, Height)
					return
				}
				else	;if (Height >= LeftColumnH + 2 * c_ymarg + c_HofText + c_HofSandbox)
				{
					f_SbAtLeft := true
					F_GuiHS3_Resize4(Width, Height)
					return
				}
			}
			else		;(!iniSandbox)
			{
				if (Height < LeftColumnH + c_ymarg + c_HofText + c_ymarg)
				{
					f_SbAtLeft := false
					F_GuiHS3_Resize6(Width, Height)
					return
				}
				else	;if (Height > LeftColumnH + c_ymarg + c_HofText)
				{
					f_SbAtLeft := true
					F_GuiHS3_Resize8(Width, Height)
					return
				}
			}
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SelectLibrary()
{
	global 	;assume-global mode
	local	key := 0, value := "", name := "", str1 := []
	
	V1_Gui(F_WhichGui() . ":" . A_Space . "Submit", "NoHide")
	V1_Gui("HS3: Default")	;All of the ListView function operate upon the current default GUI window.
	V1_GuiControl("-Redraw", IdListView1)	;much faster for big libraries
	V1_LV_Delete()
	v_LibHotstringCnt 	:= 0
,	name 			:= SubStr(v_SelectHotstringLibrary, 1, -4)
	for key, value in a_Library
	{
		if (value = name)
		{
			str1[1] := a_EnableDisable[key]
,			str1[2] := a_Triggerstring[key]
,			str1[3] := a_Options[key]
,			str1[4] := a_OutputFunction[key]
,			str1[5] := a_Hotstring[key]
,			str1[6] := a_Comment[key]
			V1_LV_Add("", str1[1], str1[2], str1[3], str1[4], str1[5], str1[6], a_Id[key])
			v_LibHotstringCnt++
		}
	}
	UpdateLibraryCounter(v_LibHotstringCnt, v_TotalHotstringCnt)
	V1_GuiControl("+Redraw", IdListView1)	;Afterward, use GuiControl, +Redraw to re-enable redrawing (which also repaints the control).
	V1_LV_ModifyCol(2, "Sort")	;without this line content of library is loaded in the same order as it was saved last time; keep in mind that after any change (e.g. change of exiting definition) the whole file is sorted and saved again
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_HSLV() ; copy content of List View 1 to editable fields of HS3 Gui
{
	global	;assume global mode of operation
	Critical("On")
	local	temp := ""

	; OutputDebug, % "A_ThisFunc:" . A_ThisFunc . A_Space . "V1_A_GuiEvent:" . V1_A_GuiEvent . A_Space . "V1_A_GuiControl:" . V1_A_GuiControl . A_Space . "A_EventInfo:" . A_EventInfo . A_Space . "V1_ErrorLevel:" . V1_ErrorLevel . "`n"
	; OutputDebug, % "Key:" . GetKeyName(Format("vk{:x}", A_EventInfo)) . "`n"
	Switch V1_A_GuiEvent, false
	{
		Default:
			Critical("Off")
			return
		Case "Normal", "C":		
			F_LV1_CopyContentToHS3()
			V1_GuiControl("Focus", IdListView1)
		Case "K":	;The user has pressed a key while the ListView has focus
			temp := GetKeyName(Format("vk{:x}", V1_A_EventInfo))
			if (InStr(temp, "Del")) or (InStr(temp, "F8"))
			{
				FocusedControl := V1_GuiControlGet("HS3: Focus")
				OutputDebug("FocusedControl:" . FocusedControl . "`n")
				if (FocusedControl = "SysListView321")
					F_DeleteHotstring()				
			}	
	}
	Critical("Off")
}	
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LV1_EnDisDefinition()	;enable or disable d(t, o, h)
{
	global	;assume-global mode
	local	Row := 0, Id := 0, key := 0, Enable := false

	V1_Gui("HS3: Default")	;in order to activate ListView
	if !(Row := V1_LV_GetNext())
		return
	Id := V1_LV_GetText(Row, 7), key := F_KeyOfId(Id), Enable := a_EnableDisable[key] != "En"
	o_Store.SetEnabled(Id, Enable)
	if (Enable)
		F_ModifyHDef(a_Triggerstring[key], a_Options[key], a_Hotstring[key], a_OutputFunction[key], true, a_Library[key])
	else
		F_SwitchOff(key)
	a_EnableDisable[key] := Enable ? "En" : "Dis"
	V1_LV_Modify(Row, "Col1", a_EnableDisable[key])
	F_RefreshTips()
	V1_GuiControl("Focus", IdListView1)
	if (!Enable)	;If current definition was disabled, search for duplicated definitions and enable the first one.
		F_SearchSimilarDef(a_Triggerstring[key])
	F_Confirm(TransA["New settings are now applied."], , , , , true)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LV1_CopyContentToHS3()
{
	global ;v_EnDis ;assume-global mode of operation
	local Options := "", Fun := "", EnDis := "", vHotstring := "", OTextMenu := "", Comment := "", SelectedRow := 0

	if !(SelectedRow := V1_LV_GetNext())
		return
	
	v_Triggerstring := V1_LV_GetText(SelectedRow, 2)
	V1_GuiControl("HS3:", IdEdit1, v_Triggerstring)
	V1_GuiControl("HS4:", IdEdit1, v_Triggerstring)
	Options := V1_LV_GetText(SelectedRow, 3)
	if (InStr(Options, "*"))
	{
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
		V1_GuiControl("HS3: Font", IdCheckBox1)
		V1_GuiControl("HS4: Font", IdCheckBox1b)
		V1_GuiControl("HS3:", IdCheckBox1, "1")
		V1_GuiControl("HS4:", IdCheckBox1b, "1")
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
	}
	else
	{
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_GuiControl("HS3: Font", IdCheckBox1)
		V1_GuiControl("HS4: Font", IdCheckBox1b)
		V1_GuiControl("HS3:", IdCheckBox1, "0")
		V1_GuiControl("HS4:", IdCheckBox1b, "0")
	}
	if (InStr(Options, "C"))
	{
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
		V1_GuiControl("HS3: Font", TransA["Case Sensitive (C)"])
		V1_GuiControl("HS4: Font", TransA["Case Sensitive (C)"])
		V1_GuiControl("HS3:", TransA["Case Sensitive (C)"], "1")
		V1_GuiControl("HS4:", TransA["Case Sensitive (C)"], "1")
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
	}
	if (InStr(Options, "C1"))
	{
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
		V1_GuiControl("HS3: Font", TransA["Not Case-Conforming (C1)"])
		V1_GuiControl("HS4: Font", TransA["Not Case-Conforming (C1)"])
		V1_GuiControl("HS3:", TransA["Not Case-Conforming (C1)"], "1")
		V1_GuiControl("HS4:", TransA["Not Case-Conforming (C1)"], "1")
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
	}
	if (InStr(Options, "C2"))
		{
			V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
			V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
			V1_GuiControl("HS3: Font", TransA["Capitalize each word (C2)"])
			V1_GuiControl("HS4: Font", TransA["Capitalize each word (C2)"])
			V1_GuiControl("HS3:", TransA["Capitalize each word (C2)"], "1")
			V1_GuiControl("HS4:", TransA["Capitalize each word (C2)"], "1")
			V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
			V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		}
	if (!InStr(Options, "C1")) and (!InStr(Options, "C")) and (!InStr(Options, "C2"))
	{
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_GuiControl("HS3: Font", TransA["Case Sensitive (C)"])
		V1_GuiControl("HS4: Font", TransA["Case Sensitive (C)"])
		V1_GuiControl("HS3: Font", TransA["Case-Conforming"])
		V1_GuiControl("HS4: Font", TransA["Case-Conforming"])
		V1_GuiControl("HS3: Font", TransA["Not Case-Conforming (C1)"])
		V1_GuiControl("HS4: Font", TransA["Not Case-Conforming (C1)"])
		V1_GuiControl("HS3: Font", TransA["Capitalize each word (C2)"])
		V1_GuiControl("HS4: Font", TransA["Capitalize each word (C2)"])
		V1_GuiControl("HS3:", TransA["Case-Conforming"], "1")
		V1_GuiControl("HS4:", TransA["Case-Conforming"], "1")
	}
	if (InStr(Options, "B0"))
	{
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
		V1_GuiControl("HS3: Font", IdCheckBox3)
		V1_GuiControl("HS4: Font", IdCheckBox3b)
		V1_GuiControl("HS3:", IdCheckBox3, "1")
		V1_GuiControl("HS4:", IdCheckBox3b, "1")
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
	}
	else
	{
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_GuiControl("HS3: Font", IdCheckBox3)
		V1_GuiControl("HS4: Font", IdCheckBox3b)
		V1_GuiControl("HS3:", IdCheckBox3, "0")
		V1_GuiControl("HS4:", IdCheckBox3b, "0")
	}
	if (InStr(Options, "?"))
	{
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
		V1_GuiControl("HS3: Font", IdCheckBox4)
		V1_GuiControl("HS4: Font", IdCheckBox4b)
		V1_GuiControl("HS3:", IdCheckBox4, "1")
		V1_GuiControl("HS4:", IdCheckBox4b, "1")
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
	}
	else
	{
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_GuiControl("HS3: Font", IdCheckBox4)
		V1_GuiControl("HS4: Font", IdCheckBox4b)
		V1_GuiControl("HS3:", IdCheckBox4, "0")
		V1_GuiControl("HS4:", IdCheckBox4b, "0")
	}
	if (InStr(Options, "O"))
	{
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
		V1_GuiControl("HS3: Font", IdCheckBox5)
		V1_GuiControl("HS4: Font", IdCheckBox5b)
		V1_GuiControl("HS3:", IdCheckBox5, "1")
		V1_GuiControl("HS4:", IdCheckBox5b, "1")
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
	}
	else
	{
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_GuiControl("HS3: Font", IdCheckBox5)
		V1_GuiControl("HS4: Font", IdCheckBox5b)
		V1_GuiControl("HS3:", IdCheckBox5, "0")
		V1_GuiControl("HS4:", IdCheckBox5b, "0")
	}
	if (InStr(Options, "Z"))
	{
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
		V1_GuiControl("HS3: Font", IdCheckBox8)
		V1_GuiControl("HS4: Font", IdCheckBox8b)
		V1_GuiControl("HS3:", IdCheckBox8, "1")
		V1_GuiControl("HS4:", IdCheckBox8b, "1")
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
	}
	else
	{
		V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
		V1_GuiControl("HS3: Font", IdCheckBox8)
		V1_GuiControl("HS4: Font", IdCheckBox8b)
		V1_GuiControl("HS3:", IdCheckBox8, "0")
		V1_GuiControl("HS4:", IdCheckBox8b, "0")
	}
	
	Fun := V1_LV_GetText(SelectedRow, 4)
	Switch Fun, false
	{
		Case "SI":	;SendFun := "F_Simple_Output"
			V1_GuiControl("HS3: ChooseString", IdDDL1, "SendInput (SI)")
			V1_GuiControl("HS4: ChooseString", IdDDL1b, "SendInput (SI)")
		Case "CL":	;SendFun := "F_Simple_Output"
			V1_GuiControl("HS3: ChooseString", IdDDL1, "Clipboard (CL)")
			V1_GuiControl("HS4: ChooseString", IdDDL1b, "Clipboard (CL)")
		Case "MCL":	;SendFun := "F_HMenu_Output"
			V1_GuiControl("HS3: ChooseString", IdDDL1, "Menu & Clipboard (MCL)")
			V1_GuiControl("HS4: ChooseString", IdDDL1b, "Menu & Clipboard (MCL)")
		Case "MSI":	;SendFun := "F_HMenu_Output"
			V1_GuiControl("HS3: ChooseString", IdDDL1, "Menu & SendInput (MSI)")
			V1_GuiControl("HS4: ChooseString", IdDDL1b, "Menu & SendInput (MSI)")
		Case "SR":	;SendFun := "F_Simple_Output"
			V1_GuiControl("HS3: ChooseString", IdDDL1, "SendRaw (SR)")
			V1_GuiControl("HS4: ChooseString", IdDDL1b, "SendRaw (SR)")
		Case "SP":	;SendFun := "F_Simple_Output"
			V1_GuiControl("HS3: ChooseString", IdDDL1, "SendPlay (SP)")
			V1_GuiControl("HS4: ChooseString", IdDDL1b, "SendPlay (SP)")
		Case "SE":	;SendFun := "F_Simple_Output"
			V1_GuiControl("HS3: ChooseString", IdDDL1, "SendEvent (SE)")
			V1_GuiControl("HS4: ChooseString", IdDDL1b, "SendEvent (SE)")
		Case "S1":	;SendFun := "F_Simple_Output"
			V1_GuiControl("HS3: ChooseString", IdDDL1, TransA["Special function 1 (S1)"])
			V1_GuiControl("HS4: ChooseString", IdDDL1b, TransA["Special function 1 (S1)"])
		Case "S2":	;SendFun := "F_Simple_Output"
			V1_GuiControl("HS3: ChooseString", IdDDL1, TransA["Special function 2 (S2)"])
			V1_GuiControl("HS4: ChooseString", IdDDL1b, TransA["Special function 2 (S2)"])
		Case "P":		;SendFun := "F_PictureShow"
			V1_GuiControl("HS3: ChooseString", IdDDL1, TransA["Picture (P)"])
			V1_GuiControl("HS4: ChooseString", IdDDL1b, TransA["Picture (P)"])
		Case "R":		;SendFun := "F_RunApplication"
			V1_GuiControl("HS3: ChooseString", IdDDL1, TransA["Run (R)"])
			V1_GuiControl("HS4: ChooseString", IdDDL1b, TransA["Run (R)"])
	}
	
	EnDis := V1_LV_GetText(SelectedRow, 1)
	if (EnDis = "En")		;local variable
		v_EnDis := true	;global variable
	if (EnDis = "Dis")		;local variable
		v_EnDis := false	;global variable
	
	vHotstring := V1_LV_GetText(SelectedRow, 5)
	if ((Fun = "MCL") or (Fun = "MSI"))
	{
		OTextMenu := StrSplit(vHotstring, c_MHDelimiter)
		V1_GuiControl("HS3:", "v_EnterHotstring", OTextMenu[1])
		V1_GuiControl("HS4:", "v_EnterHotstring", OTextMenu[1])
		V1_GuiControl("HS3:", "v_EnterHotstring1", OTextMenu[2])
		V1_GuiControl("HS4:", "v_EnterHotstring1", OTextMenu[2])
		V1_GuiControl("HS3:", "v_EnterHotstring2", OTextMenu[3])
		V1_GuiControl("HS4:", "v_EnterHotstring2", OTextMenu[3])
		V1_GuiControl("HS3:", "v_EnterHotstring3", OTextMenu[4])
		V1_GuiControl("HS4:", "v_EnterHotstring3", OTextMenu[4])
		V1_GuiControl("HS3:", "v_EnterHotstring4", OTextMenu[5])
		V1_GuiControl("HS4:", "v_EnterHotstring4", OTextMenu[5])
		V1_GuiControl("HS3:", "v_EnterHotstring5", OTextMenu[6])
		V1_GuiControl("HS4:", "v_EnterHotstring5", OTextMenu[6])
		V1_GuiControl("HS3:", "v_EnterHotstring6", OTextMenu[7])
		V1_GuiControl("HS4:", "v_EnterHotstring6", OTextMenu[7])
	}
	else
	{
		V1_GuiControl("HS3:", "v_EnterHotstring", vHotstring)
		V1_GuiControl("HS4:", "v_EnterHotstring", vHotstring)
	}
	
	Comment := V1_LV_GetText(SelectedRow, 6)
	V1_GuiControl("HS3:", "v_Comment", Comment)
	V1_GuiControl("HS4:", "v_Comment", Comment)
	
	F_SelectFunction()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

F_SelectFunction()
{
	global ;assume-global mode
	
	v_SelectFunction := V1_GuiControlGet(F_WhichGui() . ":", "v_SelectFunction")	;Retrieves the contents of the control.
	
	if InStr(v_SelectFunction, "Menu")
	{
		V1_GuiControl("HS3: Enable", "v_EnterHotstring1")
		V1_GuiControl("HS4: Enable", "v_EnterHotstring1")
		V1_GuiControl("HS3: Enable", "v_EnterHotstring2")
		V1_GuiControl("HS4: Enable", "v_EnterHotstring2")
		V1_GuiControl("HS3: Enable", "v_EnterHotstring3")
		V1_GuiControl("HS4: Enable", "v_EnterHotstring3")
		V1_GuiControl("HS3: Enable", "v_EnterHotstring4")
		V1_GuiControl("HS4: Enable", "v_EnterHotstring4")
		V1_GuiControl("HS3: Enable", "v_EnterHotstring5")
		V1_GuiControl("HS4: Enable", "v_EnterHotstring5")
		V1_GuiControl("HS3: Enable", "v_EnterHotstring6")
		V1_GuiControl("HS4: Enable", "v_EnterHotstring6")
	}
	else
	{
		V1_GuiControl("HS3:", "v_EnterHotstring1")	;Puts new contents into the control. Value := "". Makes empty this control.
		V1_GuiControl("HS4:", "v_EnterHotstring1")	;Puts new contents into the control. Value := "". Makes empty this control.
		V1_GuiControl("HS3:", "v_EnterHotstring2")
		V1_GuiControl("HS4:", "v_EnterHotstring2")
		V1_GuiControl("HS3:", "v_EnterHotstring3")
		V1_GuiControl("HS4:", "v_EnterHotstring3")
		V1_GuiControl("HS3:", "v_EnterHotstring4")
		V1_GuiControl("HS4:", "v_EnterHotstring4")
		V1_GuiControl("HS3:", "v_EnterHotstring5")
		V1_GuiControl("HS4:", "v_EnterHotstring5")
		V1_GuiControl("HS3:", "v_EnterHotstring6")
		V1_GuiControl("HS4:", "v_EnterHotstring6")
		V1_GuiControl("HS3: Disable", "v_EnterHotstring1")
		V1_GuiControl("HS4: Disable", "v_EnterHotstring1")
		V1_GuiControl("HS3: Disable", "v_EnterHotstring2")
		V1_GuiControl("HS4: Disable", "v_EnterHotstring2")
		V1_GuiControl("HS3: Disable", "v_EnterHotstring3")
		V1_GuiControl("HS4: Disable", "v_EnterHotstring3")
		V1_GuiControl("HS3: Disable", "v_EnterHotstring4")
		V1_GuiControl("HS4: Disable", "v_EnterHotstring4")
		V1_GuiControl("HS3: Disable", "v_EnterHotstring5")
		V1_GuiControl("HS4: Disable", "v_EnterHotstring5")
		V1_GuiControl("HS3: Disable", "v_EnterHotstring6")
		V1_GuiControl("HS4: Disable", "v_EnterHotstring6")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ToggleSandbox()
{
	global ;assume-global mode
	
	V1_Menu("ConfGUI", "ToggleCheck", TransA["Show Sandbox"] . "`tCtrl + F6")
	ini_Sandbox := !(ini_Sandbox)
	if (ini_Sandbox)
	{
		V1_GuiControl("Show", IdEdit10)
		V1_GuiControl("Show", IdEdit10b)
	}
	else
	{
		V1_GuiControl("Hide", IdEdit10)
		V1_GuiControl("Hide", IdEdit10b)
	}

	Switch F_WhichGui(), false
	{
		Case "HS3":
			HS3GuiSize(GuiHwnd := HS3GuiHwnd, EventInfo := 0, Width := HS3_GuiWidth, Height := HS3_GuiHeight)
		Case "HS4": 
			HS4GuiSize(GuiHwnd := HS4GuiHwnd, EventInfo := 0, Width := LeftColumnW + c_ymarg + c_WofMiddleButton, Height := ini_Sandbox ? LeftColumnH + 2 * c_ymarg + c_HofText + c_HofSandbox : LeftColumnH + 2 * c_ymarg + c_HofText)
			V1_Gui("HS4: Show", "AutoSize")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ChangeButtonNames()
{
	global 	;assume-global mode
	
	if !WinExist(SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["question"] . A_Space . TransA["1 or 2"])
	return  ; Keep waiting.
	SetTimer(,0) ; If Label is omitted, A_ThisLabel will be used.
	WinActivate()
	V1_ControlSetText("Button1", "&1")
	V1_ControlSetText("Button2", "&2")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_UpdateSelHotLibDDL()
{	;Load content of DDL2 and mark disabled libraries
	global ;assume-global mode
	local key := "", value := "", FinalString := ""
	
	if (ini_LoadLib.Count) ;if ini_LoadLib isn't empty
	{
		FinalString .= TransA["↓ Click here to select hotstring library ↓"] . "||"
		for key, value in ini_LoadLib
		{
			if !(value)
				FinalString .= key . A_Space . TransA["DISABLED"]
			else
				FinalString .= key 

			FinalString .= "|"
		}
	}
	else ;if ini_LoadLib is empty
		FinalString .=  TransA["No libraries have been found!"] . "||" 
	
	V1_GuiControl("", IdDDL2, "|" . FinalString)	;To replace (overwrite) the list instead, include a pipe as the first character
	V1_GuiControl("", IdDDL2b, "|" . FinalString)	;To replace (overwrite) the list instead, include a pipe as the first character
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_GuiHS4_EnDis(EnDis)	;EnDis = "Disable" or "Enable"
{
	global ;assume-global mode of operation
	static	PS_IdEdit3b := false, PS_IdEdit4b := false, PS_IdEdit5b := false, PS_IdEdit6b := false, PS_IdEdit7b := false, PS_IdEdit8b := false

	V1_Menu("HSMenu", EnDis, TransA["Configuration"])
	V1_Menu("HSMenu", EnDis, TransA["Search (F3)"])
	V1_Menu("HSMenu", EnDis, TransA["Libraries"])
	V1_Menu("HSMenu", EnDis, TransA["Clipboard Delay (F7)"])
	V1_Menu("HSMenu", EnDis, TransA["Application"])
	V1_Menu("HSMenu", EnDis, TransA["About / Help"])

	V1_GuiControl(EnDis, IdText1b)
	V1_GuiControl(EnDis, IdTextInfo1b)
	V1_GuiControl(EnDis, IdEdit1b)
	V1_GuiControl(EnDis, IdGroupBox1b)
	V1_GuiControl(EnDis, IdCheckBox1b)
	V1_GuiControl(EnDis, IdTextInfo2b)
	V1_GuiControl(EnDis, IdRadioCaseCCb)
	V1_GuiControl(EnDis, IdRadioCaseCSb)
	V1_GuiControl(EnDis, IdRadioCaseC1b)
	V1_GuiControl(EnDis, IdRadioCaseC2b)
	V1_GuiControl(EnDis, IdTextInfo3b)
	V1_GuiControl(EnDis, IdCheckBox3b)
	V1_GuiControl(EnDis, IdTextInfo4b)
	V1_GuiControl(EnDis, IdTextInfo5b)
	V1_GuiControl(EnDis, IdCheckBox4b)
	V1_GuiControl(EnDis, IdTextInfo6b)
	V1_GuiControl(EnDis, IdTextInfo7b)
	V1_GuiControl(EnDis, IdCheckBox5b)
	V1_GuiControl(EnDis, IdTextInfo8b)
	V1_GuiControl(EnDis, IdCheckBox8b)
	V1_GuiControl(EnDis, IdTextInfo9b)
	V1_GuiControl(EnDis, IdTextInfo10b)
	V1_GuiControl(EnDis, IdText3b)
	V1_GuiControl(EnDis, IdTextInfo12b)
	V1_GuiControl(EnDis, IdDDL1b)
	V1_GuiControl(EnDis, IdText4b)
	V1_GuiControl(EnDis, IdTextInfo13b)
	V1_GuiControl(EnDis, IdEdit2b)
	if (EnDis = "Disable")
	{
		PS_IdEdit3b := V1_GuiControlGet("Enabled", IdEdit3b)
		PS_IdEdit4b := V1_GuiControlGet("Enabled", IdEdit4b)
		PS_IdEdit5b := V1_GuiControlGet("Enabled", IdEdit5b)
		PS_IdEdit6b := V1_GuiControlGet("Enabled", IdEdit6b)
		PS_IdEdit7b := V1_GuiControlGet("Enabled", IdEdit7b)
		PS_IdEdit8b := V1_GuiControlGet("Enabled", IdEdit8b)
	}
	if (EnDis = "Enable") and (PS_IdEdit3b)	
		V1_GuiControl(EnDis, IdEdit3b)
	if (EnDis = "Enable") and (PS_IdEdit4b)	
		V1_GuiControl(EnDis, IdEdit4b)
	if (EnDis = "Enable") and (PS_IdEdit5b)
		V1_GuiControl(EnDis, IdEdit5b)
	if (EnDis = "Enable") and (PS_IdEdit6b)	
		V1_GuiControl(EnDis, IdEdit6b)
	if (EnDis = "Enable") and (PS_IdEdit7b)	
		V1_GuiControl(EnDis, IdEdit7b)
	if (EnDis = "Enable") and (PS_IdEdit8b)	
		V1_GuiControl(EnDis, IdEdit8b)

	V1_GuiControl(EnDis, IdText5b)
	V1_GuiControl(EnDis, IdTextInfo14b)
	V1_GuiControl(EnDis, IdEdit9b)
	V1_GuiControl(EnDis, IdText6b)
	V1_GuiControl(EnDis, IdTextInfo15b)
	V1_GuiControl(EnDis, IdDDL2b)
	V1_GuiControl(EnDis, IdButton2b)
	V1_GuiControl(EnDis, IdButton3b)
	V1_GuiControl(EnDis, IdButton5b)
	V1_GuiControl(EnDis, IdText10b)
	V1_GuiControl(EnDis, IdTextInfo17b)
	V1_GuiControl(EnDis, IdEdit10b)
	V1_GuiControl(EnDis, IdText2b)
	V1_GuiControl(EnDis, IdText12b)
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_GuiHS4_Create()
{
	global ;assume-global mode of operation
	local x0 := 0, y0 := 0
	
;1. Definition of HS4 GUI.
	V1_Gui("HS4: New", "-Resize +HwndHS4GuiHwnd +OwnDialogs -MaximizeBox", A_ScriptName . A_Space . A_Space . A_Space . A_Space . A_Space . "(" . F_ParseHotkey(ini_HK_Main, "space") . ")")
	V1_Gui("HS4: Margin", c_xmarg, c_ymarg)
	V1_Gui("HS4: Color", c_WindowColor, c_ControlColor)
	
;2. Prepare all text objects according to mock-up.
	V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdText1b", TransA["Enter triggerstring"])
	V1_Gui("HS4: Font", "s" . c_FontSize + 2)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdTextInfo1b", "ⓘ")
	V1_GuiControl("+g", IdTextInfo1b, F_TI_EnterTriggerstring)
	
	V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("HS4: Add", "Edit", "x0 y0 HwndIdEdit1b vv_TriggerString")
	
	V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("HS4: Add", "GroupBox", "x0 y0 HwndIdGroupBox1b", TransA["Select triggerstring option(s)"])
	V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	
	V1_Gui("HS4: Add", "CheckBox", "x0 y0 HwndIdCheckBox1b gF_Checkbox vv_OptionImmediateExecute", TransA["Immediate Execute (*)"])
	V1_Gui("HS4: Font", "s" . c_FontSize + 2)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdTextInfo2b", "ⓘ")
	V1_GuiControl("+g", IdTextInfo2b, F_TI_ImmediateExecute)
	
	V1_Gui("HS4: Font", "s" . c_FontSize)
	V1_Gui("HS4: Add", "Radio", "x0 y0 HwndIdRadioCaseCCb AltSubmit vv_RadioCaseGroup Checked gF_RadioCaseCol", TransA["Case-Conforming"])	;these lines have to stay together in order to keep the same variable for group of radios
	V1_Gui("HS4: Add", "Radio", "x0 y0 HWndIdRadioCaseCSb AltSubmit gF_RadioCaseCol", TransA["Case Sensitive (C)"])
	V1_Gui("HS4: Add", "Radio", "x0 y0 HwndIdRadioCaseC1b AltSubmit gF_RadioCaseCol", TransA["Not Case-Conforming (C1)"])
	V1_Gui("HS4: Add", "Radio", "x0 y0 HwndIdRadioCaseC2b AltSubmit gF_RadioCaseCol", TransA["Capitalize each word (C2)"])
	V1_Gui("HS4: Font", "s" . c_FontSize + 2)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdTextInfo3b", "ⓘ")
	V1_GuiControl("+g", IdTextInfo3b, F_TI_CaseConforming)
	
	V1_Gui("HS4: Font", "s" . c_FontSize)
	V1_Gui("HS4: Add", "CheckBox", "x0 y0 HwndIdCheckBox3b gF_Checkbox vv_OptionNoBackspace", TransA["No Backspace (B0)"])
	V1_Gui("HS4: Font", "s" . c_FontSize + 2)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdTextInfo4b", "ⓘ")
	V1_GuiControl("+g", IdTextInfo4b, F_TI_NoBackSpace)
	
	V1_Gui("HS4: Font", "s" . c_FontSize)
	V1_Gui("HS4: Font", "s" . c_FontSize + 2)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdTextInfo5b", "ⓘ")
	V1_GuiControl("+g", IdTextInfo5b, F_TI_CaseSensitive)
	
	V1_Gui("HS4: Font", "s" . c_FontSize)
	V1_Gui("HS4: Add", "CheckBox", "x0 y0 HwndIdCheckBox4b gF_Checkbox vv_OptionInsideWord", TransA["Inside Word (?)"])
	V1_Gui("HS4: Font", "s" . c_FontSize + 2)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdTextInfo6b", "ⓘ")
	V1_GuiControl("+g", IdTextInfo6b, F_TI_InsideWord)
	
	V1_Gui("HS4: Font", "s" . c_FontSize)
	V1_Gui("HS4: Font", "s" . c_FontSize + 2)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdTextInfo7b", "ⓘ")
	V1_GuiControl("+g", IdTextInfo7b, F_TI_NotCaseConforming)

	V1_Gui("HS4: Font", "s" . c_FontSize)
	V1_Gui("HS4: Font", "s" . c_FontSize + 2)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdTextInfo9b", "ⓘ")
	V1_GuiControl("+g", IdTextInfo9b, F_TI_CapitalizeEachWord)

	V1_Gui("HS4: Font", "s" . c_FontSize)
	V1_Gui("HS4: Add", "CheckBox", "x0 y0 HwndIdCheckBox5b gF_Checkbox vv_OptionNoEndChar", TransA["No EndChar (O)"])
	V1_Gui("HS4: Font", "s" . c_FontSize + 2)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdTextInfo8b", "ⓘ")
	V1_GuiControl("+g", IdTextInfo8b, F_TI_NoEndChar)
	
	V1_Gui("HS4: Font", "s" . c_FontSize)
	V1_Gui("HS4: Add", "CheckBox", "x0 y0 HwndIdCheckBox8b gF_Checkbox vv_OptionReset", TransA["Reset Recognizer (Z)"])
	V1_Gui("HS4: Font", "s" . c_FontSize + 2)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdTextInfo10b", "ⓘ")
	V1_GuiControl("+g", IdTextInfo10b, F_TI_OptionResetRecognizer)
	
	V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdText3b", TransA["Select hotstring output function"])
	V1_Gui("HS4: Font", "s" . c_FontSize + 2)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdTextInfo12b", "ⓘ")
	V1_GuiControl("+g", IdTextInfo12b, TI_SHOF)
	V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	
	V1_Gui("HS4: Add", "DropDownList", "x0 y0 HwndIdDDL1b vv_SelectFunction gF_SelectFunction", "SendInput (SI)||Clipboard (CL)|" . "Menu & SendInput (MSI)|Menu & Clipboard (MCL)|" . TransA["Special function 1 (S1)"] . "|" . TransA["Special function 2 (S2)"] . "|" . TransA["Picture (P)"] . "|" . TransA["Run (R)"] . "|" . "SendRaw (SR)|SendPlay (SP)|SendEvent (SE)")
	
	V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdText4b", TransA["Enter hotstring"])
	V1_Gui("HS4: Font", "s" . c_FontSize + 2)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdTextInfo13b", "ⓘ")
	V1_GuiControl("+g", IdTextInfo13b, TI_EnterHotstring)
	V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	
	V1_Gui("HS4: Add", "Edit", "x0 y0 HwndIdEdit2b vv_EnterHotstring	r2")
	V1_Gui("HS4: Add", "Edit", "x0 y0 HwndIdEdit3b vv_EnterHotstring1	r2 Disabled")
	V1_Gui("HS4: Add", "Edit", "x0 y0 HwndIdEdit4b vv_EnterHotstring2	r2 Disabled")
	V1_Gui("HS4: Add", "Edit", "x0 y0 HwndIdEdit5b vv_EnterHotstring3	r2 Disabled")
	V1_Gui("HS4: Add", "Edit", "x0 y0 HwndIdEdit6b vv_EnterHotstring4	r2 Disabled")
	V1_Gui("HS4: Add", "Edit", "x0 y0 HwndIdEdit7b vv_EnterHotstring5	r2 Disabled")
	V1_Gui("HS4: Add", "Edit", "x0 y0 HwndIdEdit8b vv_EnterHotstring6	r2 Disabled")
	
	V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdText5b", TransA["Add comment (optional)"])
	V1_Gui("HS4: Font", "s" . c_FontSize + 2)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdTextInfo14b", "ⓘ")
	V1_GuiControl("+g", IdTextInfo14b, TI_AddComment)
	V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	
	V1_Gui("HS4: Add", "Edit", "x0 y0 HwndIdEdit9b vv_Comment Limit64")
	
	V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdText6b", TransA["Select hotstring library"])
	V1_Gui("HS4: Font", "s" . c_FontSize + 2)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdTextInfo15b", "ⓘ")
	V1_GuiControl("+g", IdTextInfo15b, TI_SelectHotstringLib)

	V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdText12b Right", "00000 / 00000 / 00000")	;0000 are placeholders
	V1_Gui("HS4: Font", "s" . c_FontSize + 2)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdText2b", " ⓘ")
	TI_LibStats		:= F_ShowLongTooltip.bind(TransA["TI_LibStats"])
	V1_GuiControl("+g", IdText2b, TI_LibStats)
	
	V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("HS4: Add", "DropDownList", "x0 y0 HwndIdDDL2b vv_SelectHotstringLibrary gF_SelectLibrary Sort")
	
	V1_Gui("HS4: Add", "Button", "x0 y0 HwndIdButton2b gF_AddHotstring", TransA["Add / Edit hotstring (F9)"])
	V1_Gui("HS4: Add", "Button", "x0 y0 HwndIdButton3b gF_Clear", TransA["Clear (F5)"])
	
	V1_Gui("HS4: Add", "Button", "x0 y0 HwndIdButton5b gF_ToggleRightColumn", "⯈`nF4")
	V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdText10b", TransA["Sandbox"] . A_Space . "(" . "F6" . A_Space . TransA["to activate"] . A_Space . "or" . A_Space . "Ctrl + F6" . A_Space . TransA["to toggle"] . ")")
	V1_Gui("HS4: Font", "s" . c_FontSize + 2)
	V1_Gui("HS4: Add", "Text", "x0 y0 HwndIdTextInfo17b", "ⓘ")
	V1_GuiControl("+g", IdTextInfo17b, TI_Sandbox)
	V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	
	V1_Gui("HS4: Add", "Edit", "x0 y0 HwndIdEdit10b vv_Sandbox r3")	; r3 = 3x rows of text
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_GuiHS3_EnDis(EnDis)	;EnDis = "Disable" or "Enable"
{
	global ;assume-global mode of operation
	static	PS_IdEdit3 := false, PS_IdEdit4 := false, PS_IdEdit5 := false, PS_IdEdit6 := false, PS_IdEdit7 := false, PS_IdEdit8 := false

	V1_Menu("HSMenu", EnDis, TransA["Configuration"])
	V1_Menu("HSMenu", EnDis, TransA["Search (F3)"])
	V1_Menu("HSMenu", EnDis, TransA["Libraries"])
	V1_Menu("HSMenu", EnDis, TransA["Clipboard Delay (F7)"])
	V1_Menu("HSMenu", EnDis, TransA["Application"])
	V1_Menu("HSMenu", EnDis, TransA["About / Help"])

	V1_GuiControl(EnDis, IdText1)
	V1_GuiControl(EnDis, IdTextInfo1)
	V1_GuiControl(EnDis, IdEdit1)
	V1_GuiControl(EnDis, IdGroupBox1)
	V1_GuiControl(EnDis, IdCheckBox1)
	V1_GuiControl(EnDis, IdTextInfo2)
	V1_GuiControl(EnDis, IdRadioCaseCC)
	V1_GuiControl(EnDis, IdRadioCaseCS)
	V1_GuiControl(EnDis, IdRadioCaseC1)
	V1_GuiControl(EnDis, IdRadioCaseC2)
	V1_GuiControl(EnDis, IdTextInfo3)
	V1_GuiControl(EnDis, IdTextInfo5)
	V1_GuiControl(EnDis, IdTextInfo7)
	V1_GuiControl(EnDis, IdCheckBox3)
	V1_GuiControl(EnDis, IdCheckBox4)
	V1_GuiControl(EnDis, IdCheckBox5)
	V1_GuiControl(EnDis, IdTextInfo4)
	V1_GuiControl(EnDis, IdTextInfo6)
	V1_GuiControl(EnDis, IdTextInfo8)
	V1_GuiControl(EnDis, IdTextInfo9)
	V1_GuiControl(EnDis, IdCheckBox8)
	V1_GuiControl(EnDis, IdTextInfo10)
	V1_GuiControl(EnDis, IdText3)
	V1_GuiControl(EnDis, IdTextInfo12)
	V1_GuiControl(EnDis, IdDDL1)
	V1_GuiControl(EnDis, IdText4)
	V1_GuiControl(EnDis, IdTextInfo13)
	V1_GuiControl(EnDis, IdEdit2)
	if (EnDis = "Disable")
	{
		PS_IdEdit3 := V1_GuiControlGet("Enabled", IdEdit3)
		PS_IdEdit4 := V1_GuiControlGet("Enabled", IdEdit4)
		PS_IdEdit5 := V1_GuiControlGet("Enabled", IdEdit5)
		PS_IdEdit6 := V1_GuiControlGet("Enabled", IdEdit6)
		PS_IdEdit7 := V1_GuiControlGet("Enabled", IdEdit7)
		PS_IdEdit8 := V1_GuiControlGet("Enabled", IdEdit8)
	}
	if (PS_IdEdit3)	
		V1_GuiControl(EnDis, IdEdit3)
	if (PS_IdEdit4)	
		V1_GuiControl(EnDis, IdEdit4)
	if (PS_IdEdit5)
		V1_GuiControl(EnDis, IdEdit5)
	if (PS_IdEdit6)	
		V1_GuiControl(EnDis, IdEdit6)
	if (PS_IdEdit7)	
		V1_GuiControl(EnDis, IdEdit7)
	if (PS_IdEdit8)	
		V1_GuiControl(EnDis, IdEdit8)
	V1_GuiControl(EnDis, IdText5)
	V1_GuiControl(EnDis, IdTextInfo14)
	V1_GuiControl(EnDis, IdEdit9)
	V1_GuiControl(EnDis, IdText6)
	V1_GuiControl(EnDis, IdTextInfo15)
	V1_GuiControl(EnDis, IdDDL2)
	V1_GuiControl(EnDis, IdButton2)
	V1_GuiControl(EnDis, IdButton3)
	V1_GuiControl(EnDis, IdButton5)
	V1_GuiControl(EnDis, IdText7)
	V1_GuiControl(EnDis, IdTextInfo16)
	V1_GuiControl(EnDis, IdText2)
	V1_GuiControl(EnDis, IdText12)
	V1_GuiControl(EnDis, IdListView1)
	if (EnDis = "Disable")	;Text font of ListView isn't grayed out automatically.
	{	; SendMessage, 0x1024, 0, 0x808080,, ahk_id %IdListView1% ; this is alternative
		V1_Gui("HS3: Font", "cGray")
		V1_GuiControl("Font", IdListView1)
		V1_Gui("HS3: Font", "cBlack")
	}
  		
	if (EnDis = "Enable")	; SendMessage, 0x1024, 0, 0,, ahk_id %IdListView1% ;this is alternative ala  fikolek bic ale pwd abcd 
		V1_GuiControl("Font", IdListView1)

	V1_GuiControl(EnDis, IdText10)
	V1_GuiControl(EnDis, IdTextInfo17)
	V1_GuiControl(EnDis, IdEdit10)
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_GuiHS3_Create()
{
	global 	;assume-global mode of operation
	local 	x0 := 0, y0 := 0

	HS3_GuiWidth  				:= 0
,	HS3_GuiHeight 				:= 0
	
;1. Definition of HS3 GUI.
;+Border doesn't work in Microsoft Windows 10
	V1_Gui("HS3: New", "+Resize +HwndHS3GuiHwnd +OwnDialogs", A_ScriptName . A_Space . A_Space . A_Space . A_Space . A_Space . "(" . F_ParseHotkey(ini_HK_Main, "space") . ")")
	V1_Gui("HS3: Margin", c_xmarg, c_ymarg)
	V1_Gui("HS3: Color", c_WindowColor, c_ControlColor)
	
;2. Prepare all text objects according to mock-up.
	V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdText1", TransA["Enter triggerstring"])
	V1_Gui("HS3: Font", "s" . c_FontSize + 2)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdTextInfo1", "ⓘ")
	F_TI_EnterTriggerstring	:= F_ShowLongTooltip.bind(TransA["F_TI_EnterTriggerstring"])
	V1_GuiControl("+g", IdTextInfo1, F_TI_EnterTriggerstring)
	
	V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("HS3: Add", "Edit", "x0 y0 HwndIdEdit1 vv_TriggerString Limit gF_TriggerString")	;Limit: Restricts the user's input to the visible width of the edit field.
	
	V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("HS3: Add", "GroupBox", "x0 y0 HwndIdGroupBox1", TransA["Select triggerstring option(s)"])
	V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	
	V1_Gui("HS3: Add", "CheckBox", "x0 y0 HwndIdCheckBox1 gF_Checkbox vv_OptionImmediateExecute", TransA["Immediate Execute (*)"])
	V1_Gui("HS3: Font", "s" . c_FontSize + 2)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdTextInfo2", "ⓘ")
	F_TI_ImmediateExecute	:= F_ShowLongTooltip.bind(TransA["F_TI_ImmediateExecute"])
	V1_GuiControl("+g", IdTextInfo2, F_TI_ImmediateExecute)
	
	V1_Gui("HS3: Font", "s" . c_FontSize)
	V1_Gui("HS3: Add", "Radio", "x0 y0 HwndIdRadioCaseCC AltSubmit vv_RadioCaseGroup Checked gF_RadioCaseCol", TransA["Case-Conforming"])
	V1_Gui("HS3: Add", "Radio", "x0 y0 HWndIdRadioCaseCS AltSubmit gF_RadioCaseCol", TransA["Case Sensitive (C)"])
	V1_Gui("HS3: Add", "Radio", "x0 y0 HwndIdRadioCaseC1 AltSubmit gF_RadioCaseCol", TransA["Not Case-Conforming (C1)"])
	V1_Gui("HS3: Add", "Radio", "x0 y0 HwndIdRadioCaseC2 AltSubmit gF_RadioCaseCol", TransA["Capitalize each word (C2)"])
	V1_Gui("HS3: Font", "s" . c_FontSize + 2)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdTextInfo3", "ⓘ")
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdTextInfo5", "ⓘ")
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdTextInfo7", "ⓘ")
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdTextInfo9", "ⓘ")
	F_TI_CaseConforming 	:= F_ShowLongTooltip.bind(TransA["F_TI_CaseConforming"])
,	F_TI_CaseSensitive		:= F_ShowLongTooltip.bind(TransA["F_TI_CaseSensitive"])
,	F_TI_NotCaseConforming	:= F_ShowLongTooltip.bind(TransA["F_TI_NotCaseConforming"])
,	F_TI_CapitalizeEachWord	:= F_ShowLongTooltip.bind(TransA["F_TI_CapitalizeEachWord"])
	V1_GuiControl("+g", IdTextInfo3, F_TI_CaseConforming)
	V1_GuiControl("+g", IdTextInfo5, F_TI_CaseSensitive)
	V1_GuiControl("+g", IdTextInfo7, F_TI_NotCaseConforming)
	V1_GuiControl("+g", IdTextInfo9, F_TI_CapitalizeEachWord)
	
	V1_Gui("HS3: Font", "s" . c_FontSize)
	V1_Gui("HS3: Add", "CheckBox", "x0 y0 HwndIdCheckBox3 gF_Checkbox vv_OptionNoBackspace", TransA["No Backspace (B0)"])
	V1_Gui("HS3: Add", "CheckBox", "x0 y0 HwndIdCheckBox4 gF_Checkbox vv_OptionInsideWord", TransA["Inside Word (?)"])
	V1_Gui("HS3: Add", "CheckBox", "x0 y0 HwndIdCheckBox5 gF_Checkbox vv_OptionNoEndChar", TransA["No EndChar (O)"])
	V1_Gui("HS3: Font", "s" . c_FontSize + 2)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdTextInfo4", "ⓘ")
	F_TI_NoBackSpace 		:= F_ShowLongTooltip.bind(TransA["F_TI_NoBackSpace"])
	V1_GuiControl("+g", IdTextInfo4, F_TI_NoBackSpace)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdTextInfo6", "ⓘ")
	F_TI_InsideWord 		:= F_ShowLongTooltip.bind(TransA["F_TI_InsideWord"])
	V1_GuiControl("+g", IdTextInfo6, F_TI_InsideWord)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdTextInfo8", "ⓘ")
	F_TI_NoEndChar 		:= F_ShowLongTooltip.bind(TransA["F_TI_NoEndChar"]) 
	V1_GuiControl("+g", IdTextInfo8, F_TI_NoEndChar)
	
	V1_Gui("HS3: Font", "s" . c_FontSize)
	V1_Gui("HS3: Add", "CheckBox", "x0 y0 HwndIdCheckBox8 gF_Checkbox vv_OptionReset", TransA["Reset Recognizer (Z)"])
	V1_Gui("HS3: Font", "s" . c_FontSize + 2)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdTextInfo10", "ⓘ")
	F_TI_OptionResetRecognizer := F_ShowLongTooltip.bind(TransA["F_TI_OptionResetRecognizer"])
	V1_GuiControl("+g", IdTextInfo10, F_TI_OptionResetRecognizer)
	
	V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdText3", TransA["Select hotstring output function"])
	V1_Gui("HS3: Font", "s" . c_FontSize + 2)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdTextInfo12", "ⓘ")
	TI_SHOF				:= F_ShowLongTooltip.bind(TransA["TI_SHOF"])
	V1_GuiControl("+g", IdTextInfo12, TI_SHOF)
	V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	
	V1_Gui("HS3: Add", "DropDownList", "x0 y0 HwndIdDDL1 vv_SelectFunction gF_SelectFunction", "SendInput (SI)||Clipboard (CL)|" . "Menu & SendInput (MSI)|Menu & Clipboard (MCL)|" . TransA["Special function 1 (S1)"] . "|" . TransA["Special function 2 (S2)"] . "|" . TransA["Picture (P)"] . "|" . TransA["Run (R)"] . "|" . "SendRaw (SR)|SendPlay (SP)|SendEvent (SE)")
	V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdText4", TransA["Enter hotstring"])
	V1_Gui("HS3: Font", "s" . c_FontSize + 2)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdTextInfo13", "ⓘ")
	TI_EnterHotstring		:= F_ShowLongTooltip.bind(TransA["TI_EnterHotstring"])
	V1_GuiControl("+g", IdTextInfo13, TI_EnterHotstring)
	V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	
	V1_Gui("HS3: Add", "Edit", "x0 y0 HwndIdEdit2 vv_EnterHotstring   r2")	;r2 important to create multi-line edit field and enable entering long text.
	V1_Gui("HS3: Add", "Edit", "x0 y0 HwndIdEdit3 vv_EnterHotstring1  r2 Disabled")
	V1_Gui("HS3: Add", "Edit", "x0 y0 HwndIdEdit4 vv_EnterHotstring2  r2 Disabled")
	V1_Gui("HS3: Add", "Edit", "x0 y0 HwndIdEdit5 vv_EnterHotstring3  r2 Disabled")
	V1_Gui("HS3: Add", "Edit", "x0 y0 HwndIdEdit6 vv_EnterHotstring4  r2 Disabled")
	V1_Gui("HS3: Add", "Edit", "x0 y0 HwndIdEdit7 vv_EnterHotstring5  r2 Disabled")
	V1_Gui("HS3: Add", "Edit", "x0 y0 HwndIdEdit8 vv_EnterHotstring6  r2 Disabled")
	
	V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdText5", TransA["Add comment (optional)"])
	V1_Gui("HS3: Font", "s" . c_FontSize + 2)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdTextInfo14", "ⓘ")
	TI_AddComment			:= F_ShowLongTooltip.bind(TransA["TI_AddComment"])
	V1_GuiControl("+g", IdTextInfo14, TI_AddComment)
	
	V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	
	V1_Gui("HS3: Add", "Edit", "x0 y0 HwndIdEdit9 vv_Comment Limit96")
	
	V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdText6", TransA["Select hotstring library"])
	V1_Gui("HS3: Font", "s" . c_FontSize + 2)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdTextInfo15", "ⓘ")
	TI_SelectHotstringLib	:= F_ShowLongTooltip.bind(TransA["TI_SelectHotstringLib"])
	V1_GuiControl("+g", IdTextInfo15, TI_SelectHotstringLib)

	V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdText12 Right", "00000 / 00000 / 00000")	;0000 just to occupy some space / reserve it for future use
	V1_Gui("HS3: Font", "s" . c_FontSize + 2)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdText2", " ⓘ")
	TI_LibStats		:= F_ShowLongTooltip.bind(TransA["TI_LibStats"])
	V1_GuiControl("+g", IdText2, TI_LibStats)
	
	V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	
	V1_Gui("HS3: Add", "DropDownList", "x0 y0 HwndIdDDL2 vv_SelectHotstringLibrary gF_SelectLibrary Sort")
	
	V1_Gui("HS3: Add", "Button", "x0 y0 HwndIdButton2 gF_AddHotstring", TransA["Add / Edit hotstring (F9)"])
	V1_Gui("HS3: Add", "Button", "x0 y0 HwndIdButton3 gF_Clear", TransA["Clear (F5)"])
	V1_Gui("HS3: Add", "Button", "x0 y0 HwndIdButton5 gF_ToggleRightColumn", "⯇`nF4")
	
	V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdText7", TransA["Library content (F2, context menu)"])
	V1_Gui("HS3: Font", "s" . c_FontSize + 2)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdTextInfo16", "ⓘ")
	TI_LibraryContent		:= F_ShowLongTooltip.bind(TransA["TI_LibraryContent"])
	V1_GuiControl("+g", IdTextInfo16, TI_LibraryContent)
	
	V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("HS3: Add", "ListView", "x0 y0 HwndIdListView1 LV0x1 vv_LibraryContent AltSubmit gF_HSLV -Multi Grid BackgroundE1E1E1", TransA["En/Dis|Triggerstring|Trigg Opt|Out Fun|Hotstring|Comment"] . "|Id")	;Trick with "BackgroundE1E1E1": There is no simple way to distinguish ListView header from the rest of table, but to change background color.
	
	V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColorHighlighted, c_FontType)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdText10", TransA["Sandbox"] . A_Space . "(" . "F6" . A_Space . TransA["to activate"] . A_Space . "or" . A_Space . "Ctrl + F6" . A_Space . TransA["to toggle"] . ")")
	V1_Gui("HS3: Font", "s" . c_FontSize + 2)
	V1_Gui("HS3: Add", "Text", "x0 y0 HwndIdTextInfo17", "ⓘ")
	TI_Sandbox		:= F_ShowLongTooltip.bind(TransA["TI_Sandbox"])
	V1_GuiControl("+g", IdTextInfo17, TI_Sandbox)
	
	V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("HS3: Add", "Edit", "x0 y0 HwndIdEdit10 vv_Sandbox r3")	; r3 = 3x rows of text
	V1_Gui("HS3: Add", "Button", "Hidden Default gF_HSLV")	;trick to catch if user presses Enter on ListView1
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_TriggerString()	; To be launched automatically whenever the user or the script changes the contents of the control. Replace space with U+2423 (open box ␣)
{
	global ;assume-global mode 

	if (ini_ShowWhiteChars)
	{
		V1_Gui(V1_A_Gui . ": Submit", "NoHide")	;Saves the contents of each control to its associated variable
		if (InStr(v_TriggerString, A_Space)) ;If <space> is detected within v_TriggerString
		{
			v_TriggerString := StrReplace(v_TriggerString, A_Space, "␣") ;Replace <space> with U+2423 (open box ␣)
			V1_GuiControl(V1_A_Gui . ":", IdEdit1, v_TriggerString)	;put new value into GuiControl
			V1_ControlSend("Edit1", "{End}", "A")	;send to Edit1 {End} character. Without that cursor is moved to the beginning of Edit field.
		}	
	}	
}
; ------------------------------------------------------------------------------------------------------------------------------------

F_HS3_DefineConstants()
{
	global ;assume-global mode
	local OutVarTemp := 0, OutVarTempX := 0, OutVarTempY := 0, OutVarTempW := 0, OutVarTempH := 0	;Within a function, to create a set of variables that is local instead of global, declare OutputVar as a local variable prior to using command GuiControlGet, Pos. However, it is often also necessary to declare each variable in the set, due to a common source of confusion.	
	
;Determine weight / height of main types of text objects. Convention: global variables which are in fact constants, will have "c_" prefix.
	V1_P := V1_ControlPos("Pos", IdText1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	c_HofText			:= OutVarTempH
	V1_P := V1_ControlPos("Pos", IdEdit1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	c_HofEdit			:= OutVarTempH
	V1_P := V1_ControlPos("Pos", IdButton3), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H	;button "Clear (F5)"
	c_HofButton		:= OutVarTempH
	V1_P := V1_ControlPos("Pos", IdCheckBox1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	c_HofCheckBox		:= OutVarTempH
	V1_P := V1_ControlPos("Pos", IdDDL1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	c_HofDropDownList 	:= OutVarTempH
	V1_P := V1_ControlPos("Pos", IdEdit10), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	c_HofSandbox		:= OutVarTempH
	V1_P := V1_ControlPos("Pos", IdButton5), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	c_WofMiddleButton  	:= OutVarTempW
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_RadioCaseCol()
{
	global ;assume-global mode
	Switch F_WhichGui(), false
	{
		Case "HS3": 
			V1_Gui("HS3: Submit", "NoHide")
			F_HS3RadioCaseGroup(v_RadioCaseGroup)
		Case "HS4": 
			V1_Gui("HS4: Submit", "NoHide")
			F_HS4RadioCaseGroup(v_RadioCaseGroup)
	}
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_HS3RadioCaseGroup(v_RadioCaseGroup)
{
	global ;assume-global mode
	Switch v_RadioCaseGroup, false
	{
		Case 1:
			V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
			V1_GuiControl("HS3: Font", TransA["Case Sensitive (C)"])
			V1_GuiControl("HS3: Font", TransA["Case-Conforming"])
			V1_GuiControl("HS3: Font", TransA["Not Case-Conforming (C1)"])
			V1_GuiControl("HS3: Font", TransA["Capitalize each word (C2)"])
			V1_GuiControl("HS3:", TransA["Case-Conforming"], "1")
		Case 2:
			V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
			V1_GuiControl("HS3: Font", TransA["Case Sensitive (C)"])
			V1_GuiControl("HS3:", TransA["Case Sensitive (C)"], "1")
			V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
			V1_GuiControl("HS3: Font", TransA["Case-Conforming"])
			V1_GuiControl("HS3: Font", TransA["Not Case-Conforming (C1)"])
			V1_GuiControl("HS3: Font", TransA["Capitalize each word (C2)"])
		Case 3:
			V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
			V1_GuiControl("HS3: Font", TransA["Not Case-Conforming (C1)"])
			V1_GuiControl("HS3:", TransA["Not Case-Conforming (C1)"], "1")
			V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
			V1_GuiControl("HS3: Font", TransA["Case Sensitive (C)"])
			V1_GuiControl("HS3: Font", TransA["Case-Conforming"])
			V1_GuiControl("HS3: Font", TransA["Capitalize each word (C2)"])
		Case 4: 
			V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
			V1_GuiControl("HS3: Font", TransA["Capitalize each word (C2)"])
			V1_GuiControl("HS3:", TransA["Capitalize each word (C2)"], "1")
			V1_Gui("HS3: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
			V1_GuiControl("HS3: Font", TransA["Case Sensitive (C)"])
			V1_GuiControl("HS3: Font", TransA["Case-Conforming"])
			V1_GuiControl("HS3: Font", TransA["Not Case-Conforming (C1)"])
		}
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_HS4RadioCaseGroup(v_RadioCaseGroup)
{
	global ;assume-global mode
	Switch v_RadioCaseGroup, false
	{
		Case 1:
			V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
			V1_GuiControl("HS4: Font", TransA["Case Sensitive (C)"])
			V1_GuiControl("HS4: Font", TransA["Case-Conforming"])
			V1_GuiControl("HS4: Font", TransA["Not Case-Conforming (C1)"])
			V1_GuiControl("HS4: Font", TransA["Capitalize each word (C2)"])
			V1_GuiControl("HS4:", TransA["Case-Conforming"], "1")
		Case 2:
			V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
			V1_GuiControl("HS4: Font", TransA["Case Sensitive (C)"])
			V1_GuiControl("HS4:", TransA["Case Sensitive (C)"], "1")
			V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
			V1_GuiControl("HS4: Font", TransA["Case-Conforming"])
			V1_GuiControl("HS4: Font", TransA["Not Case-Conforming (C1)"])
			V1_GuiControl("HS4: Font", TransA["Capitalize each word (C2)"])
		Case 3: 
			V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
			V1_GuiControl("HS4: Font", TransA["Not Case-Conforming (C1)"])
			V1_GuiControl("HS4:", TransA["Not Case-Conforming (C1)"], "1")
			V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
			V1_GuiControl("HS4: Font", TransA["Case Sensitive (C)"])
			V1_GuiControl("HS4: Font", TransA["Case-Conforming"])
			V1_GuiControl("HS4: Font", TransA["Capitalize each word (C2)"])
		Case 4: 
			V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "cGreen Norm", c_FontType)
			V1_GuiControl("HS4: Font", TransA["Capitalize each word (C2)"])
			V1_GuiControl("HS4:", TransA["Capitalize each word (C2)"], "1")
			V1_Gui("HS4: Font", "s" . c_FontSize . A_Space . "c" . c_FontColor . A_Space . "Norm", c_FontType)
			V1_GuiControl("HS4: Font", TransA["Case Sensitive (C)"])
			V1_GuiControl("HS4: Font", TransA["Case-Conforming"])
			V1_GuiControl("HS4:", TransA["Not Case-Conforming (C1)"])
	}
}
;------------------------------------------------------------------------------------------------------------------------------------
F_GuiHS4_DetermineConstraints()
{
	global ;assume-global mode
	local OutVarTemp := 0, 	OutVarTempX := 0, 	OutVarTempY := 0, 	OutVarTempW := 0, 	OutVarTempH := 0 ;Within a function, to create a set of variables that is local instead of global, declare OutputVar as a local variable prior to using command GuiControlGet, Pos. However, it is often also necessary to declare each variable in the set, due to a common source of confusion.
		,OutVarTemp1 := 0, 	OutVarTemp1X := 0, 	OutVarTemp1Y := 0, 	OutVarTemp1W := 0, 	OutVarTemp1H := 0
		,OutVarTemp2 := 0, 	OutVarTemp2X := 0, 	OutVarTemp2Y := 0, 	OutVarTemp2W := 0, 	OutVarTemp2H := 0
		,OutVarTemp3 := 0, 	OutVarTemp3X := 0, 	OutVarTemp3Y := 0, 	OutVarTemp3W := 0, 	OutVarTemp3H := 0
		,OutVarTemp4 := 0, 	OutVarTemp4X := 0, 	OutVarTemp4Y := 0, 	OutVarTemp4W := 0, 	OutVarTemp4H := 0
		,OutVarTemp5 := 0, 	OutVarTemp5X := 0, 	OutVarTemp5Y := 0, 	OutVarTemp5W := 0, 	OutVarTemp5H := 0
		,OutVarTemp6 := 0, 	OutVarTemp6X := 0, 	OutVarTemp6Y := 0, 	OutVarTemp6W := 0, 	OutVarTemp6H := 0
		,xNext := 0, 		yNext := 0, 			wNext := 0, 			hNext := 0
		,WleftMiniColumn := 0,	WrightMiniColumn := 0,	SpaceBetweenColumns := 0
		,W_InfoSign := 0, 		W_C1 := 0,			W_C2 := 0,			GPB := 0
		,LeftColumnW := 0,		LeftColumnH := 0
	
;4. Determine constraints, according to mock-up
;4.1. Determine left columnt width
	V1_P := V1_ControlPos("Pos", IdTextInfo1b), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	W_InfoSign := OutVarTemp1W
	
	V1_P := V1_ControlPos("Pos", IdCheckBox1b), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdCheckBox3b), OutVarTemp2X := V1_P.X, OutVarTemp2Y := V1_P.Y, OutVarTemp2W := V1_P.W, OutVarTemp2H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdCheckBox4b), OutVarTemp3X := V1_P.X, OutVarTemp3Y := V1_P.Y, OutVarTemp3W := V1_P.W, OutVarTemp3H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdCheckBox5b), OutVarTemp4X := V1_P.X, OutVarTemp4Y := V1_P.Y, OutVarTemp4W := V1_P.W, OutVarTemp4H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdCheckBox8b), OutVarTemp6X := V1_P.X, OutVarTemp6Y := V1_P.Y, OutVarTemp6W := V1_P.W, OutVarTemp6H := V1_P.H
	W_C1 := Max(OutVarTemp1W, OutVarTemp2W, OutVarTemp3W, OutVarTemp4W, OutVarTemp6W) + c_xmarg + W_InfoSign
	
	V1_P := V1_ControlPos("Pos", IdRadioCaseCCb), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdRadioCaseCSb), OutVarTemp2X := V1_P.X, OutVarTemp2Y := V1_P.Y, OutVarTemp2W := V1_P.W, OutVarTemp2H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdRadioCaseC1b), OutVarTemp3X := V1_P.X, OutVarTemp3Y := V1_P.Y, OutVarTemp3W := V1_P.W, OutVarTemp3H := V1_P.H
	; GuiControlGet, OutVarTemp4, Pos, % IdCheckBox6b
	W_C2 := Max(OutVarTemp1W, OutVarTemp2W, OutVarTemp3W, OutVarTemp4W) + c_xmarg + W_InfoSign
	
,	LeftColumnW := 2 * c_xmarg + W_C1 + c_xmarg + W_C2 + c_xmarg
	
;5. Move text objects to correct position
;5.1. Left column
;5.1.1. Enter triggerstring
	xNext := c_xmarg
,	yNext := c_ymarg
	V1_GuiControl("Move", IdText1b, "x" . xNext . "y" . yNext)
	
	V1_P := V1_ControlPos("Pos", IdText1b), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W + c_xmarg
	V1_GuiControl("Move", IdTextInfo1b, "x" . xNext . "y" . yNext)
	xNext += W_InfoSign + c_xmarg
,	wNext := LeftColumnW - xNext - c_xmarg
	V1_GuiControl("Move", IdEdit1b, "x" . xNext . "y" . yNext . "w" . wNext)
	
;5.1.2. Select trigger options
	xNext := c_xmarg 
,	yNext := c_ymarg + c_HofEdit + c_HofText 
,	wNext := c_xmarg + W_C1 + c_xmarg  + W_C2
,	hNext := c_HofText + c_ymarg + c_HofCheckBox * 5 + c_ymarg
	V1_GuiControl("Move", IdGroupBox1b, "x" . xNext . "y" . yNext . "w" . wNext . "h" . hNext)
;5.1.2.1. Raw 1: Immediate execute (*) + Case-Conforming
	xNext += c_xmarg
,	yNext += c_HofText + c_ymarg
	V1_GuiControl("Move", IdCheckBox1b, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdCheckBox1), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W
	V1_GuiControl("Move", IdTextInfo2b, "x" . xNext . "y" . yNext)
	xNext := c_xmarg * 2 + W_C1 + c_xmarg
	V1_GuiControl("Move", IdRadioCaseCCb, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdRadioCaseCCb), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W
	V1_GuiControl("Move", IdTextInfo3b, "x" . xNext . "y" . yNext)
;5.1.2.2. Raw 2: No Backspace (B0)	+ Case Sensitive (C)
	xNext := c_xmarg * 2
,	yNext += c_HofCheckBox
	V1_GuiControl("Move", IdCheckBox3b, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdCheckBox3b), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W
	V1_GuiControl("Move", IdTextInfo4b, "x" . xNext . "y" . yNext)
	xNext := c_xmarg * 2 + W_C1 + c_xmarg
	V1_GuiControl("Move", IdRadioCaseCSb, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdRadioCaseCSb), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W
	V1_GuiControl("Move", IdTextInfo5b, "x" . xNext . "y" . yNext)
;5.1.2.3. Raw 3: Inside Word (?) + Not Case-Conforming (C1)
	xNext := c_xmarg * 2
,	yNext += c_HofCheckBox
	V1_GuiControl("Move", IdCheckBox4b, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdCheckBox4b), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W
	V1_GuiControl("Move", IdTextInfo6b, "x" . xNext . "y" . yNext)
	xNext := c_xmarg * 2 + W_C1 + c_xmarg
	V1_GuiControl("Move", IdRadioCaseC1b, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdRadioCaseC1b), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W
	V1_GuiControl("Move", IdTextInfo7b, "x" . xNext . "y" . yNext)
;5.1.2.4. Raw 4: No EndChar (O) + Capitalize each word (C2)
	xNext := c_xmarg * 2
,	yNext += c_HofCheckBox
	V1_GuiControl("Move", IdCheckBox5b, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdCheckBox5), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W
	V1_GuiControl("Move", IdTextInfo8b, "x" . xNext . "y" . yNext)
	xNext := c_xmarg * 2 + W_C1 + c_xmarg
	V1_GuiControl("Move", IdRadioCaseC2b, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdRadioCaseC2b), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W
	V1_GuiControl("Move", IdTextInfo9b, "x" . xNext . "y" . yNext)
;5.1.2.6. Raw 5: Reset Recognizer (Z) + Disable
	xNext := c_xmarg * 2
,	yNext += c_HofCheckBox
	V1_GuiControl("Move", IdCheckBox8b, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdCheckBox8), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W
	V1_GuiControl("Move", IdTextInfo10b, "x" . xNext . "y" . yNext)
;5.1.3. Select hotstring output function
	xNext := c_xmarg
,	yNext += c_HofCheckBox + c_ymarg * 2
	V1_GuiControl("Move", IdText3b, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdText3b), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W + c_xmarg
	V1_GuiControl("Move", IdTextInfo12b, "x" . xNext . "y" . yNext)
	xNext := c_xmarg
,	yNext += c_HofText
,	wNext := LeftColumnW - 2 * c_xmarg
	V1_GuiControl("Move", IdDDL1b, "x" . xNext . "y" . yNext . "w" . wNext)
	
;5.1.4. Enter hotstring
	yNext += c_HofDropDownList + c_ymarg
,	xNext := c_xmarg
	V1_GuiControl("Move", IdText4b, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdText4b), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W + c_xmarg
	V1_GuiControl("Move", IdTextInfo13b, "x" . xNext . "y" . yNext)
	xNext := c_xmarg
,	yNext += c_HofText
,	wNext := LeftColumnW - 2 * c_xmarg
	V1_GuiControl("Move", IdEdit2b, "x" . xNext . "y" . yNext . "w" . wNext)
	yNext += c_HofEdit
	V1_GuiControl("Move", IdEdit3b, "x" . xNext . "y" . yNext . "w" . wNext)
	yNext += c_HofEdit
	V1_GuiControl("Move", IdEdit4b, "x" . xNext . "y" . yNext . "w" . wNext)
	yNext += c_HofEdit
	V1_GuiControl("Move", IdEdit5b, "x" . xNext . "y" . yNext . "w" . wNext)
	yNext += c_HofEdit
	V1_GuiControl("Move", IdEdit6b, "x" . xNext . "y" . yNext . "w" . wNext)
	yNext += c_HofEdit
	V1_GuiControl("Move", IdEdit7b, "x" . xNext . "y" . yNext . "w" . wNext)
	yNext += c_HofEdit
	V1_GuiControl("Move", IdEdit8b, "x" . xNext . "y" . yNext . "w" . wNext)
;5.1.5. Add comment (optional)
	V1_P := V1_ControlPos("Pos", IdEdit8b), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	yNext += OutVarTemp1H + c_ymarg
,	xNext := c_xmarg
	V1_GuiControl("Move", IdText5b, "x" . xNext . "y" . yNext)	;Add comment (optional)
	V1_P := V1_ControlPos("Pos", IdText5b), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W + c_xmarg
	V1_GuiControl("Move", IdTextInfo14b, "x" . xNext . "y" . yNext)	;i
	xNext := c_xmarg
,	yNext += c_HofText
,	wNext := LeftColumnW - 2 * c_xmarg
	V1_GuiControl("Move", IdEdit9b, "x" . xNext . "y" . yNext . "w" . wNext)	;edit comment field
;5.1.6. Select hotstring library
	yNext += c_HofEdit + c_ymarg
,	xNext := c_xmarg
	V1_GuiControl("Move", IdText6b, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdText6b), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W + c_xmarg
	V1_GuiControl("Move", IdTextInfo15b, "x" . xNext . "y" . yNext)
;5.1.7. Library statistics
	V1_P := V1_ControlPos("Pos", IdText2b), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H	;% IdText2	;info about libraries statistics
	xNext := LeftColumnW - c_xmarg - OutVarTemp1W
	V1_GuiControl("Move", IdText2b, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdText12b), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext -= OutVarTemp1W
	V1_GuiControl("MoveDraw", IdText12b, "x" . xNext . "y" . yNext)	;IdText12, value of this library statistics (ratio)
;5.1.8. Hotstring library drop-down list
	yNext += c_HofText
,	xNext := c_xmarg
,	wNext := LeftColumnW - xNext - c_xmarg
	V1_GuiControl("Move", IdDDL2b, "x" xNext "y" yNext "w" . wNext)
;5.1.9. Buttons
	yNext += c_HofDropDownList + c_ymarg
,	xNext := c_xmarg
	V1_GuiControl("Move", IdButton2b, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdButton3b), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext := LeftColumnW - (OutVarTemp1W + c_xmarg)
	V1_GuiControl("Move", IdButton3b, "x" . xNext . "y" . yNext)
	yNext += c_HofButton
,	LeftColumnH := yNext
	; OutputDebug, % "HS4 LeftColumnH:" . A_Space . LeftColumnH . "`n"
;5.1.10 SANDBOX LABEL
	xNext := c_xmarg
,	yNext := LeftColumnH + c_ymarg
	V1_GuiControl("Move", IdText10b, "x" . xNext . "y" . yNext)	;sandobx text
	V1_P := V1_ControlPos("Pos", IdText10b), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	xNext := OutVarTempX + OutVarTempW + c_xmarg
	V1_GuiControl("Move", IdTextInfo17b, "x" . xNext . "y" . yNext)	;i close to sandbox
;5.1.11 SANDBOX	
	xNext := c_xmarg
,	yNext := LeftColumnH + c_HofText + c_ymarg
,	wNext := LeftColumnW - 2 * c_ymarg
	V1_GuiControl("Move", IdEdit10b, "x" . xNext . "y" . yNext . "w" . wNext)	;sandbox edit field
;5.1.12. MB (Middle Button)
	xNext := LeftColumnW
,	yNext := c_ymarg
,	hNext := LeftColumnH + 2 * c_ymarg + c_HofText + c_HofSandbox
	V1_GuiControl("MoveDraw", IdButton5b, "x" . xNext . "y" . yNext . "h" . hNext)

	;OutputDebug, % "LeftColumnH:" . A_Space . LeftColumnH
	HS4MinWidth		:= LeftColumnW 
,	HS4MinHeight		:= LeftColumnH
}
;------------------------------------------------------------------------------------------------------------------------------------
F_GuiHS3_DetermineConstraints()
{
	global ;assume-global mode
	local OutVarTemp := 0, 	OutVarTempX := 0, 	OutVarTempY := 0, 	OutVarTempW := 0, 	OutVarTempH := 0 ;Within a function, to create a set of variables that is local instead of global, declare OutputVar as a local variable prior to using command GuiControlGet, Pos. However, it is often also necessary to declare each variable in the set, due to a common source of confusion.
		,OutVarTemp1 := 0, 	OutVarTemp1X := 0, 	OutVarTemp1Y := 0, 	OutVarTemp1W := 0, 	OutVarTemp1H := 0
		,OutVarTemp2 := 0, 	OutVarTemp2X := 0, 	OutVarTemp2Y := 0, 	OutVarTemp2W := 0, 	OutVarTemp2H := 0
		,OutVarTemp3 := 0, 	OutVarTemp3X := 0, 	OutVarTemp3Y := 0, 	OutVarTemp3W := 0, 	OutVarTemp3H := 0
		,OutVarTemp4 := 0, 	OutVarTemp4X := 0, 	OutVarTemp4Y := 0, 	OutVarTemp4W := 0, 	OutVarTemp4H := 0
		,OutVarTemp5 := 0, 	OutVarTemp5X := 0, 	OutVarTemp5Y := 0, 	OutVarTemp5W := 0, 	OutVarTemp5H := 0
		,OutVarTemp6 := 0, 	OutVarTemp6X := 0, 	OutVarTemp6Y := 0, 	OutVarTemp6W := 0, 	OutVarTemp6H := 0
		,xNext := 0, 		yNext := 0, 			wNext := 0, 			hNext := 0
		,WleftMiniColumn := 0,	WrightMiniColumn := 0,	SpaceBetweenColumns := 0
		,W_InfoSign := 0, 		W_C1 := 0,			W_C2 := 0,			GPB := 0
	
;4. Determine constraints, according to mock-up
;4.1. Determine left columnt width
	V1_P := V1_ControlPos("Pos", IdTextInfo1), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	W_InfoSign := OutVarTemp1W
	
	V1_P := V1_ControlPos("Pos", IdCheckBox1), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdCheckBox3), OutVarTemp2X := V1_P.X, OutVarTemp2Y := V1_P.Y, OutVarTemp2W := V1_P.W, OutVarTemp2H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdCheckBox4), OutVarTemp3X := V1_P.X, OutVarTemp3Y := V1_P.Y, OutVarTemp3W := V1_P.W, OutVarTemp3H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdCheckBox5), OutVarTemp4X := V1_P.X, OutVarTemp4Y := V1_P.Y, OutVarTemp4W := V1_P.W, OutVarTemp4H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdCheckBox8), OutVarTemp6X := V1_P.X, OutVarTemp6Y := V1_P.Y, OutVarTemp6W := V1_P.W, OutVarTemp6H := V1_P.H
	W_C1 := Max(OutVarTemp1W, OutVarTemp2W, OutVarTemp3W, OutVarTemp4W, OutVarTemp6W) + c_xmarg + W_InfoSign
	
	V1_P := V1_ControlPos("Pos", IdRadioCaseCC), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdRadioCaseCS), OutVarTemp2X := V1_P.X, OutVarTemp2Y := V1_P.Y, OutVarTemp2W := V1_P.W, OutVarTemp2H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdRadioCaseC1), OutVarTemp3X := V1_P.X, OutVarTemp3Y := V1_P.Y, OutVarTemp3W := V1_P.W, OutVarTemp3H := V1_P.H
	; GuiControlGet, OutVarTemp4, Pos, % IdCheckBox6
	W_C2 := Max(OutVarTemp1W, OutVarTemp2W, OutVarTemp3W, OutVarTemp4W) + c_xmarg + W_InfoSign
	
,	LeftColumnW := 2 * c_xmarg + W_C1 + c_xmarg + W_C2 + c_xmarg
	
;4.2. Determine right column width
	RightColumnW := LeftColumnW
	
;5. Move text objects to correct position
;5.1. Left column
;5.1.1. Enter triggerstring
	xNext := c_xmarg
,	yNext := c_ymarg
	V1_GuiControl("Move", IdText1, "x" . xNext . "y" . yNext)
	
	V1_P := V1_ControlPos("Pos", IdText1), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W + c_xmarg
	V1_GuiControl("Move", IdTextInfo1, "x" . xNext . "y" . yNext)
	xNext += W_InfoSign + c_xmarg
,	wNext := LeftColumnW - xNext - c_xmarg
	V1_GuiControl("Move", IdEdit1, "x" . xNext . "y" . yNext . "w" . wNext)
	
;5.1.2. Select trigger options
	xNext := c_xmarg 
,	yNext := c_ymarg + c_HofEdit + c_HofText 
,	wNext := c_xmarg + W_C1 + c_xmarg  + W_C2
,	hNext := c_HofText + c_ymarg + c_HofCheckBox * 5 + c_ymarg
	V1_GuiControl("Move", IdGroupBox1, "x" . xNext . "y" . yNext . "w" . wNext . "h" . hNext)
;5.1.2.1. Raw 1: Immediate execute (*) + Case-Conforming
	xNext += c_xmarg
,	yNext += c_HofText + c_ymarg
	V1_GuiControl("Move", IdCheckBox1, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdCheckBox1), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W
	V1_GuiControl("Move", IdTextInfo2, "x" . xNext . "y" . yNext)
	xNext := c_xmarg * 2 + W_C1 + c_xmarg
	V1_GuiControl("Move", IdRadioCaseCC, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdRadioCaseCC), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W
	V1_GuiControl("Move", IdTextInfo3, "x" . xNext . "y" . yNext)
;5.1.2.2. Raw 2: No Backspace (B0)	+ Case Sensitive (C)
	xNext := c_xmarg * 2
,	yNext += c_HofCheckBox
	V1_GuiControl("Move", IdCheckBox3, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdCheckBox3), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W
	V1_GuiControl("Move", IdTextInfo4, "x" . xNext . "y" . yNext)
	xNext := c_xmarg * 2 + W_C1 + c_xmarg
	V1_GuiControl("Move", IdRadioCaseCS, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdRadioCaseCS), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W
	V1_GuiControl("Move", IdTextInfo5, "x" . xNext . "y" . yNext)
;5.1.2.3. Raw 3: Inside Word (?) + Not Case-Conforming (C1)
	xNext := c_xmarg * 2
,	yNext += c_HofCheckBox
	V1_GuiControl("Move", IdCheckBox4, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdCheckBox4), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W
	V1_GuiControl("Move", IdTextInfo6, "x" . xNext . "y" . yNext)
	xNext := c_xmarg * 2 + W_C1 + c_xmarg
	V1_GuiControl("Move", IdRadioCaseC1, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdRadioCaseC1), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W
	V1_GuiControl("Move", IdTextInfo7, "x" . xNext . "y" . yNext)
;5.1.2.4. Raw 4: No EndChar (O) + Capitalize each word (C2)
	xNext := c_xmarg * 2
,	yNext += c_HofCheckBox
	V1_GuiControl("Move", IdCheckBox5, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdCheckBox5), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W
	V1_GuiControl("Move", IdTextInfo8, "x" . xNext . "y" . yNext)
	xNext := c_xmarg * 2 + W_C1 + c_xmarg
	V1_GuiControl("Move", IdRadioCaseC2, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdRadioCaseC2), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W
	V1_GuiControl("Move", IdTextInfo9, "x" . xNext . "y" . yNext)
;5.1.2.6. Raw 5: Reset Recognizer (Z) + Disable
	xNext := c_xmarg * 2
,	yNext += c_HofCheckBox
	V1_GuiControl("Move", IdCheckBox8, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdCheckBox8), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W
	V1_GuiControl("Move", IdTextInfo10, "x" . xNext . "y" . yNext)
;5.1.3. Select hotstring output function
	xNext := c_xmarg
,	yNext += c_HofCheckBox + c_ymarg * 2
	V1_GuiControl("Move", IdText3, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdText3), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W + c_xmarg
	V1_GuiControl("Move", IdTextInfo12, "x" . xNext . "y" . yNext)
	xNext := c_xmarg
,	yNext += c_HofText
,	wNext := LeftColumnW - 2 * c_xmarg
	V1_GuiControl("Move", IdDDL1, "x" . xNext . "y" . yNext . "w" . wNext)
	
;5.1.4. Enter hotstring
	yNext += c_HofDropDownList + c_ymarg
,	xNext := c_xmarg
	V1_GuiControl("Move", IdText4, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdText4), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W + c_xmarg
	V1_GuiControl("Move", IdTextInfo13, "x" . xNext . "y" . yNext)
	xNext := c_xmarg
,	yNext += c_HofText
,	wNext := LeftColumnW - 2 * c_xmarg
	V1_GuiControl("Move", IdEdit2, "x" . xNext . "y" . yNext . "w" . wNext)
	yNext += c_HofEdit
	V1_GuiControl("Move", IdEdit3, "x" . xNext . "y" . yNext . "w" . wNext)
	yNext += c_HofEdit
	V1_GuiControl("Move", IdEdit4, "x" . xNext . "y" . yNext . "w" . wNext)
	yNext += c_HofEdit
	V1_GuiControl("Move", IdEdit5, "x" . xNext . "y" . yNext . "w" . wNext)
	yNext += c_HofEdit
	V1_GuiControl("Move", IdEdit6, "x" . xNext . "y" . yNext . "w" . wNext)
	yNext += c_HofEdit
	V1_GuiControl("Move", IdEdit7, "x" . xNext . "y" . yNext . "w" . wNext)
	yNext += c_HofEdit
	V1_GuiControl("Move", IdEdit8, "x" . xNext . "y" . yNext . "w" . wNext)
;5.1.5. Add comment (optional)
	V1_P := V1_ControlPos("Pos", IdEdit8), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	yNext += OutVarTemp1H + c_ymarg
,	xNext := c_xmarg
	V1_GuiControl("Move", IdText5, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdText5), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W + c_xmarg
	V1_GuiControl("Move", IdTextInfo14, "x" . xNext . "y" . yNext)
	xNext := c_xmarg
,	yNext += c_HofText
,	wNext := LeftColumnW - 2 * c_xmarg
	V1_GuiControl("Move", IdEdit9, "x" . xNext . "y" . yNext . "w" . wNext)
;5.1.6. Select hotstring library text
	yNext += c_HofEdit + c_ymarg
,	xNext := c_xmarg
	V1_GuiControl("Move", IdText6, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdText6), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W + c_xmarg
	V1_GuiControl("Move", IdTextInfo15, "x" . xNext . "y" . yNext)
;5.1.7. Definitions in libraries statistics
	V1_P := V1_ControlPos("Pos", IdText2), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H	;% IdText2	;info about libraries statistics
	xNext := LeftColumnW - c_xmarg - OutVarTemp1W
	V1_GuiControl("Move", IdText2, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdText12), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext -= OutVarTemp1W
	V1_GuiControl("MoveDraw", IdText12, "x" . xNext . "y" . yNext)	;IdText12, value of this library statistics (ratio)
;5.1.8. Drop-down list, select hotstrings library
	yNext += c_HofText
,	xNext := c_xmarg
,	wNext := LeftColumnW - xNext - c_xmarg
	V1_GuiControl("Move", IdDDL2, "x" xNext "y" yNext "w" . wNext)
;5.1.7. Buttons	
	yNext += c_HofDropDownList + c_ymarg
,	xNext := c_xmarg
	V1_GuiControl("Move", IdButton2, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdButton2), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	V1_P := V1_ControlPos("Pos", IdButton3), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext := LeftColumnW - (OutVarTemp1W + c_xmarg)
	V1_GuiControl("Move", IdButton3, "x" . xNext . "y" . yNext)
	yNext += c_HofButton
,	LeftColumnH := yNext
	; OutputDebug, % "HS3 LeftColumnH:" . A_Space . LeftColumnH . "`n"
	
;5.3. Right column
;5.3.1. Position the text "Library content (F2, context menu)"
	yNext := c_ymarg
,	xNext := LeftColumnW + c_WofMiddleButton + c_xmarg
	V1_GuiControl("Move", IdText7, "x" . xNext . "y" . yNext)
	V1_P := V1_ControlPos("Pos", IdText7), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H
	xNext += OutVarTemp1W + c_xmarg
	V1_GuiControl("Move", IdTextInfo16, "x" . xNext . "y" . yNext)	;IdTextInfo16 = i
	
	HS3MinWidth		:= LeftColumnW + c_WofMiddleButton + RightColumnW
,	HS3MinHeight		:= LeftColumnH + c_ymarg
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiAbout_CreateObjects()
{
	global ;assume-global mode
	
	;1. Prepare MyAbout Gui
	V1_Gui("MyAbout: New", "-Resize +HwndMyAboutGuiHwnd +Owner -MaximizeBox -MinimizeBox")
	V1_Gui("MyAbout: Margin", c_xmarg, c_ymarg)
	V1_Gui("MyAbout: Color", c_WindowColor, c_ControlColor)
	
	TransA["Enables Convenient Definition"] := StrReplace(TransA["Enables Convenient Definition"], "``n", "`n")
	;2. Prepare all text objects according to mock-up.
	V1_Gui("MyAbout: Font", "s" . c_FontSize . A_Space . "bold" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("MyAbout: Add", "Text", "x0 y0 HwndIdLine1", TransA["Let's make your PC personal again..."])
	V1_Gui("MyAbout: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	V1_Gui("MyAbout: Add", "Text", "x0 y0 HwndIdLine2", TransA["Enables Convenient Definition"])
	V1_Gui("MyAbout: Add", "Button", "x0 y0 HwndIdAboutOkButton gMyAboutGuiClose Default", TransA["OK"])
	if (A_IsCompiled)
		V1_Gui("MyAbout: Add", "Picture", "x0 y0 HwndIdAboutPicture w96 h96 Icon", A_ScriptFullPath)
	else
		V1_Gui("MyAbout: Add", "Picture", "x0 y0 HwndIdAboutPicture w96 h96", AppIcon)
	V1_Gui("MyAbout: Add", "Text", "x0 y0 HwndIdAboutT1", TransA["Version"] . ":")
	V1_Gui("MyAbout: Add", "Text", "x0 y0 HwndIdAboutT2", AppVersion)
	V1_Gui("MyAbout: Add", "Text", "x0 y0 HwndIdAboutT3", TransA["Mode of operation"] . ":")
	V1_Gui("MyAbout: Add", "Text", "x0 y0 HwndIdAboutT4", TransA["default"])
	V1_Gui("MyAbout: Add", "Text", "x0 y0 HwndIdAboutT5", TransA["Application mode"] . ":")
	V1_Gui("MyAbout: Add", "Text", "x0 y0 HwndIdAboutT6", "ahk")
	V1_Gui("MyAbout: Add", "Text", "x0 y0 HwndIdAboutT7", TransA["AutoHotkey version"] . ":")
	V1_Gui("MyAbout: Add", "Text", "x0 y0 HwndIdAboutT8", A_AhkVersion)
	V1_Gui("MyAbout: Add", "Text", "x0 y0 HwndIdAboutT9", TransA["License"] . ":")
	V1_Gui("MyAbout: Add", "Text", "x0 y0 HwndIdAboutT10", v_LicenseName)
	V1_Gui("MyAbout: Add", "Text", "x0 y0 HwndIdAboutT11", TransA["License type"] . ":")
	V1_Gui("MyAbout: Add", "Text", "x0 y0 HwndIdAboutT12", v_LicenseType)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiAbout_DetermineConstraints()
{
	global ;assume-global mode
	local OutVarTemp := 0, 	OutVarTempX := 0, 	OutVarTempY := 0, 	OutVarTempW := 0, 	OutVarTempH := 0	;Within a function, to create a set of variables that is local instead of global, declare OutputVar as a local variable prior to using command GuiControlGet, Pos. However, it is often also necessary to declare each variable in the set, due to a common source of confusion.
	,	OutVarTemp1 := 0, 	OutVarTemp1X := 0, 	OutVarTemp1Y := 0, 	OutVarTemp1W := 0, 	OutVarTemp1H := 0
	,	OutVarTemp2 := 0, 	OutVarTemp2X := 0, 	OutVarTemp2Y := 0, 	OutVarTemp2W := 0, 	OutVarTemp2H := 0
	,	OutVarTemp3 := 0, 	OutVarTemp3X := 0, 	OutVarTemp3Y := 0, 	OutVarTemp3W := 0, 	OutVarTemp3H := 0
	,	OutVarTemp4 := 0, 	OutVarTemp4X := 0, 	OutVarTemp4Y := 0, 	OutVarTemp4W := 0, 	OutVarTemp4H := 0
	,	xNext := 0, yNext := 0, wNext := 0, hNext := 0
	,	MaxText := 0
	
;4. Determine constraints, according to mock-up
	xNext := c_xmarg, yNext := c_ymarg
	V1_GuiControl("Move", IdLine1, "x" . xNext . "y"  . yNext)	;Let's make your PC personal again...
	V1_P := V1_ControlPos("Pos", IdLine1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	yNext += OutVarTempH + c_ymarg
	V1_GuiControl("Move", IdLine2, "x" . xNext . "y" . yNext)	;Enables Convenient Definition
	
	;Find the longest substring:
	Loop Parse, TransA["Enables Convenient Definition"], "`n"
	{
		OutVarTemp1 := StrLen(Trim(A_LoopField))
		if (OutVarTemp1 > OutVarTemp)
			OutVarTemp := OutVarTemp1
	}
	Loop Parse, TransA["Enables Convenient Definition"], "`n"
	{
		if (StrLen(Trim(A_LoopField)) = OutVarTemp)
		{
			V1_Gui("MyAbout: Add", "Text", "x0 y0 HwndIdLongest", Trim(A_LoopField))
			V1_P := V1_ControlPos("Pos", IdLine1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
			xNext := c_xmarg, yNext := c_ymarg + OutVarTempH + c_ymarg
			V1_GuiControl("Move", IdLongest, "x" . xNext . "y" . yNext)
			V1_GuiControl("Hide", IdLongest)
			Break
		}
	}
	V1_P := V1_ControlPos("Pos", IdAboutT1), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H	;Version
	V1_P := V1_ControlPos("Pos", IdAboutT3), OutVarTemp2X := V1_P.X, OutVarTemp2Y := V1_P.Y, OutVarTemp2W := V1_P.W, OutVarTemp2H := V1_P.H	;Mode of operation
	V1_P := V1_ControlPos("Pos", IdAboutT5), OutVarTemp3X := V1_P.X, OutVarTemp3Y := V1_P.Y, OutVarTemp3W := V1_P.W, OutVarTemp3H := V1_P.H	;Application mode
	V1_P := V1_ControlPos("Pos", IdAboutT7), OutVarTemp4X := V1_P.X, OutVarTemp4Y := V1_P.Y, OutVarTemp4W := V1_P.W, OutVarTemp4H := V1_P.H	;AutoHotkey version
	MaxText := Max(OutVarTemp1W, OutVarTemp2W, OutVarTemp3W, OutVarTemp4W)
	V1_P := V1_ControlPos("Pos", IdLine2), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	xNext := c_xmarg, yNext := OutVarTempY + OutVarTempH + 2 * c_ymarg
	V1_GuiControl("Move", IdAboutT1, "x" . xNext . A_Space . "y" . yNext)	;Version
	xNext := MaxText + 3 * c_xmarg
	V1_GuiControl("Move", IdAboutT2, "x" . xNext . A_Space . "y" . yNext)
	xNext := c_xmarg, yNext += c_HofText
	V1_GuiControl("Move", IdAboutT3, "x" . xNext . A_Space . "y" . yNext)
	xNext := MaxText + 3 * c_xmarg
	if (v_SilentMode = "l")
		V1_GuiControl("", IdAboutT4, TransA["silent"])
	else
		V1_GuiControl("", IdAboutT4, TransA["default"])
	V1_GuiControl("Move", IdAboutT4, "x" . xNext . A_Space . "y" . yNext)
	xNext := c_xmarg, yNext += c_HofText
	V1_GuiControl("Move", IdAboutT5, "x" . xNext . A_Space . "y" . yNext)
	xNext := MaxText + 3 * c_xmarg
	if (A_IsCompiled)
		V1_GuiControl("", IdAboutT6, "exe")
	else
		V1_GuiControl("", IdAboutT6, "ahk")
	V1_GuiControl("Move", IdAboutT6, "x" . xNext . A_Space . "y" . yNext)
	xNext := c_xmarg, yNext += c_HofText
	V1_GuiControl("Move", IdAboutT7, "x" . xNext . A_Space . "y" . yNext)	;AutoHotkey version
	xNext := MaxText + 3 * c_xmarg
	V1_GuiControl("Move", IdAboutT8, "x" . xNext . A_Space . "y" . yNext)
	xNext := c_xmarg, yNext += c_HofText
	V1_GuiControl("Move", IdAboutT9, "x" . xNext . A_Space . "y" . yNext)	;License:
	xNext := MaxText + 3 * c_xmarg
	V1_GuiControl("Move", IdAboutT10, "x" . xNext . A_Space . "y" . yNext)	;EULA or MIT
	if (v_LicenseType = "pro")
		V1_GuiControl("", IdAboutT10, "EULA" . A_Space . TransA["license"])
	if (v_LicenseType = "free")
		V1_GuiControl("", IdAboutT10, "MIT" . A_Space . TransA["license"])
	xNext := c_xmarg, yNext += c_HofText
	V1_GuiControl("Move", IdAboutT11, "x" . xNext . A_Space . "y" . yNext)	;License type:
	xNext := MaxText + 3 * c_xmarg
	V1_GuiControl("Move", IdAboutT12, "x" . xNext . A_Space . "y" . yNext)	;type
	if (v_LicenseType = "pro")
		V1_GuiControl("", IdAboutT12, TransA["pro"])
	if (v_LicenseType = "free")
		V1_GuiControl("", IdAboutT12, TransA["free"])
	xNext := c_xmarg, yNext += c_HofText
	V1_P := V1_ControlPos("Pos", IdLongest), OutVarTemp1X := V1_P.X, OutVarTemp1Y := V1_P.Y, OutVarTemp1W := V1_P.W, OutVarTemp1H := V1_P.H	; weight of the longest text
	V1_P := V1_ControlPos("Pos", IdAboutOkButton), OutVarTemp2X := V1_P.X, OutVarTemp2Y := V1_P.Y, OutVarTemp2W := V1_P.W, OutVarTemp2H := V1_P.H
	wNext := OutVarTemp2W + 2 * c_xmarg
,	xNext := (OutVarTemp1W // 2) - (wNext // 2)
	V1_P := V1_ControlPos("Pos", IdLine2), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	yNext := OutVarTempY + OutVarTempH + 7 * c_HofText + c_ymarg
	V1_GuiControl("Move", IdAboutOkButton, "x" . xNext . "y" . A_Space . yNext . "w" . wNext)
	V1_P := V1_ControlPos("Pos", IdAboutT1), OutVarTemp3X := V1_P.X, OutVarTemp3Y := V1_P.Y, OutVarTemp3W := V1_P.W, OutVarTemp3H := V1_P.H	;Version
	xNext := OutVarTemp1X + OutVarTemp1W - 96 ;96 = chosen size of icon
,	yNext := OutVarTemp3Y
	V1_GuiControl("Move", IdAboutPicture, "x" . xNext . A_Space . "y" . yNext)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 

F_GuiAbout()
{
	global ;assume-global mode
	local Window1X := 0, Window1Y := 0, Window1W := 0, Window1H := 0
		,Window2X := 0, Window2Y := 0, Window2W := 0, Window2H := 0
		,NewWinPosX := 0, NewWinPosY := 0
	
	if (WinExist("ahk_id" . HS3GuiHwnd) or WinExist("ahk_id" . HS3GuiHwnd) or WinExist("ahk_id" . HS4GuiHwnd) or WinExist("ahk_id" . HS4GuiHwnd))
		V1_P := V1_WinGetPos("A"), Window1X := V1_P.X, Window1Y := V1_P.Y, Window1W := V1_P.W, Window1H := V1_P.H
	V1_Gui("MyAbout: Show", "Hide")
	
	DetectHiddenWindows(true)
	V1_P := V1_WinGetPos("ahk_id" . MyAboutGuiHwnd), Window2X := V1_P.X, Window2Y := V1_P.Y, Window2W := V1_P.W, Window2H := V1_P.H
	DetectHiddenWindows(false)
	V1_Gui(V1_A_Gui . ": +Disabled")	;thanks to this line user won't be able to interact with main hotstring window if TTStyling window is available
	if (Window1W)
	{
		NewWinPosX := Round(Window1X + (Window1W / 2) - (Window2W / 2))
		NewWinPosY := Round(Window1Y + (Window1H / 2) - (Window2H / 2))
		V1_Gui("MyAbout: Show", "AutoSize" . A_Space . "x" . NewWinPosX . A_Space . "y" . NewWinPosY, A_ScriptName . ":" . A_Space . TransA["About this application..."])
	}
	else
		V1_Gui("MyAbout: Show", "Center AutoSize", A_ScriptName . ":" . A_Space . TransA["About this application..."])
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_AutoXYWH(DimSize, cList*)	;moves and resizes controls together with the window; based on http://ahkscript.org/boards/viewtopic.php?t=1079
{
	static cInfo := Map()	;position of each control and size of the window from the first call
	local Ctrl, P, I, dW, dH, Position
	for Ctrl in cList
	{
		if (!cInfo.Has(Ctrl))
		{
			P := V1_ControlPos(V1_A_Gui . ":Pos", Ctrl)
			if (P.X != "")
				cInfo[Ctrl] := {X: P.X, Y: P.Y, W: P.W, H: P.H, GuiW: V1_A_GuiWidth, GuiH: V1_A_GuiHeight}
			continue
		}
		I := cInfo[Ctrl], dW := V1_A_GuiWidth - I.GuiW, dH := V1_A_GuiHeight - I.GuiH, Position := ""
		if (InStr(DimSize, "x"))
			Position .= " x" . I.X + dW
		if (InStr(DimSize, "y"))
			Position .= " y" . I.Y + dH
		if (InStr(DimSize, "w"))
			Position .= " w" . Max(0, I.W + dW)
		if (InStr(DimSize, "h"))
			Position .= " h" . Max(0, I.H + dH)
		V1_GuiControl(V1_A_Gui . (InStr(DimSize, "*") ? ":MoveDraw" : ":Move"), Ctrl, Position)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_TTMenuStatic_Mouse() ;The subroutine may consult the following built-in variables: V1_A_Gui, V1_A_GuiControl, V1_A_GuiEvent, and A_EventInfo.
{
	global	;assume-global mode
	local	OutputVarTemp := ""
		,	ThisHotkey := A_ThisHotkey
		,	ChoicePos := 0

	; OutputDebug, % A_ThisFunc . A_Space . "B" . "`n"
	if (!ini_ATEn)
		return
	; OutputDebug, % "ThisHotkey:" . ThisHotkey . "|" . A_Space . "v_InputString:" . A_Tab . v_InputString . "`n"
	MouseGetPos(, , , &OutputVarTemp)			;to store the name (ClassNN) of the control under the mouse cursor
	V1_SendMessage(0x0188, 0, 0, OutputVarTemp)	;retrieve the position of the selected item
	ChoicePos := (V1_ErrorLevel<<32>>32) + 1		;Convert UInt to Int to have -1 if there is no item selected. Convert from 0-based to 1-based, i.e. so that the first item is known as 1, not 0.
	; OutputDebug, % "OutputVarTemp:" . OutputVarTemp . "|" . A_Space . "ChoicePos:" . ChoicePos . "|" . "`n"
	if (InStr(ThisHotkey, "LButton"))
	{
		Critical("On")
		Switch ini_TTCn, false
		{
			Case 1: 
				V1_GuiControl("Choose", IdTT_C1_LB1, ChoicePos)
				OutputVarTemp := V1_GuiControlGet("", IdTT_C1_LB1)
				V1_Gui("TT_C1: Destroy")
			Case 2: 
				V1_GuiControl("Choose", IdTT_C2_LB1, ChoicePos)
				OutputVarTemp := V1_GuiControlGet("", IdTT_C2_LB1)
				V1_Gui("TT_C2: Destroy")
			Case 3: 
				V1_GuiControl("Choose", IdTT_C3_LB1, ChoicePos)
				OutputVarTemp := V1_GuiControlGet("", IdTT_C3_LB1)
				V1_Gui("TT_C3: Destroy")
			Case 4:
				V1_GuiControl("Choose", IdTT_C4_LB1, ChoicePos)
				OutputVarTemp := V1_GuiControlGet("", IdTT_C4_LB1)
				V1_WinActivate("ahk_id" PreviousWindowID)
		}
		; OutputDebug, % "ini_TTCn:" . ini_TTCn . A_Space . "OutputVarTemp:" . OutputVarTemp . "`n"
		F_BackFeed(OutputVarTemp)
		v_InputString := ""
		Critical("Off")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_MouseMenuCombined() ;Handling of mouse events for static menus window; Valid if static triggerstring / hotstring menus GUI is available. "Combined" because it chooses between "MSI" and "MCL".
{
	global	;assume-global mode of operation
	local	OutputVarControl := 0, OutputVarTemp := "", ReplacementString := "", ChoicePos := 0, temp := 0

	; OutputDebug, % A_ThisFunc . "`n"
	if (A_PriorKey = "LButton")
	{
		MouseGetPos(, , , &OutputVarControl)			;to store the name (ClassNN) of the control under the mouse cursor
		V1_SendMessage(0x0188, 0, 0, OutputVarControl)	;retrieve the position of the selected item
		ChoicePos := (V1_ErrorLevel<<32>>32) + 1			;Convert UInt to Int to have -1 if there is no item selected and convert from 0-based to 1-based, i.e. so that the first item is known as 1, not 0.
		V1_GuiControl("Choose", OutputVarControl, ChoicePos)
		OutputVarTemp := V1_GuiControlGet("", OutputVarControl)
		OutputVarTemp := SubStr(OutputVarTemp, 4)
		V1_GuiControl("", IdTT_C4_LB4, c_TextDelimiter)
		V1_WinActivate("ahk_id" PreviousWindowID)
		v_UndoHotstring 	:= OutputVarTemp
	,	ReplacementString 	:= F_ReplaceAHKconstants(OutputVarTemp)
	,	ReplacementString 	:= F_FollowCaseConformity(ReplacementString, v_InputString, v_Options)
	,	ReplacementString 	:= F_ConvertEscapeSequences(ReplacementString)
		F_BeginOutput()
		Switch WhichMenu, false	;this parameter is set wihin F_HMenu_Output and F_HMenu_Output
		{
			Case "SI":	F_SendIsOflag(ReplacementString, Ovar, "SI")
			Case "CLI":	F_ClipboardPaste(ReplacementString, Ovar, v_EndChar)
		}
		F_EndOutput()
		if (ini_MHSEn)
			F_PlayTone(ini_MHSF, ini_MHSD)
		if (InStr(A_ThisHotkey, "?"))
			v_InputString := SubStr(A_ThisHotkey, (InStr(A_ThisHotkey, ":", , 2) + 1)<1 ? (InStr(A_ThisHotkey, ":", , 2) + 1)-1 : (InStr(A_ThisHotkey, ":", , 2) + 1))	;A_ThisHotkey: the most recently executed non-auto-replace hotstring (blank if none).
		temp := F_DetermineGain2(v_InputString, ReplacementString)
		v_CntCumGain += temp, v_LogCounter++	;counted also if the log is switched off
		if (ini_THLog)
			V1_FileAppend(A_Hour . ":" . A_Min . ":" . A_Sec . "|" . v_LogCounter . "|" . "MSI" . "|" . v_InputString . "|" . v_EndChar . "|" . v_Options . "|" . OutputVarTemp . "|" . temp . "|" . v_CntCumGain . "|" . "`n", v_LogFileName)
		v_UndoTriggerstring 	:= v_InputString
	,	v_InputString 			:= ""
	,	F_BlockText(false)
		F_MenuWritten(ReplacementString, WhichMenu = "CLI" ? "MCL" : "MSI")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
