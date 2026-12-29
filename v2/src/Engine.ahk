; -------------------------- SECTION OF HOTKEYS ---------------------------
/*
#If WinExist("ahk_id" TT_C1Hwnd) 		;Triggerstring Tips Composition no. 1: triggestring tips only;
	or WinExist("ahk_id" TT_C2Hwnd) 	;Triggerstring Tips Composition no. 2: triggestring tips + triggers (2 columns)
	or WinExist("ahk_id" TT_C3Hwnd)	;Triggerstring Tips Composition no. 3: triggestring tips + triggers + hotstrings (3 columns)

	^Tab::	;new thread starts here
	+^Tab::
	^Up::
	^Down::
	^Enter::
	^WheelUp::
	^WheelDown::
	^MButton::
	~Control::
		Critical, On
		; OutputDebug, % "1)A_ThisHotkey:" . A_ThisHotKey . "`n"
		SetTimer, TurnOff_Ttt, Off
		F_TTMenu_Keyboard()
		return
		
	~Control UP::
		F_DestroyTriggerstringTips(ini_TTCn)
		Hotstring("Reset")
	return	

	~LButton::			;if LButton is pressed outside of MenuTT then MenuTT is destroyed; but when mouse click is on/in, it runs hotstring as expected → F_TTMenu_Mouse().
		; OutputDebug, % "~LButton" . "`n"
		F_TTMenu_Mouse()	;the priority of g F_TTMenuStatic_Mouse is lower than this "interrupt"
	return

	^?::
		MsgBox, 64, % SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], % TransA["Shortcuts available for active triggerstring tips:"] . "`n`n" 
			. TransA["Keyboard or mouse scrolling"] . ":" . "`n"
			. "Ctrl + Tab" . A_Tab . A_Tab . 		 TransA["down"] . "`n"
			. "Ctrl + ↓" . A_Tab . A_Tab . A_Tab .   TransA["down"] . "`n"
			. "Ctrl + WheelDown" . A_Tab . A_Tab .   TransA["down"] . "`n"
			. "`n"
			. TransA["Keyboard or mouse scrolling"] . ":" . "`n"
			. "Shift + Ctrl + Tab" . A_Tab . A_Tab . TransA["up"] . "`n"
			. "Ctrl + ↑" . A_Tab . A_Tab . A_Tab .   TransA["up"] . "`n"
			. "Ctrl + WheelUp" . A_Tab . A_Tab .     TransA["up"] . "`n"
			. "`n"
			. TransA["Keyboard or mouse selection"] . ":" . "`n"
			. "Ctrl + Enter" . A_Tab . A_Tab .		 TransA["selection"] . "`n"
			. "Ctrl + Left Mouse Button" . A_Tab .	 TransA["selection"] . "`n"
			. "Ctrl + Middle Mouse Button" . A_Tab . TransA["selection"] . "`n"
			. "`n"
			. TransA["Close and interrupt"] . ":" . "`n"
			. "Esc"
	return

#If
*/
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
#HotIf WinExist("ahk_id" HMenuAHKHwnd) or WinExist("ahk_id" HMenuCLIHwnd)	;this part of code will be run after InputHook processed a character; If HMenu is present on the screen

	return
	Esc::HK1_Esc()
	return

	Tab::	;new thread starts here
	+Tab::
	Up::
	Down::
	WheelUp::
	WheelDown::
	MButton::
	1::
	2::
	3::
	4::
	5::
	6::
	7::HK15__7()
	return

	Enter::HK16_Enter()

	~LButton UP::HK17_LButton_UP()				;if LButton is UP; the UP modifier is crucial here
	return

	?::HK18_()						;to display short-hand information about hotkeys active for HMenu
	return
#HotIf
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
#HotIf WinActive("ahk_id" HS3SearchHwnd)
#SuspendExempt true
	;if Enter:: or Del:: is pressed while the ListView has focus, see F_HSLV2
	return
	^f::
	^s::
	F3::HK21_F3()		;To disable all hotstrings definitions within search window.
	return	;end of this thread

	Down::HK22_Down()
	return

	Up::HK23_Up()
	return

	Right::HK24_Right()
	return

	Left::HK25_Left()
	return

	Tab::HK26_Tab()
	return
#SuspendExempt false
#HotIf
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
#HotIf WinActive("ahk_id" HotstringDelay)
	return
	F7::HK27_F7()
	return
#HotIf
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
#HotIf WinActive("ahk_id" HS3GuiHwnd) or WinActive("ahk_id" HS4GuiHwnd) ; the following hotkeys will be active only if Hotstrings windows are active at the moment. 
	return
	F1::HK28_F1()	;new thread starts here
	return

	^F1::HK29_F1() ;new thread starts here
	return

	F2::HK30_F2() ;new thread starts here
	^s::HK31_s()	;new thread starts here
	return

#SuspendExempt true
	^f::
	F3::HK33_F3() ;new thread starts here
#SuspendExempt false
	return

	F4::HK34_F4()	;new thread starts here
	return

	F5::HK35_F5()	;new thread starts here
	return

	F6::HK36_F6()	;new thread starts here
	return

	F7::HK37_F7() ;new thread starts here
	return

	F9::HK38_F9()	;new thread starts here
	return
	
	F10::HK39_F10() ;new thread starts here
	return

	F11::HK40_F11()
	return 

	^+r::HK41_r()	;new thread starts here
	return

	^F6::HK42_F6()	;new thread starts here; only on time of degugging HS3GuiSize will be initiated!
	return
	+^s::HK43_s()
	return

	F12::HK44_F12()
	return
#HotIf
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
#HotIf WinActive("ahk_id" MoveLibsHwnd)
	return
	F8::HK45_F8()
	return
#HotIf
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
#HotIf F_IsItEdit()
	return
	AppsKey::return	;blocks default context menu for Edit fields
#HotIf

;section of build-in hotstrings (system wide!)
:*:hshelp/::										;run web browser and enter Hotstrings application help on Github.
{
global
	F_GuiAboutLink1()
return
}

:*:hsquit/::
:*:hsstop/::
:*:hsexit/::										;exit Hotststrings application
{
global
	F_Exit()
return
}

:*:hstoggle/::										;toggle triggerstring tips
:*:hstrig/::										;toggle triggerstring tips
{
global
	ini_TTTtEn := !ini_TTTtEn, F_ResumeTips()
	V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Triggerstring tips  are now"] . A_Space . (ini_TTTtEn ? TransA["ENABLED"] : TransA["DISABLED"]) . ".")
	if (ini_TTTtEn)
	{
		v_InputString := ""
		F_ResetRecognition()
	}
return
}

:*:hsenable/::
{
global
	F_SuspendTipsAndHotkeys("enable")
return
}

:*:hsdisable/::
{
global
	F_SuspendTipsAndHotkeys("disable")
return
}

:*:hssuspend/::									;toggle suspend hotstrings and triggerstrings
{
global
	F_SuspendTipsAndHotkeys()
return
}

:*:hsrestart/::									;reload into default mode of operation
:*:hsreload/::										;reload into default mode of operation
{
global
	F_ReloadApplication()
return
}
:*:hsstats/::										;show application statistics
{
global
	F_AppStats()
return
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
return
~*LShift::
~*RShift::HK60_RShift()			;Actually "Shifts" work a bit different as some keys like @ or ? are available only after pressing Shift.
return

/*
~*F1::		;pressed any function key destroy triggerstring tips
~*F2::
~*F3::
~*F4::
~*F5::
~*F6::
~*F7::
~*F8::
~*F9::
~*F10::
~*F11::
~*F12::
~*F13::
~*F14::
~*F15::
~*F16::
~*F17::
~*F18::
~*F19::
~*F20::
~*F21::
~*F22::
~*F23::
~*F24::
~*LAlt::		;if commented out, only for debugging reasons
~RAlt::		;no * allowed as it is part of AltGr (LControl & RAlt) and AltGr is used for diacritic letters in many keyboard layouts
~*WheelDown::
~*WheelUp::
~*MButton::
~*RButton::
~*LWin::
~*Down::
~*Up::
~*Left::
~*Right::
~*Home::
~*End::
~*PgUp::
~*PgDn::
~*WheelLeft::
~*WheelRight::
~*LButton::
	; OutputDebug, % "LButton down:" . "`n"
	ToolTip,	;this line is necessary to close tooltips.
	Gui, Tt_HWT: Hide	;Tooltip _ Hotstring Was Triggered
	Gui, Tt_ULH: Hide	;Tooltip _ Undid the Last Hotstring
	F_DestroyTriggerstringTips(ini_TTCn)
	if (!WinExist("ahk_id" HMenuCLIHwnd)) and (!WinExist("ahk_id" HMenuAHKHwnd))
		v_InputString := ""
	; OutputDebug, % "v_InputString after:" . v_InputString . "|" . "`n"
return
*/

~*Insert::	;in particular Shift + Insert, Shift + Del
~*Del::HK62_Del()
return

 ~*Control::HK63_Control()	;whenever any combination with control (e.g. ctrl + v) is applied on time when triggestring is entered AND active triggerstrings are disabled, hotstring recognizer is reset.
return 

~*Esc::HK64_Esc()	;the only difference in comparison to previous section is that Esc also resets hotstring recognizer.
return

/*
~*LButton UP::	;if user switches between windows by mouse clicking and e.g. "Search Hotstring" window was active
	; OutputDebug, % "LButton UP:" . "`n"
	Suspend, Permit	;Suspend, On is set for "Search Hotstrings" window
	if (WinActive("ahk_id" HS3SearchHwnd))
	{
		; OutputDebug, % "A_ThisHotkey:" . A_ThisHotkey . A_Space . "!WinActive(""ahk_id"" HS3GuiHwnd):" . !WinActive("ahk_id" HS3SearchHwnd) . A_Space . "!WinExist(""ahk_id"" HS3SearchHwnd):" . !WinExist("ahk_id" HS3SearchHwnd) . "`n"
		Suspend, On
		; OutputDebug, % "S On" . "`n"
	}	
	else
	{
		Suspend, Off
		; OutputDebug, % "S Off" . "`n"
	}	
return
*/

#SuspendExempt true
~*Enter UP::	;if user switches between windows by keyboard (Alt+Tab or Win+Alt) clicking and e.g. "Search Hotstring" window was active
~*Alt UP::HK66_Alt_UP()	;for hotkeys applicable to switch between operating system windows it is important to add "up" modifier. When windows are switched, switch off suspend for hotkeys and hotstrings.
#SuspendExempt false
return
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
#HotIf WinActive("ahk_id" TT_C4Hwnd)	;Static triggerstring tips (inside separate window). User case scenario: if user decided to switch into static window (makes it active)
	return
	Tab::	
	+Tab::
	1::
	2::
	3::
	4::
	5::
	6::
	7::
	Enter:: 
	Up::
	Down::HK78_Down()
		return
#HotIf
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
#HotIf WinExist("ahk_id" TT_C4Hwnd)	;Static triggerstring tips (inside separate window)
	return
	~Tab::	;There must be "~" as this code will be run even if IdTT_C4_LB4 is empty
	~+Tab::
	~1::
	~2::
	~3::
	~4::
	~5::
	~6::
	~7::
	~Enter::
	~^Enter:: 	;valid only for Triggerstring Menu
	~Up::
	~^Up::		;valid only for Triggerstring Menu
	~Down::
	~^Down::HK93_Down()		;valid only for Triggerstring Menu
	return

	~*Control UP::HK94_Control_UP()
	return

	~Esc::HK95_Esc()	;tilde in order to run function TT_C4GuiEscape
		return
#HotIf
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
#HotIf ActiveControlIsOfClass("Edit")	;https://www.autohotkey.com/docs/commands/_If.htm
	return
	^BS::HK96_BS()
		return
	^Del::HK97_Del()
		return
#HotIf

; ------------------------- SECTION OF FUNCTIONS --------------------------------------------------------------------------------------------------------------------------------------------

F_InternalHot()
{
	global	;assume-global mode of operation
	V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Application hotstrings"] . "." . A_Space . TransA["All of them are `"immediate execute`" (*)"] . "`n" . TransA["and active in whole operating system (any window)"] . ":"										. "`n" . "`n`n" . F_Column("hshelp/", 2) . TransA["run web browser, enter Hotstrings webpage"]					 	. "`n" . F_Column("hsstop/", 2) . TransA["exit Hotstrings application"]				 					. "`n" . F_Column("hsquit/", 2) . TransA["exit Hotstrings application"]				 					. "`n" . F_Column("hsexit/", 2) . TransA["exit Hotstrings application"]				 					. "`n" . F_Column("hstoggle/", 2) . TransA["toggle triggerstrings tips and hotstrings"]						. "`n" . F_Column("hssuspend/", 2) . TransA["suspend triggerstrings tips and hotstrings"]						. "`n" . F_Column("hsdisable/", 2) . TransA["disable triggerstring tips and hotstrings"]						. "`n" . F_Column("hsenable/", 2) . TransA["enable triggerstring tips and hotstrings"]						. "`n" . F_Column("hsrestart/", 2) . TransA["reload Hotstrings application"]									. "`n" . F_Column("hsreload/", 2) . TransA["reload Hotstrings application"]									. "`n" . F_Column("hsstats/", 2) . TransA["show application statistics"]									. "`n" . "`n`n" . TransA["Application hotkeys"] . ":"																		. "`n" . F_Column("Ctrl + Win + H", 2) . TransA["show main application GUI"])
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_IsItEdit()
{
	global	;assume-global mode of operation
	local 	ControlClass := ""

	F_WhichGui()
	ControlClass := V1_GuiControlGet("Focus")
	if (InStr(ControlClass, "Edit", A_StringCaseSense))
		return true
	else
		return false
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_HMenu_Keyboard(SendFun, PressedKey := A_ThisHotkey)
{
	global	;assume-global mode of operation
	local	Temp1 			:= ""
		, 	ShiftTabIsFound 	:= false
		, 	temp 			:= 0
		,	GuiName			:= ""
		,	GuiWinRef			:= 0
	static 	IsCursorPressed 	:= false
		,	IntCnt 			:= 1
	
	; OutputDebug, % A_ThisFunc . A_Space . "B" . "`n"
	switch SendFun, false
	{
		Case "MSI":	
			GuiWinRef := HMenuAHKHwnd
		,	GuiName	:= "HMenuAHK"
		Case "MCL":	
			GuiWinRef := HMenuCLIHwnd
		,	GuiName	:= "HMenuCLI"
	}
	V1_SendMessage(0x0188, 0, 0, "", "ahk_id" . A_Space . Id_LB_HMenu)	;LB_GETCURSEL. Position is read from the menu, because the counter could remember position of the previous menu
	if (IsNumber(V1_ErrorLevel))
		IntCnt := V1_ErrorLevel + 1

	if (InStr(PressedKey, "Up", A_StringCaseSense) or InStr(PressedKey, "+Tab", A_StringCaseSense))	;the same as "up"
	{
		IsCursorPressed := true
,		IntCnt--
		V1_ControlSend("", "{Up}", "ahk_id" . A_Space . GuiWinRef)
		ShiftTabIsFound := true
	}
	if (InStr(PressedKey, "Down", A_StringCaseSense) or InStr(PressedKey, "Tab", A_StringCaseSense)) and (!ShiftTabIsFound)	;the same as "down"
	{
		IsCursorPressed := true
,		IntCnt++
		V1_ControlSend("", "{Down}", "ahk_id" . A_Space . GuiWinRef)
		ShiftTabIsFound := false
	}
	if ((v_MenuMax = 1) and IsCursorPressed)
	{
		IntCnt := 1
		return
	}
	if (IsCursorPressed)
	{
		if (IntCnt > v_MenuMax)
		{
			IntCnt := v_MenuMax
			if (ini_MHSEn)
				V1_SoundBeep(ini_MHSF, ini_MHSD)
		}
		if (IntCnt < 1)
		{
			IntCnt := 1
			if (ini_MHSEn)
				V1_SoundBeep(ini_MHSF, ini_MHSD)
		}
		IsCursorPressed := false
		return
	}		
	if (InStr(PressedKey, "Enter", A_StringCaseSense))
	{
		PressedKey 		:= IntCnt
,		IsCursorPressed 	:= false
,		IntCnt 			:= 1
		V1_Process("Exist", "Hotstrings2.exe")	;This is very dirty trick. As <Enter> is pressed physically for the second instance of Hotstrings application and last character is send back by ShiftFunctions, the second instance of Hotstrings (Hotstrings2) and its library S2_CapitalLetters will detect it as (`n . letter) and trigger corresponding hotkey what in turn will alter last letter into capital letter. So in case there is running second instance of Hotstrings application (Hotstrings2.exe) the {BS} is send back. name is not case sensitive; it must be executable
		if (V1_ErrorLevel) and (!ini_UseManager)	;name of the process is returned in V1_ErrorLevel variable if it is different than 0
		{
			SendLevel(ini_SendLevel)	;send it back to Hotstrings2.exe
			Send("{BS}")
			SendLevel(0)
		}	
	}
	if (!IsNumber(PressedKey)) or (PressedKey > v_MenuMax)	;not a number: MButton
	{
		if (ini_MHSEn)
			V1_SoundBeep(ini_MHSF, ini_MHSD)
		return false ;if function returns false, characters still be invisible
	}
	Temp1 := V1_ControlGet("List", "", "", "ahk_id" . A_Space . GuiWinRef)
	Loop Parse, Temp1, "`n"
	{
		if (A_Index = PressedKey)
		{
			Temp1 := SubStr(A_LoopField, 4)
			break
		}
	}
	; OutputDebug, % "Temp1:" . Temp1 . "`n"
	v_UndoHotstring 	:= Temp1
	Temp1 			:= F_ReplaceAHKconstants(Temp1)
,	Temp1 			:= F_FollowCaseConformity(Temp1, v_InputString, v_Options)
,	Temp1 			:= F_ConvertEscapeSequences(Temp1)
	if (ini_TTCn = 4)
		V1_WinActivate("ahk_id" PreviousWindowID)
	V1_Gui(GuiName . ": Destroy")
	v_InputH.VisibleText 	:= true
	F_BeginOutput()
	Switch SendFun, false
	{
		Case "MSI":	F_SendIsOflag(Temp1, Ovar, "SI")
		Case "MCL":	F_ClipboardPaste(Temp1, Ovar, v_EndChar)
	}
	F_EndOutput()
	if (ini_MHSEn)
		V1_SoundBeep(ini_MHSF, ini_MHSD)
	if (InStr(v_Options, "z", false))	;fundamental change, now "z" parameter metters
		Hotstring("Reset")
	v_InputString := ""
,	temp := F_DetermineGain2(v_InputString, Temp1)
	v_CntCumGain += temp, v_LogCounter++	;counted also if the log is switched off

	if (ini_THLog)
		V1_FileAppend(A_Hour . ":" . A_Min . ":" . A_Sec . "|" . v_LogCounter . "|" . "SI" . "|" . v_InputString . "|" . v_EndChar . "|" . v_Options . "|" . Temp1 . "|" . temp . "|" . v_CntCumGain . "|" . "`n", v_LogFileName)

	F_MenuWritten(Temp1, SendFun)
	return true	; v_InputString will be cleared only if function returns true if function returns false, characters still will be invisible
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
ActiveControlIsOfClass(Class)	;https://www.autohotkey.com/docs/commands/_If.htm
{
	local FocusedControlHwnd := 0
	try	;called on each press of the hotkey, active window may just disappear
	{
		FocusedControlHwnd := ControlGetFocus("A")
		return FocusedControlHwnd and WinGetClass(FocusedControlHwnd) = Class
	}
	return false
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ConvertEscapeSequences2(string)	;This function is called whenever feed back (SendLevel) is applied and then triggerstring is send by SendInput and cannot therefore contain any escape characters.
{
	if (InStr(string, "{", A_StringCaseSense))
		string := StrReplace(string, "{", "{{}}", A_StringCaseSense)
	if (InStr(string, "}", A_StringCaseSense))
		string := StrReplace(string, "}", "{}}", A_StringCaseSense)
	if (InStr(string, "^", A_StringCaseSense))
		string := StrReplace(string, "^", "{^}", A_StringCaseSense)
	if (InStr(string, "!", A_StringCaseSense))
		string := StrReplace(string, "!", "{!}", A_StringCaseSense)
	if (InStr(string, "+", A_StringCaseSense))
		string := StrReplace(string, "+", "{+}", A_StringCaseSense)
	if (InStr(string, "#", A_StringCaseSense))
		string := StrReplace(string, "#", "{#}", A_StringCaseSense)
	return string
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ConvertEscapeSequences(string)	;now from file are read sequences like "`" . "t" which are 2x characters. now we have to convert this pair into single character "`t" = single Tab character. 
{	;theese lines are necessary to handle rear definitions of hotstrings such as those finished with `n, `r etc. https://www.autohotkey.com/docs/misc/EscapeChar.htm
	A_StringCaseSense := true	;necessary as without it ``A is converted to `a and `a is "Go to" or "/BEL".
	string := StrReplace(string, "``n", "`n", A_StringCaseSense) 
,	string := StrReplace(string, "``r", "`r", A_StringCaseSense)
,	string := StrReplace(string, "``b", "`b", A_StringCaseSense)
,	string := StrReplace(string, "``t", "`t", A_StringCaseSense)
,	string := StrReplace(string, "``v", "`v", A_StringCaseSense)
,	string := StrReplace(string, "``a", "`a", A_StringCaseSense)
,	string := StrReplace(string, "``f", "`f", A_StringCaseSense)
,	string := RegExReplace(string, "[[:blank:]].*\K`$", "")	;hottring finished with back-tick (`) prededing by blanks 
,	string := StrReplace(string, "``", "``", A_StringCaseSense)				;it seems to be exception
	A_StringCaseSense := false
	return string
}	;future: https://www.autohotkey.com/boards/viewtopic.php?f=76&t=91953
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CheckBeforeLastChar(InputString) ;check if before last character is EndChar
{
	local TwoLastChar := "", BeforeLast := ""
	TwoLastChar := SubStr(InputString, -2)
,	BeforeLast := SubStr(TwoLastChar, 1, 1)	;two last chars and then first char
	if (InStr(HotstringEndChars, BeforeLast, A_StringCaseSense))
		return true
	else
		return false
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_OneCharPressed(ih, Char)
{	;This function is always run BEFORE the hotstring functions (eg. F_Simple_Output, F_Simple_Output etc.). Therefore v_InputString cannot be cleared by this function. The algorithm: two buffers: v_IS and v_Q. At first triggerstring tips are searched over v_IS. v_IS is longer by one character each time user presses something. When no longer characters are found among v_IS, then v_Q is incremented by one character per loop. Always at the first priority v_Q is searched as the string which could be used to display triggerstring tips.
	global	;assume-global mode of operation
	Critical("On")
	static	FoundTips		:= false
	local	f_EndCharDetected := false	;flag set when EndChar is detected
		,	index := 0, value := ""	;usual set of variables applicable for "for" function
		, 	BeforeLast 	:= ""	;not last, but one before last character
		,	LastChar		:= ""	;last character of input buffer (v_InputString)
		,	TwoLastChar	:= ""	;two last characters of input buffer (v_InputString)

	; OutputDebug, % "1)IS:" . v_InputString . "|" . A_Space 
		; . "QS:" . v_Qinput . "|" . A_Space 
		; . "f_EC:" . f_EndCharDetected . A_Space 
		; . "Char:" . Char . "|" 
		; . "`n"
	if (ini_UseManager) and (o_Manager.IsCollecting)	;pressed at the moment when a hotstring was recognized
	{
		o_Manager.Visible .= Char
		return
	}
	if (ini_UseManager) and (o_Manager.IsEcho(Char))	;the last letter of a hotstring, sent again by ShiftFunctions
		return
	if (WinActive("ahk_id" TT_C4Hwnd)) or (WinExist("ahk_id" HMenuCLIHwnd)) or (WinExist("ahk_id" HMenuAHKHwnd))	;to quickly exit default / higher priority part of script processing next pressed character. just after that part the hotkeys are processed.
		return

	if (v_InputString = "")	;always true after any hotstring
		v_Qinput 	:= ""
	
 	v_InputString .= Char
	if (v_Qinput)
		v_Qinput .= Char
	if (ini_UseManager) and (F_RecognizeHotstring(Char))
	{
		Critical("Off")
		return
	}

	if (StrLen(v_InputString) > 1)
		f_EndCharDetected := F_CheckBeforeLastChar(v_InputString)

	if (f_EndCharDetected) and (!FoundTips)	;exception: TS = "-/" (starts from EndChar). It is necessary to remember (static variable) if in previous step was found any triggerstring tip.
	{
		v_InputString 	:= Char
	,	v_Qinput 		:= ""
	}
	if (f_EndCharDetected) and (FoundTips) and (v_Qinput) ;exception: triggerstring contains double space (e.g. S2_DoubleSpace.csv)
	{
		v_InputString 	:= Char
	,	v_Qinput 		:= ""
	}	

	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
	V1_Gui("Tt_ULH: Hide")	;Undid the last hotstring
	if (ini_TTTtEn)
	{
		if (v_Qinput)
			F_PTTTQ(v_Qinput)
		else
			F_PTTT(v_InputString)	;Variant when new sequence starts from EndChar.

		; OutputDebug, % "IS:" . v_InputString . "|" . A_Space 
		; . "`n"
		F_DestroyTriggerstringTips(ini_TTCn)
		if (a_Tips.Count())	;if tips are available display then
		{
			FoundTips := true
			F_ShowTipsLater()
		}
		else
			FoundTips := false
	}
	; OutputDebug, % A_ThisFunc . A_Space . "E" 
	; . A_Space . "Char:" . Char . "|" 
	; . A_Space . "v_IS:" . v_InputString . "|" 
	; . A_Space . "v_QI:" . v_Qinput . "|" 
	; . A_Space . "FoundTips:" . FoundTips . "|"
	; . A_Space . "f_EC:" . f_EndCharDetected 
	; . "`n"
	Critical("Off")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_InitiateInputHook()	;why InputHook: to process triggerstring tips.
{
	global	;assume-global mode of operation
	v_InputString := "", v_TrigTipsInput := "", v_UndoHotstring := "", v_UndoTriggerstring := ""	;used by output functions: F_HMenu_Output, F_HMenu_Output
,	v_InputH 				:= InputHook("V L0")			
,	v_InputH.MinSendLevel 	:= ini_MinSendLevel			;I1 by default
,	v_InputH.OnChar 		:= F_OneCharPressed
,	v_InputH.OnKeyDown		:= F_OnKeyDown
,	v_InputH.OnKeyUp 		:= F_BackspaceProcessing	;this function is run whenever Backspace key or LShift or RShift is up 
,	v_InputH.OnEnd			:= F_InputHookOnEnd
	v_InputH.KeyOpt("{Backspace}{LShift}{RShift}", "N")				;Backspace is not Char ;N: Notify. Causes the OnKeyDown and OnKeyUp callbacks to be called each time the key is pressed.
	if (ini_UseManager)
		v_InputH.KeyOpt("{All}", "N")	;see F_OnKeyDown
	v_InputH.Start()
	; OutputDebug, % A_ThisFunc . A_Space . "ini_MinSendLevel:" . ini_MinSendLevel . "|" . A_Space . v_InputH.MinSendLevel . "`n"
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_OnKeyDown(ih, VK, SC)	;On Key Down
{
	global		;assume-global mode of operation
	Critical("On")	;This function starts as the first one (prior to "On Character Down"), but unfortunately can be interrupted by it. To prevent it Critical command is applied.
	local 	WhatWasDown := GetKeyName(Format("vk{:x}sc{:x}", VK, SC))
		,	KeyIsDownPhysically := 0
	
	if (ini_UseManager)
	{
		o_Manager.KeyDown(VK)
		F_ManagerKeyDown(WhatWasDown)
		if (WhatWasDown != "Backspace") and (WhatWasDown != "LShift") and (WhatWasDown != "RShift")
		{
			Critical("Off")
			return
		}
	}
	Sleep(1)	;sequence of events: function F_OnKeyDown is run automatically (like interruption), next we need to read-out physical state of key, so some time is necessary (sleep) to set keyboard state before it can be read. Interestingly 1 ms seems to be enough. It looks like any sleep (delay) is required.
	KeyIsDownPhysically := GetKeyState(WhatWasDown, "P")	;it is necessary to recognize if key was pressed physically or logically as 3x scripts run on the same time and ShiftFunctions sends out many Shift key presses.
	; OutputDebug, % A_ThisFunc . A_Space . "B" . "`n"
	; OutputDebug, % A_ThisFunc . A_Space . "WhatWasDown:" . WhatWasDown . A_Space . "KeyIsDownPhysically:" . KeyIsDownPhysically . A_Space .  "B" . "`n"
	if (KeyIsDownPhysically)
		Switch WhatWasDown, false
		{
			Case "LShift":
				f_LShiftDown := true
				F_CheckIf100ms()
			Case "RShift":
				f_RShiftDown := true
				F_CheckIf100ms()
			Default:
				f_LShiftDown := false
			,	f_RShiftDown := false	
		}
	; OutputDebug, % A_ThisFunc . A_Space . "E" . "`n"
	Critical("Off")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_100msTimeout()
{
	global		;assume-global mode of operation

	f_100msRun 	:= false
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CheckIf100ms()	;To check if defined time elapsed for concurrent Shift keys press (LShift + RShift)
{
	global		;assume-global mode of operation

	if (f_100msRun) and (f_LShiftDown) and (f_RShiftDown)
	{
		SetTimer(F_100msTimeout,0)
		f_100msRun := false
	,	f_WasReset := true
	,	f_LShiftDown := false
	,	f_RShiftDown := false	
	}
	else
	{
		SetTimer(F_100msTimeout,-100)	;100 ms once
		f_100msRun 	:= true
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_InputHookOnEnd(ih)	;for debugging purposes
{
	global	;assume-global mode of operation
	local 	KeyName 	:= ih.EndKey, Reason	:= ih.EndReason

	if (ini_THLog)	
		V1_FileAppend(A_Hour . ":" . A_Min . ":" . A_Sec . "|" . v_LogCounter . "|" . "OnEnd" . "|" . KeyName . "|" . "GetKeyName:" 	. "|" . GetKeyName(KeyName) . "|" . "GetKeyVK:" 	. "|" . GetKeyVK(KeyName) . "|" . "GetKeySC:" 	. "|" . GetKeySC(KeyName) . "|" . "EndReason:"	. "|" . Reason . "|" . "`n", v_LogFileName)

	if (Reason = "Max")
		ih.Start()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_BackspaceProcessing(ih, VK, SC)	;this function is run whenever Backspace key or LShift or RShift is up 
{
	global	;assume-global mode of operation
	Critical("On")
	local	WhatWasUp := GetKeyName(Format("vk{:x}sc{:x}", VK, SC))

	; OutputDebug, % "Q:" . v_Qinput . "|" . A_Space . "I:" . v_InputString . "|" . "`n"
	if (f_WasReset)
	{
		F_ResetRecognition()
		v_InputString 	:= ""
	,	f_WasReset 	:= false
		; OutputDebug, % "Double Shift reset" . "`n"
		SoundPlay("*16")	;future: add option to choose behavior (play sound or not, how long to play sound, what sound) and to define time to wait for reset scenario
		return
	}
	if (WhatWasUp = "Backspace") and (v_InputString)
	{
		v_Qinput := SubStr(v_Qinput, 1, -1)
	,	v_InputString := SubStr(v_InputString, 1, -1)
	
		if (ini_TTTtEn) and (v_Qinput)
			F_PTTTQ(v_Qinput)

		if (a_Tips.Count())
		{
			F_ShowTipsLater()
		}
		if (!v_Qinput)	;if v_InputString = "" = empty
		{
			if (ini_TTTtEn) and (v_InputString)
				F_PTTT(v_InputString)

			if (a_Tips.Count())
			{
				F_ShowTipsLater()
			}
			if (!v_InputString)	;if v_InputString = "" = empty
				F_DestroyTriggerstringTips(ini_TTCn)
		}
		Critical("Off")
		return
	}

	if (WhatWasUp = "LShift") 
	{
		f_LShiftDown := false
		; OutputDebug, % "LShift Up" . "`n"
	}	
	if (WhatWasUp = "RShift")
	{
		f_RShiftDown := false
		; OutputDebug, % "RShift Up" . "`n"
	}
	Critical("Off")
	; OutputDebug, % A_ThisFunc . A_Space . GetKeyName(Format("vk{:x}sc{:x}", VK, SC)) . A_Space . "E" . "`n"
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SwitchHotstrings(decision)	;to enable or disable all hotstring definitions
{
	global	;assume global mode
	local key := 0, value := ""

	if (ini_UseManager)	;f_HotstringsSuspended is checked before recognition, so nothing has to be switched
		return
	for key, value in a_EnableDisable
	{
		if (value = "En")
			F_ModifyHDef(a_Triggerstring[key], a_Options[key], a_Hotstring[key], a_OutputFunction[key], decision = "enabled", a_Library[key])
	}	
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_BackFeed(MyInput)
{
	global 	;assume-global mode of operation

	; OutputDebug, % A_ThisFunc . A_Space . "v_InputString:" . v_InputString . "`n"
	if (v_Qinput != "")
		SendInput("{BackSpace" . A_Space . StrLen(v_Qinput) . "}")
	else
		SendInput("{BackSpace" . A_Space . StrLen(v_InputString) . "}")
	Hotstring("Reset")
	MyInput 		:= F_ConvertEscapeSequences(MyInput)
,	MyInput 		:= F_ConvertEscapeSequences2(MyInput)
,	v_InputString 	:= ""
	SendLevel(ini_SendLevel) 	;to backtrigger it must be equal or higher than the MinSendLevel
	SendInput(MyInput)			;If a script other than the one executing SendInput has a low-level keyboard hook installed, SendInput automatically reverts to 
	SendLevel(0)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Sort_a_Triggers(&a_Table, f_SortAlpha, f_SortByLength)
{	;sort now so it's not necessary each time when user gets triggerstring tips; it should speed-up process significantly
	global	;assume-global mode
	local	key := "", value := "", s_SelectedTriggers := ""
	
	f_TipsChanged := true	;see F_TipsIndex()
	if (f_SortByLength)
		a_Table := F_SortArrayByLength(a_Table)

	if (f_SortAlpha)
	{
		;a_SelectedTriggers := F_SortArrayAlphabetically(a_SelectedTriggers)
		for key, value in a_Table	;table to string Conversion
			s_SelectedTriggers .= value . "`n"
		s_SelectedTriggers := Sort(s_SelectedTriggers)
		Loop Parse, s_SelectedTriggers, "`n"	;string to table Conversion
			if (A_LoopField)
				a_Table[A_Index] := A_LoopField
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Undo()	;turning off of * option requires special conditions.
{
	global	;assume-global mode
	local	TriggerOpt := "", HowManyBackSpaces := 0, HowManyBackSpaces2 := 0
			,ThisHotkey := A_ThisHotkey, PriorHotkey := A_PriorHotkey, OrigTriggerstring := "", HowManySpecials := 0
	
	; OutputDebug, % "v_UndoTriggerstring:" . v_UndoTriggerstring . "|" . A_Space . "v_UndoHotstring:" . v_UndoHotstring . "|" . "`n"
	if (v_UndoTriggerstring)
	{	
		if (!(InStr(v_Options, "*", A_StringCaseSense)) and !(InStr(v_Options, "O", A_StringCaseSense)))
			Send("{BackSpace}")
		if (v_UndoHotstring)
		{
			HowManySpecials := F_CountSpecialChar("{left}", &v_UndoHotstring)	;counts special characters and filters them out of v_UndoHotstring
			if (HowManySpecials)
				Send("{right" . A_Space . HowManySpecials . "}")

			HowManySpecials := F_CountSpecialChar("{right}", &v_UndoHotstring)	;counts special characters and filters them out of v_UndoHotstring
			if (HowManySpecials)
				Send("{left" . A_Space . HowManySpecials . "}")

			HowManyBackSpaces += F_CountSpecialChar("{enter}", 	&v_UndoHotstring)	;counts special characters and filters them out of v_UndoHotstring
			 			   +  F_CountSpecialChar("{tab}", 		&v_UndoHotstring)	;counts special characters and filters them out of v_UndoHotstring
						   +  F_CountSpecialChar("{space}", 	&v_UndoHotstring)	;counts special characters and filters them out of v_UndoHotstring

			F_CountSpecialChar("{Shift}", &v_UndoHotstring)	;counts special characters and filters them out of v_UndoHotstring
,			F_CountSpecialChar("{Ctrl}", 	&v_UndoHotstring)	;counts special characters and filters them out of v_UndoHotstring
,			F_CountSpecialChar("{Alt}", 	&v_UndoHotstring)	;counts special characters and filters them out of v_UndoHotstring
,			F_CountSpecialChar("{LWin}", 	&v_UndoHotstring)	;counts special characters and filters them out of v_UndoHotstring
,			F_CountSpecialChar("{RWin}", 	&v_UndoHotstring)	;counts special characters and filters them out of v_UndoHotstring

			if (F_CountSpecialChar("{Up}", 	&v_UndoHotstring))
			or (F_CountSpecialChar("{Down}", 	&v_UndoHotstring))
			or (F_CountSpecialChar("{Home}", 	&v_UndoHotstring))
			or (F_CountSpecialChar("{End}", 	&v_UndoHotstring))
			or (F_CountSpecialChar("{PgUp}", 	&v_UndoHotstring))
			or (F_CountSpecialChar("{PgDown}", &v_UndoHotstring))
			{
				V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Your hotstring definition contain one of the following characters:"] . "`n`n" . TransA["{Up} or {Down} or {Home} or {End} or {PgUp} or {PgDown}"] . "`n`n" . TransA["Last hotstring undo function is currently unsuported for those characters, sorry."])
				return
			}

			if (InStr(v_UndoHotstring, "``r``n", A_StringCaseSense))
			{
				v_UndoHotstring := StrReplace(v_UndoHotstring, "``r``n", "", A_StringCaseSense, &HowManyBackSpaces2)
				HowManyBackSpaces += HowManyBackSpaces2 + 1
			}
			if (InStr(v_UndoHotstring, "``r", A_StringCaseSense))
			{
				v_UndoHotstring := StrReplace(v_UndoHotstring, "``r", "", A_StringCaseSense, &HowManyBackSpaces2)
				HowManyBackSpaces += HowManyBackSpaces2
			}
			if (InStr(v_UndoHotstring, "``n", A_StringCaseSense))
			{
				v_UndoHotstring := StrReplace(v_UndoHotstring, "``n", "", A_StringCaseSense, &HowManyBackSpaces2)
				HowManyBackSpaces += HowManyBackSpaces2
			}
			if (InStr(v_UndoHotstring, "``b", A_StringCaseSense))
			{
				v_UndoHotstring := StrReplace(v_UndoHotstring, "``b", "", A_StringCaseSense, &HowManyBackSpaces2)
				HowManyBackSpaces -= HowManyBackSpaces2
			}

			if (InStr(v_UndoHotstring, "``v", A_StringCaseSense))
				v_UndoHotstring := StrReplace(v_UndoHotstring, "``v", "", A_StringCaseSense)

			if (InStr(v_UndoHotstring, "``a", A_StringCaseSense))
				v_UndoHotstring := StrReplace(v_UndoHotstring, "``a", "", A_StringCaseSense)
			
			if (InStr(v_UndoHotstring, "``f", A_StringCaseSense))
				v_UndoHotstring := StrReplace(v_UndoHotstring, "``f", "", A_StringCaseSense)

			if (InStr(v_UndoHotstring, "``t", A_StringCaseSense))
			{
				v_UndoHotstring := StrReplace(v_UndoHotstring, "``t", "", A_StringCaseSense, &HowManyBackSpaces2)
				HowManyBackSpaces += HowManyBackSpaces2
			}
			if (v_SendFun != "MCL") and (v_SendFun != "CL") and (v_SendFun != "SR")
			{
				v_UndoHotstring 	:= F_ReplaceAHKconstants(v_UndoHotstring)
			,	v_UndoHotstring 	:= F_PrepareUndo(v_UndoHotstring)
			,	v_UndoHotstring 	:= RegExReplace(v_UndoHotstring, "{U+.*}", " ")
			}
			HowManyBackSpaces 	+= StrLenUnicode(v_UndoHotstring)
			Send("{BackSpace " . HowManyBackSpaces . "}")
			Loop Parse, v_UndoTriggerstring
				Switch A_LoopField, false
				{
					Case "^", "+", "!", "#", "{", "}":	Send("{Raw}" A_LoopField)
					Case "l":						if isLower(A_LoopField)	; This is dirty trick to block Win + l behavior. Nothing else worked. `Switch` is not case sensitive, but if I turn on / off case sentitiveness temporarily it didn't work either. Hotkeys using the "reg" method are incapable of distinguishing physical and artificial input, so are not affected by SendLevel. However, hotkeys above level 0 always use the keyboard or mouse hook.
													Send("{U+006C}")	; small latin letter 'l'
												else if isUpper(A_LoopField)
													Send("{U+004C}") ; capital latin letter 'L'
					Default:						Send(A_LoopField)
				}
		}
		v_UndoTriggerstring := ""
		if (ini_UseManager)
			o_Sequences.Reset()
		F_UndoSignalling()
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_UndoSignalling()
{
	global	;assume-global mode
	if (ini_UHTtEn)
	{
		V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered	;Tooltip: Basic hotstring was triggered
		if (ini_UHTP = 1)	;Undo Hotstring Tooltip Position
		{
			if (V1_Caret("X") and V1_Caret("Y"))
			{
				V1_Gui("Tt_ULH: Show", "x" . V1_Caret("X") + 20 . A_Space . "y" . V1_Caret("Y") - 20 . A_Space . "NoActivate")	;Undid the last hotstring
				if (ini_UHTD > 0)
					SetTimer(TurnOff_UHE,"-" . ini_UHTD,60) ;Priority = 60 to avoid conflicts with other threads 
			}
			else
			{
				MouseGetPos(&v_MouseX, &v_MouseY)
				V1_Gui("Tt_ULH: Show", "x" . v_MouseX + 20 . A_Space . "y" . v_MouseY - 20 . A_Space . "NoActivate")	;Undid the last hotstring
				if (ini_UHTD > 0)
					SetTimer(TurnOff_UHE,"-" . ini_UHTD,60) ;Priority = 60 to avoid conflicts with other threads 
			}
		}
		if (ini_UHTP = 2)
		{
			MouseGetPos(&v_MouseX, &v_MouseY)
			V1_Gui("Tt_ULH: Show", "x" . v_MouseX + 20 . A_Space . "y" . v_MouseY - 20 . A_Space . "NoActivate")	;Undid the last hotstring
			if (ini_UHTD > 0)
				SetTimer(TurnOff_UHE,"-" . ini_UHTD,60) ;Priority = 60 to avoid conflicts with other threads 
		}
	}
	
	if (ini_UHSEn)	;Basic Hotstring % TransA["Sound Enable"]
		V1_SoundBeep(ini_UHSF, ini_UHSD)
}

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
StrLenUnicode(data) ;https://www.autohotkey.com/boards/viewtopic.php?t=22036
{
	RegExReplace(data, "s).", "", &i)
	return i
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EventSigOrdHotstring()
{
	global	;assume-global mode of operation
	local 	v_MouseX := 0, v_MouseY := 0

	if (ini_OHTtEn)	;Ordinary Hostring Tooltip Enable
	{
		if (ini_OHTP = 1)
		{
			if (V1_Caret("X") and V1_Caret("Y"))
			{
				V1_Gui("Tt_HWT: Show", "x" . V1_Caret("X") + 20 . A_Space . "y" . V1_Caret("Y") - 20 . A_Space . "NoActivate")	;Tooltip _ Hotstring Was Triggered
				if (ini_OHTD > 0)
					SetTimer(TurnOff_OHE,"-" . ini_OHTD,40) ;Priority = 40 to avoid conflicts with other threads 
			}
			else
			{
				MouseGetPos(&v_MouseX, &v_MouseY)
				V1_Gui("Tt_HWT: Show", "x" . v_MouseX + 20 . A_Space . "y" . v_MouseY - 20 . A_Space . "NoActivate")	;Tooltip _ Hotstring Was Triggered
				if (ini_OHTD > 0)
					SetTimer(TurnOff_OHE,"-" . ini_OHTD,40) ;Priority = 40 to avoid conflicts with other threads 
			}
		}
		if (ini_OHTP = 2)
		{
			MouseGetPos(&v_MouseX, &v_MouseY)
			V1_Gui("Tt_HWT: Show", "x" . v_MouseX + 20 . A_Space . "y" . v_MouseY - 20 . A_Space . "NoActivate")	;Tooltip _ Hotstring Was Triggered
			if (ini_OHTD > 0)
				SetTimer(TurnOff_OHE,"-" . ini_OHTD,40) ;Priority = 40 to avoid conflicts with other threads 
		}
	}
	
	if (ini_OHSEn)	;Basic Hotstring Sound Enable
		V1_SoundBeep(ini_OHSF, ini_OHSD)
	; OutputDebug, % A_ThisFunc . A_Space . "E" . "`n"
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_PTTT(string)	; Function_ Prepare Triggerstring Tips Tables
{
	global	;assume-global mode of operation
	local	InStrLen	:= StrLen(string)

	if (InStrLen < ini_TASAC)	;TASAC = TipsAreShownAfterNoOfCharacters
		return
	if (F_CollectTips(string, F_TipsIndex(string)))
		return
	if (InStrLen > 1) and (F_CheckBeforeLastChar(string))	;nothing was found and before the last character there is EndChar: begin again from the last character
		F_PTTT(v_InputString := SubStr(string, -1))
	else if (InStrLen > 1)	;maybe the rest of string is a triggerstring with the option ? (inside word)
		F_PTTTQ(v_Qinput := SubStr(string, 2))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_PTTTQ(string) ;Function_ Prepare Triggerstring Tips Tables Question mark (related to ? option)
{
	global	;assume-global mode of operation

	if (StrLen(string) >= ini_TASAC)	;TASAC = TipsAreShownAfterNoOfCharacters
		F_CollectTips(string, F_TipsIndex(string, true))
	if (a_Tips.Length)
		return
	if (StrLen(string) > 1)
		F_PTTTQ(v_Qinput := SubStr(string, 2))	;all but first
	else
		v_Qinput := ""
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CollectTips(string, a_List)	;fills in tables of tips with definitions which begin with string; returns their number
{
	global	a_Tips, a_TipsOpt, a_TipsEnDis, a_TipsHS
	local	Item := "", Part := [], Length := StrLen(string)

	a_Tips 		:= []	;triggerstrings
,	a_TipsOpt		:= []	;options
,	a_TipsEnDis	:= []
,	a_TipsHS		:= []	;HS = Hotstrings
	for Item in a_List
		if (InStr(SubStr(Item, 1, Length), string))	;This comparison cannot be case sensitive.
		{
			Part := StrSplit(Item, c_TextDelimiter, , 4)
		,	a_Tips.Push(Part[1]), a_TipsOpt.Push(Part[2]), a_TipsEnDis.Push(Part[3]), a_TipsHS.Push(Part[4])
			if (a_Tips.Length = ini_MNTT)	; MNTT = Maximum Number of Triggerstring Tips
				break
		}
	return a_Tips.Length
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_TipsIndex(string, OnlyInside := false)	;definitions which begin with the first character of string, so it is not necessary to look through all of them after each key
{
	global	a_Combined, f_TipsChanged
	static	All := Map(), Inside := Map(), Count := -1, Empty := []	;Inside: only with the option ?
	local	Item := "", Key := ""

	if (f_TipsChanged) or (Count != a_Combined.Length)
	{
		All := Map(), Inside := Map(), Count := a_Combined.Length, f_TipsChanged := false
		for Item in a_Combined
		{
			Key := StrLower(SubStr(Item, 1, 1))
			if (!All.Has(Key))
				All[Key] := [], Inside[Key] := []
			All[Key].Push(Item)
			if (RegExMatch(Item, "^[^" c_TextDelimiter "]*" c_TextDelimiter "[^" c_TextDelimiter "]*\?"))
				Inside[Key].Push(Item)
		}
	}
	Key := StrLower(SubStr(string, 1, 1))
	if (!All.Has(Key))
		return Empty
	return OnlyInside ? Inside[Key] : All[Key]
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShowTipsLater()	;Creation of the window takes time in which the next characters and hotstrings have to wait, so at quick typing it is created only after a short break. F_DestroyTriggerstringTips cancels it.
{
	SetTimer(F_ShowTipsNow, -30)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShowTipsNow()
{
	global	;assume-global mode of operation
	Critical("On")	;the next character destroys this window, so it has to be complete before
	if (a_Tips.Length)
	{
		F_ShowTriggerstringTips2(a_Tips, a_TipsOpt, a_TipsEnDis, a_TipsHS, ini_TTCn)
		if (ini_TTTD > 0)
			SetTimer(TurnOff_Ttt, -ini_TTTD)
	}
	Critical("Off")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_PictureShow(PHotstring, Oflag, SendFun, *)
{
	global	;v_PictureMenu := ""
	local	CurLength := 0, MaxLength := 0, WhichIndex := 0
		, 	a_AllTexts := [TransA["Open picture in MSPaint and copy to Clipboard"], TransA["Copy picture to Clipboard"], TransA["Copy picture path to Clipboard"]]
		,	index := 1
		,	GCSize_X := 0, GCSize_Y := 0, GCSize_W := 0, GCSize_H := 0, GCSize_ := 0
		,	Margin := 8	;pixels
		,	ThisHotkey := F_ThisHotkey(), EndChar := F_LastEndChar()
		,	SingleKey := ""
		,	WhatWasPressed := ""
		,	OutputVarPID := 0
		,	pToken := "", pBitmap := ""

	v_InputH.VisibleText 	:= false
,	v_UndoHotstring		:= PHotstring	;important for F_Undo	
,	v_Options 			:= F_DetermineOptions(Triggerstring := SubStr(ThisHotkey, (InStr(ThisHotkey, ":", true, 2, 1) + 1)<1 ? (InStr(ThisHotkey, ":", true, 2, 1) + 1)-1 : (InStr(ThisHotkey, ":", true, 2, 1) + 1)))
,	v_EndChar 			:= F_DetermineEndChar(ThisHotkey, v_Options, EndChar)
	if (InStr(v_Options, "?", A_StringCaseSense))
		v_InputString := ProcessQuestionMark(v_Options, ThisHotkey, v_InputString, v_EndChar)
	v_UndoTriggerstring 	:= F_CheckNonAlpha(ThisHotkey)		;important for F_Undo
,	v_SendFun				:= SendFun			;important for F_Undo
		
	F_DestroyTriggerstringTips(ini_TTCn)
	if (ini_MHSEn)		;Second beep will be produced on purpose by main loop 
		V1_SoundBeep(ini_MHSF, ini_MHSD)

	V1_Gui("HMenuP: New", "+AlwaysOnTop -Caption +ToolWindow +HwndHMenuPHwnd")
	V1_Gui("HMenuP: Margin", "0", "0")
	if (ini_HMBgrCol = "custom")
		V1_Gui("HMenuP: Color", "", ini_HMBgrColCus)
	else
		V1_Gui("HMenuP: Color", "", ini_HMBgrCol)
	if (ini_HMTyFaceCol = "custom")	
		V1_Gui("HMenuP: Font", "s" . ini_HMTySize . A_Space . "c" . ini_HMTyFaceColCus, ini_HMTyFaceFont)
	else
		V1_Gui("HMenuP: Font", "s" . ini_HMTySize . A_Space . "c" . ini_HMTyFaceCol, ini_HMTyFaceFont)

	for index, _ in a_AllTexts
	{
		CurLength := StrLen(a_AllTexts[index]) + 3 ;3 = "1. ", so digit character, dot and a space.
		if (CurLength > MaxLength) 
		{
			MaxLength := CurLength
		,	WhichIndex := index
		}	
	}

	V1_Gui("HMenuP: Add", "Text", "HwndDummyTextHwnd", a_AllTexts[WhichIndex])
	V1_GuiControl("HMenuP: Hide", DummyTextHwnd)
	V1_P := V1_ControlPos("HMenuP: Pos", DummyTextHwnd), GCSize_X := V1_P.X, GCSize_Y := V1_P.Y, GCSize_W := V1_P.W, GCSize_H := V1_P.H
	V1_Gui("HMenuP: Add", "Listbox", "x0 y0" . A_Space . "r" . a_AllTexts.Length . A_Space . "w" . GCSize_W + Margin . A_Space . "Hwnd" . "Id_LB_HMenuP", "1." . A_Space . TransA["Open picture in MSPaint and copy to Clipboard"] . "|" . "2." . A_Space . TransA["Copy picture to Clipboard"] . "|" . "3." . A_Space . TransA["Copy picture path to Clipboard"])
	; future: add mouse handling of user's choice
	; Func_HMenu_Mouse := func("F_HMenu_Mouse").bind(SendFun)
	; GuiControl +g, % Id_LB_HMenuP, % Func_HMenu_Mouse

	a_MCSIMenuPos := F_WhereDisplayMenu(ini_MHMP)
	F_FlipMenu(a_MCSIMenuPos[1], a_MCSIMenuPos[2], "HMenuP")
	V1_GuiControl("Choose", Id_LB_HMenuP, "1")

	Ovar := Oflag, v_LogCounter++

	Loop
	{	
		if (V1_ErrorLevel = "NewInput")	;when user used mouse to make a choice from menu
			break
		SingleKey := V1_Input("L1 E", "123{Esc}") ;future: restore additional keyboard keys choice: Input, SingleKey, L1 E, {Tab}{Up}{Down}123{Enter}{Esc}
		if (SingleKey) and (ini_MHSEn)	;Sound is produced each time user presses other key than EndKey. Assumption: it will help to focus user's attention to on screen menu.
			V1_SoundBeep(ini_MHSF, ini_MHSD)

		if (InStr(V1_ErrorLevel, "EndKey:", A_StringCaseSense))
		{
			WhatWasPressed := SubStr(V1_ErrorLevel, 8)	;8 = EndKey: + 1
			; OutputDebug, % "Terminated by EndKey:" . WhatWasPressed . "|" . "`n"	
			if (WhatWasPressed = "Escape")
			{
				V1_Gui("HMenuP: Destroy")
				Send("{Raw}" v_InputString)	;SendRaw in order to correctly produce escape sequences from v_InputString ({}^!+#)
				v_InputString 			:= ""
			,	v_InputH.VisibleText 	:= true
				break
			}

			if (WhatWasPressed  = "1")	;TransA["Open picture in MSPaint and copy to Clipboard"]
			{
				V1_Run("MSPaint.exe" . A_Space . PHotstring, "", "Max UseErrorLevel"), OutputVarPID := V1_Pid
				if (V1_ErrorLevel = "ERROR")
					V1_MsgBox(c_MB_I_Error, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["error"], TransA["MSPaint.exe (Paint application) wasn't found or couldn't be run."])
				ErrorLevel := !WinWaitActive("ahk_pid" . A_Space . OutputVarPID)

				; pToken := Gdip_Startup()	;all Gdip_ functions come from Gdip_ library based on Gdip standard library version 1.96 by Marius Șucan; https://github.com/marius-sucan/AHK-GDIp-Library-Compilation/blob/master/ahk-v1-1/Gdip_All.ahk
				; Gdip_SetBitmapToClipboard(pBitmap := Gdip_CreateBitmapFromFile(PHotstring))
				; Gdip_DisposeImage(pBitmap)
				; Gdip_Shutdown(pToken)
				; Gui, HMenuP: Destroy
				v_InputH.VisibleText 	:= true
				break
			}	

			if (WhatWasPressed  = "2")	;TransA["Copy picture to Clipboard"]
			{
				; pToken := Gdip_Startup()	;all Gdip_ functions come from Gdip_ library based on Gdip standard library version 1.96 by Marius Șucan; https://github.com/marius-sucan/AHK-GDIp-Library-Compilation/blob/master/ahk-v1-1/Gdip_All.ahk
				; Gdip_SetBitmapToClipboard(pBitmap := Gdip_CreateBitmapFromFile(PHotstring))
				; Gdip_DisposeImage(pBitmap)
				; Gdip_Shutdown(pToken)
				; Gui, HMenuP: Destroy
				; Gui, HMenuP: Destroy
				v_InputH.VisibleText 	:= true
				break
			}	

			if (WhatWasPressed  = "3")	;TransA["Copy picture path to Clipboard"]
			{
				A_Clipboard := PHotstring
				V1_Gui("HMenuP: Destroy")
				v_InputH.VisibleText 	:= true
				break
			}	
		}
	}
	; OutputDebug, % A_ThisFunc . A_Space . "end" . A_Space . "v_InputString:" . v_InputString . "|" . "`n"
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_RunApplication(PHotstring, Oflag, SendFun, *)
{
	global	;assume-global mode of operation
	V1_Run(PHotstring, "", "Max UseErrorLevel")
	v_LogCounter++
	if (V1_ErrorLevel = "ERROR")
		V1_MsgBox(c_MB_I_Error, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["error"], F_Text("The following application was not found or could not be run") . ":" . "`n`n" . PHotstring)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ModifyHDef(Triggerstring, Options, HotstringText, OutFun, DefOnOff, Library)
{
	global	;assume-global mode of operation
	local	Oflag := false
		,	HC2SubstOpt := ""	;hotstring (definition) C2 substitute options (string); variable to keep that user wants to set up C2 option for order of letters; actually what is set for HotstringText function is "" option instead of "C2" option

	HotIf()	;definitions are valid in all windows. Thread of a hotkey limited to a window (F9, F10) passes its limit to Hotstring(): existing definitions would not be found.
	if (ini_UseManager)	;own recognition, AutoHotkey does not know this definition
	{
		o_Sequences.List[F_SequenceOf(Library)].Set(RegExReplace(Options, "[^\x21-\x7E]"), F_ConvertEscapeSequences(Triggerstring), OutFun, HotstringText, DefOnOff ? true : false)
		return
	}
	DefOnOff := DefOnOff and !f_HotstringsSuspended	;F10
	if (InStr(Options, "O", A_StringCaseSense))
		Oflag := true
	else
		Oflag := false

	if (InStr(Options, "C2", A_StringCaseSense))	;actually "C2" isn't allowed / existing argument of "Hotstring" function can understand so just before this function is called the "NewOptions" string is checked if there is "C2" available. If it does, "C2" is replaced with "".
		HC2SubstOpt := StrReplace(Options, "C2", "", A_StringCaseSense)
	else
		HC2SubstOpt := Options
	HC2SubstOpt := RegExReplace(HC2SubstOpt, "[^\x21-\x7E]")	;invisible characters, e.g. U+200D copied together with text, are an error in AutoHotkey 2


	if (OutFun = "SI") or (OutFun = "SE") or (OutFun = "SP") or (OutFun = "SR") or (OutFun = "CL") or (OutFun = "S1") or (OutFun = "S2")
	{
		Try
			Hotstring(":" . HC2SubstOpt . ":" . F_ConvertEscapeSequences(Triggerstring), F_SimpleOutput.bind(HotstringText, Oflag, OutFun), DefOnOff)
		Catch
			V1_MsgBox("16", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Error"], TransA["Something went wrong on time of processint d(t, o, h)"] . "`n`n" . "Hotstring(:" . Options . ":" . Triggerstring . "," . A_Space . "func(`"SimpleOutput`").bind(" . HotstringText . "," . A_Space . Oflag . "," . A_Space . OutFun . ")," . A_Space . DefOnOff . ")" . "`n`n" . TransA["Library name:"] . A_Tab . Library)
	}
	if (OutFun = "MSI") or (OutFun = "MCL")
	{
		Try
			Hotstring(":" . HC2SubstOpt . ":" . F_ConvertEscapeSequences(Triggerstring), F_HMenu_Output.bind(HotstringText, Oflag, OutFun), DefOnOff)
		Catch
			V1_MsgBox("16", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Error"], TransA["Something went wrong on time of processint d(t, o, h)"] . "`n`n" . "Hotstring(:" . Options . ":" . Triggerstring . "," . A_Space . "func(`"F_HMenu_Output`").bind(" . HotstringText . "," . A_Space . true . A_Space . OutFun . ")," . A_Space . DefOnOff . ")" . "`n`n" . TransA["Library name:"] . A_Tab . Library)
	}
	if (OutFun = "P")
	{
		Try
			Hotstring(":" . HC2SubstOpt . ":" . F_ConvertEscapeSequences(Triggerstring), F_PictureShow.bind(HotstringText, Oflag, OutFun), DefOnOff)
		Catch
			V1_MsgBox("16", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Error"], TransA["Something went wrong on time of processint d(t, o, h)"] . "`n`n" . "Hotstring(:" . Options . ":" . Triggerstring . "," . A_Space . "func(`"F_PictureShow`").bind(" . HotstringText . "," . A_Space . true . A_Space . OutFun . ")," . A_Space . DefOnOff . ")" . "`n`n" . TransA["Library name:"] . A_Tab . Library)
	}
	if (OutFun = "R")
	{
		Try
			Hotstring(":" . HC2SubstOpt . ":" . F_ConvertEscapeSequences(Triggerstring), F_RunApplication.bind(HotstringText, Oflag, OutFun), DefOnOff)
		Catch
			V1_MsgBox("16", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Error"], TransA["Something went wrong on time of processint d(t, o, h)"] . "`n`n" . "Hotstring(:" . Options . ":" . Triggerstring . "," . A_Space . "func(`"F_RunApplication`").bind(" . HotstringText . "," . A_Space . true . A_Space . OutFun . ")," . A_Space . DefOnOff . ")" . "`n`n" . TransA["Library name:"] . A_Tab . Library)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CountUnicodeChars(&String)
{
	HowManyCharacters := 0, Result := 0
	if (RegExMatch(String, "i)\{U\+[[:xdigit:]]{4,6}}") = 0)
		return 0
	else
	{
		String := RegExReplace(String, "i)\{U\+[[:xdigit:]]{4,6}}", Replacement := "", &HowManyCharacters := "")
		return HowManyCharacters
	}
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_CountTrigConstants(&String)
{
	HowManyCharacters := 0, Result := 0
	if (InStr(String, "``n", A_StringCaseSense))
	{
		String := StrReplace(String, "``n", "", A_StringCaseSense, &HowManyCharacters)
,		Result += HowManyCharacters			
,		HowManyCharacters := 0
	}
	if (InStr(String, "``t", A_StringCaseSense))
	{
		String := StrReplace(String, "``t", "", A_StringCaseSense, &HowManyCharacters)
,		Result += HowManyCharacters			
,		HowManyCharacters := 0
	}
	return Result
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_CountAHKconstants(&String)
{
	HowManyCharacters := 0, Result := 0

	if (InStr(String, "``r``n", A_StringCaseSense))
	{
		String := StrReplace(String, "``r``n", "", A_StringCaseSense, &HowManyCharacters)
,		Result += HowManyCharacters
,		HowManyCharacters := 0
	}
	if (InStr(String, "``r", A_StringCaseSense))
	{
		String := StrReplace(String, "``r", "", A_StringCaseSense, &HowManyCharacters)
,		Result += HowManyCharacters			
,		HowManyCharacters := 0
	}
	if (InStr(String, "``n", A_StringCaseSense))
	{
		String := StrReplace(String, "``n", "", A_StringCaseSense, &HowManyCharacters)
,		Result += HowManyCharacters			
,		HowManyCharacters := 0
	}
	if (InStr(String, "``b", A_StringCaseSense))
	{
		String := StrReplace(String, "``b", "", A_StringCaseSense, &HowManyCharacters)
,		Result += HowManyCharacters			
,		HowManyCharacters := 0
	}
	if (InStr(String, "``t", A_StringCaseSense))
	{
		String := StrReplace(String, "``t", "", A_StringCaseSense, &HowManyCharacters)
,		Result += HowManyCharacters			
,		HowManyCharacters := 0
	}
	if (InStr(String, "A_YYYY", A_StringCaseSense))
	{
		String := StrReplace(String, "A_YYYY", "", A_StringCaseSense)
,		HowManyCharacters := StrLen(A_YYYY)
,		Result += HowManyCharacters
,		HowManyCharacters := 0
	}
	if (InStr(String, "A_MMMM", A_StringCaseSense))
	{
		String := StrReplace(String, "A_MMMM", "", A_StringCaseSense)
,		HowManyCharacters := StrLen(A_MMMM)
,		Result += HowManyCharacters
,		HowManyCharacters := 0
	}
	if (InStr(String, "A_MMM", A_StringCaseSense))
	{
		String := StrReplace(String, "A_MMM", "", A_StringCaseSense)
,		HowManyCharacters := StrLen(A_MMM)		
,		Result += HowManyCharacters
,		HowManyCharacters := 0
	}
	if (InStr(String, "A_MM", A_StringCaseSense))
	{
		String := StrReplace(String, "A_MM", "", A_StringCaseSense)
,		HowManyCharacters := StrLen(A_MM)		
,		Result += HowManyCharacters
,		HowManyCharacters := 0
	}
	if (InStr(String, "A_DDDD", A_StringCaseSense))
	{
		String := StrReplace(String, "A_DDDD", "", A_StringCaseSense)
,		HowManyCharacters := StrLen(A_DDDD)		
,		Result += HowManyCharacters
,		HowManyCharacters := 0
	}
	if (InStr(String, "A_DDD", A_StringCaseSense))
	{
		String := StrReplace(String, "A_DDD", "", A_StringCaseSense)
,		HowManyCharacters := StrLen(A_DDD)		
,		Result += HowManyCharacters
,		HowManyCharacters := 0
	}
	if (InStr(String, "A_DD", A_StringCaseSense))
	{
		String := StrReplace(String, "A_DD", "", A_StringCaseSense)
,		HowManyCharacters := StrLen(A_DD)		
,		Result += HowManyCharacters
,		HowManyCharacters := 0
	}
	if (InStr(String, "A_WDay", A_StringCaseSense))
	{
		String := StrReplace(String, "A_WDay", "", A_StringCaseSense)
,		HowManyCharacters := StrLen(A_WDay)		
,		Result += HowManyCharacters
,		HowManyCharacters := 0
	}
	if (InStr(String, "A_YDay", A_StringCaseSense))
	{
		String := StrReplace(String, "A_YDay", "", A_StringCaseSense)
,		HowManyCharacters := StrLen(A_YDay)		
,		Result += HowManyCharacters
,		HowManyCharacters := 0
	}
	if (InStr(String, "A_YWeek", A_StringCaseSense))
	{
		String := StrReplace(String, "A_YWeek", "", A_StringCaseSense)
,		HowManyCharacters := StrLen(A_YWeek)		
,		Result += HowManyCharacters
,		HowManyCharacters := 0
	}
	if (InStr(String, "A_Hour", A_StringCaseSense))
	{
		String := StrReplace(String, "A_Hour", "", A_StringCaseSense)
,		HowManyCharacters := StrLen(A_Hour)		
,		Result += HowManyCharacters
,		HowManyCharacters := 0
	}
	if (InStr(String, "A_Min", A_StringCaseSense))
	{
		String := StrReplace(String, "A_Min", "", A_StringCaseSense)
,		HowManyCharacters := StrLen(A_Min)		
,		Result += HowManyCharacters
,		HowManyCharacters := 0
	}
	if (InStr(String, "A_Sec", A_StringCaseSense))
	{
		String := StrReplace(String, "A_Sec", "", A_StringCaseSense)
,		HowManyCharacters := StrLen(A_Sec)		
,		Result += HowManyCharacters
,		HowManyCharacters := 0
	}
	if (InStr(String, "A_MSec", A_StringCaseSense))
	{
		String := StrReplace(String, "A_MSec", "", A_StringCaseSense)
,		HowManyCharacters := StrLen(A_MSec)		
,		Result += HowManyCharacters
,		HowManyCharacters := 0
	}
	if (InStr(String, "A_Now", A_StringCaseSense))
	{
		String := StrReplace(String, "A_Now", "", A_StringCaseSense)
,		HowManyCharacters := StrLen(A_Now)		
,		Result += HowManyCharacters
,		HowManyCharacters := 0
	}
	if (InStr(String, "A_NowUTC", A_StringCaseSense))
	{
		String := StrReplace(String, "A_NowUTC", "", A_StringCaseSense)
,		HowManyCharacters := StrLen(A_NowUTC)		
,		Result += HowManyCharacters
,		HowManyCharacters := 0
	}
	if (InStr(String, "A_TickCount", A_StringCaseSense))
	{
		String := StrReplace(String, "A_TickCount", "", A_StringCaseSense)
,		HowManyCharacters := StrLen(A_TickCount)		
,		Result += HowManyCharacters
	}
	return Result
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_CountSpecialChar(ToFilter, &Haystack)	;counts special characters and filters them out of Haystack
{
	temp			:= SubStr(ToFilter, 1, -1)
,	NeedleRegEx1	:= temp . "}" . "|" . temp . "[[:blank:]]+\d+}" . "|" . temp . "[[:blank:]]+down}" . "|" . temp . "[[:blank:]]+up}"
,	NeedleRegEx2	:= temp . "}" . "|" . temp . "[[:blank:]]+down}" . "|" . temp . "[[:blank:]]+up}"
,	RERCount		:= 0
, 	ToFilterCnt	:= 0
, 	OutputVar   	:= 0

	if (!InStr(Haystack, ToFilter, false)) and (!RegExMatch(Haystack, "i)" . NeedleRegEx1))
		return 0

	if (RegExMatch(Haystack, "i)" . temp . "[[:blank:]]+\K\d+", &OutputVar))	;filter out such sequences as {Shift 5}
	{
		ToFilterCnt += (OutputVar&&OutputVar[0])
,		Haystack := RegExReplace(Haystack, "i)" . temp . "[[:blank:]]+\d+}", "")
	}
	Haystack := RegExReplace(Haystack, "i)" . NeedleRegEx2, "", &RERCount)		;filter out such sequences as "{Sift up}"
	return ToFilterCnt += RERCount
}
; ------------------------------------------------------------------------------------------------------------------------------------

; =================================================================================
; Function: AutoXYWH
;   Move and resize control automatically when GUI resizes.
; Parameters:
;   DimSize - Can be one or more of x/y/w/h  optional followed by a fraction
;             add a '*' to DimSize to 'MoveDraw' the controls rather then just 'Move', this is recommended for Groupboxes
;   cList   - variadic list of ControlIDs
;             ControlID can be a control HWND, associated variable name, ClassNN or displayed text.
;             The later (displayed text) is possible but not recommend since not very reliable 
; Examples:
;   AutoXYWH("xy", "Btn1", "Btn2")
;   AutoXYWH("w0.5 h 0.75", hEdit, "displayed text", "vLabel", "Button1")
;   AutoXYWH("*w0.5 h 0.75", hGroupbox1, "GrbChoices")
; ---------------------------------------------------------------------------------
; Version: 2015-5-29 / Added 'reset' option (by tmplinshi)
;          2014-7-03 / toralf
;          2014-1-2  / tmplinshi
; requires AHK version : 1.1.13.01+
; =================================================================================
F_ReplaceAHKconstants(String)
{
	String := StrReplace(String, "A_YYYY", A_YYYY, A_StringCaseSense)
,	String := StrReplace(String, "A_Year", A_Year, A_StringCaseSense)
,	String := StrReplace(String, "A_MMMM", A_MMMM, A_StringCaseSense)
,	String := StrReplace(String, "A_MMM", A_MMM, A_StringCaseSense)
,	String := StrReplace(String, "A_MM", A_MM, A_StringCaseSense)
,	String := StrReplace(String, "A_Mon", A_Mon, A_StringCaseSense)
,	String := StrReplace(String, "A_DDDD", A_DDDD, A_StringCaseSense)
,	String := StrReplace(String, "A_DDD", A_DDD, A_StringCaseSense)
,	String := StrReplace(String, "A_DD", A_DD, A_StringCaseSense)
,	String := StrReplace(String, "A_MDay", A_MDay, A_StringCaseSense)
,	String := StrReplace(String, "A_WDay", A_WDay, A_StringCaseSense)
,	String := StrReplace(String, "A_YDay", A_YDay, A_StringCaseSense)
,	String := StrReplace(String, "A_YWeek", A_YWeek, A_StringCaseSense)
,	String := StrReplace(String, "A_Hour", A_Hour, A_StringCaseSense)
,	String := StrReplace(String, "A_Min", A_Min, A_StringCaseSense)
,	String := StrReplace(String, "A_Sec", A_Sec, A_StringCaseSense)
,	String := StrReplace(String, "A_MSec", A_MSec, A_StringCaseSense)
,	String := StrReplace(String, "A_Now", A_Now, A_StringCaseSense)
,	String := StrReplace(String, "A_NowUTC", A_NowUTC, A_StringCaseSense)
,	String := StrReplace(String, "A_TickCount", A_TickCount, A_StringCaseSense)
	return String
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_PrepareUndo(string)
{	;this function replaces from hotstring definition all characters which aren't necessary to undo last hotstring
	string := RegExReplace(string, "Ui)({Backspace.*})|({BS.*})")
	if (InStr(string, "{!}", A_StringCaseSense)) or (InStr(string, "{^}", A_StringCaseSense)) or (InStr(string, "{+}", A_StringCaseSense)) or (InStr(string, "{#}", A_StringCaseSense)) or (InStr(string, "{{}", A_StringCaseSense)) or (InStr(string, "{}}", A_StringCaseSense))
		string := RegExReplace(string, "U)({)|(})")
	return string
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_HMenu_Mouse(SendFun, *) ; Handling of mouse events for F_HMenu_Output;The subroutine may consult the following built-in variables: V1_A_Gui, V1_A_GuiControl, V1_A_GuiEvent, and A_EventInfo.
{	
	global	;assume-global mode of operation
	Critical("On")
	local	OutputVarTemp 		:= ""
		, 	ReplacementString 	:= ""
		, 	ChoicePos 		:= 0
		, 	temp 			:= 0
		, 	ThisHotkey 		:= A_ThisHotkey
		,	OutputVarControl 	:= 0		; OutputVarControl: to store the name (ClassNN) of the control under the mouse cursor.
		,	OutputVarWin 		:= ""	;The name of the output variable in which to store the unique ID number of the window under the mouse cursor. If the window cannot be determined, this variable will be made blank.

	; OutputDebug, % A_ThisFunc . A_Space . "B" . A_Space . "ThisHotkey:" . ThisHotkey . "`n"
	if (InStr(ThisHotkey, "LButton", A_StringCaseSense))
	{
		MouseGetPos(, , &OutputVarWin, &OutputVarControl)
		if (InStr(OutputVarControl, "Button", A_StringCaseSense))
			return
		V1_SendMessage(0x0188, 0, 0, OutputVarControl, "ahk_id" . OutputVarWin)	;retrieve the position of the selected item; https://www.autohotkey.com/docs/v1/lib/ControlGet.htm
		ChoicePos := (V1_ErrorLevel<<32>>32) + 1			;Convert UInt to Int to have -1 if there is no item selected and convert from 0-based to 1-based, i.e. so that the first item is known as 1, not 0.
		OutputVarTemp := V1_GuiControlGet("", Id_LB_HMenu)
		OutputVarTemp := SubStr(OutputVarTemp, 4)
		V1_Gui("HMenuAHK: Destroy")
		V1_Gui("HMenuCLI: Destroy")
		v_UndoHotstring 		:= OutputVarTemp
	,	OutputVarTemp 			:= F_ReplaceAHKconstants(OutputVarTemp)
	,	OutputVarTemp 			:= F_FollowCaseConformity(OutputVarTemp, v_InputString, v_Options)
	,	OutputVarTemp 			:= F_ConvertEscapeSequences(OutputVarTemp)
	,	v_InputH.VisibleText 	:= true
		F_BeginOutput()
		Switch SendFun, false
		{
			Case "MSI":	F_SendIsOflag(OutputVarTemp, Ovar, "SI")
			Case "MCL":	F_ClipboardPaste(OutputVarTemp, Ovar, v_EndChar)
		}
		F_EndOutput()

		if (ini_MHSEn)
			V1_SoundBeep(ini_MHSF, ini_MHSD)
		if (InStr(ThisHotkey, "?", A_StringCaseSense))
			v_InputString := SubStr(ThisHotkey, (InStr(ThisHotkey, ":", A_StringCaseSense, 2) + 1)<1 ? (InStr(ThisHotkey, ":", A_StringCaseSense, 2) + 1)-1 : (InStr(ThisHotkey, ":", A_StringCaseSense, 2) + 1))	;A_ThisHotkey: the most recently executed non-auto-replace hotstring (blank if none).
		temp := F_DetermineGain2(v_InputString, OutputVarTemp)
		v_CntCumGain += temp, v_LogCounter++	;counted also if the log is switched off
		if (ini_THLog)
			V1_FileAppend(A_Hour . ":" . A_Min . ":" . A_Sec . "|" . v_LogCounter . "|" . "MSI" . "|" . v_InputString . "|" . v_EndChar . "|" . v_Options . "|" . OutputVarTemp . "|" . temp . "|" . v_CntCumGain . "|" . "`n", v_LogFileName)
		v_UndoTriggerstring 	:= v_InputString
	,	v_InputString 			:= ""
		F_MenuWritten(OutputVarTemp, SendFun)
	}
	; OutputDebug, % A_ThisFunc . A_Space . "E" . A_Space . "V1_ErrorLevel:" . V1_ErrorLevel . "|" . "`n"
	Critical("Off")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CheckNonAlpha(ThisHotkey)	;if v_InputString contains non-alpha characters, then they should be removed from v_UndoTriggerstring
{
	global	;assume-global mode
	local	DefTriggStr	:= "" 	;triggerstring from definition
		,	DefTriggLen	:= 0		;length of triggerstring from definition

	DefTriggStr			:= SubStr(ThisHotkey, (InStr(ThisHotkey, ":", false, 1, 2) + 1)<1 ? (InStr(ThisHotkey, ":", false, 1, 2) + 1)-1 : (InStr(ThisHotkey, ":", false, 1, 2) + 1))	;extract all characters after the second ":"
,	DefTriggLen			:= StrLen(DefTriggStr)
	if (F_LastEndChar())
		v_InputString		:= SubStr(v_InputString, 1, -1)	;omit the last character
	if (StrLen(v_InputString) > DefTriggLen)
		v_InputString		:= SubStr(v_InputString, (-DefTriggLen + 1)<1 ? (-DefTriggLen + 1)-1 : (-DefTriggLen + 1))
	
	return v_InputString
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_HMenu_Output(ReplacementString, Oflag, SendFun, *)
{
	global	;assume-global mode
	Critical("On")	;This line is necessary to protect against two concurretnt Hotstrings listboxes on the screen: HMenu and triggerstring tips. Without this line the F_OneCharPressed interrupts this function.
	local	a_MCSIMenuPos 	:= []
		, 	ThisHotkey 	:= F_ThisHotkey()
		, 	EndChar 		:= F_LastEndChar()
		,	SingleKey 	:= ""
		,	WhatWasPressed := ""
		,	f_Shift 		:= false
		,	GuiName 		:= ""
		,	WindowRef		:= ""
	
	; OutputDebug, % A_ThisFunc . A_Space . "v_InputString:" . v_InputString . "|" . "`n"
	v_InputH.VisibleText 	:= false
,	v_UndoHotstring		:= ReplacementString	;important for F_Undo	
,	v_Options 			:= F_DetermineOptions(Triggerstring := SubStr(ThisHotkey, (InStr(ThisHotkey, ":", true, 2, 1) + 1)<1 ? (InStr(ThisHotkey, ":", true, 2, 1) + 1)-1 : (InStr(ThisHotkey, ":", true, 2, 1) + 1)))
,	v_EndChar 			:= F_DetermineEndChar(ThisHotkey, v_Options, EndChar)
	if (InStr(v_Options, "?", A_StringCaseSense))
		v_InputString := ProcessQuestionMark(v_Options, ThisHotkey, v_InputString, v_EndChar)
	v_UndoTriggerstring 	:= F_CheckNonAlpha(ThisHotkey)		;important for F_Undo
,	v_SendFun				:= SendFun			;important for F_Undo
,	v_MenuMax				:= 0	;global variable used in F_HMenuAHK

	F_DestroyTriggerstringTips(ini_TTCn)
	if (ini_MHSEn)		;Second beep will be produced on purpose by main loop 
		V1_SoundBeep(ini_MHSF, ini_MHSD)
	Loop Parse, ReplacementString, c_MHDelimiter	;determine amount of rows for Listbox
		v_MenuMax := A_Index
	
	if (ini_TTCn != 4)	;if not static window, draw small simple GUI
	{
		Switch SendFun, false
		{
			Case "MSI": GuiName := "HMenuAHK"	;HMenuAHKHwnd
			Case "MCL": GuiName := "HMenuCLI"	;HMenuCLIHwnd
		}
		WindowRef := GuiName . "Hwnd"

		V1_Gui(GuiName . ": New", "+AlwaysOnTop -Caption +ToolWindow" . A_Space . "+Hwnd" . WindowRef . A_Space . "+Delimiter" . c_MHDelimiter)	;This trick changes delimiter for GuiControl,, ListBox from default "|" to that one
		V1_Gui(GuiName . ": Margin", "0", "0")
		if (ini_HMBgrCol = "custom")
			V1_Gui(GuiName . ": Color", "", ini_HMBgrColCus)
		else
			V1_Gui(GuiName . ": Color", "", ini_HMBgrCol)
		if (ini_HMTyFaceCol = "custom")	
			V1_Gui(GuiName . ": Font", "s" . ini_HMTySize . A_Space . "c" . ini_HMTyFaceColCus, ini_HMTyFaceFont)
		else
			V1_Gui(GuiName . ": Font", "s" . ini_HMTySize . A_Space . "c" . ini_HMTyFaceCol, ini_HMTyFaceFont)

		V1_Gui(GuiName . ": Add", "Listbox", "x0 y0 w250" . A_Space . "HwndId_LB_HMenu" . A_Space . "r" . v_MenuMax)
		Func_HMenu_Mouse := F_HMenu_Mouse.bind(SendFun)
		V1_GuiControl("+g", Id_LB_HMenu, Func_HMenu_Mouse)
		Loop Parse, ReplacementString, c_MHDelimiter	;second parse of the same variable, this time in order to fill in the Listbox
			V1_GuiControl("", Id_LB_HMenu, A_Index . ". " . A_LoopField . c_MHDelimiter)
		
		a_MCSIMenuPos := F_WhereDisplayMenu(ini_MHMP)
		F_FlipMenu(a_MCSIMenuPos[1], a_MCSIMenuPos[2], GuiName) ;here is hidden Gui, Show
		V1_GuiControl("Choose", Id_LB_HMenu, "1")
	}
	else	;(ini_TTCn = 4) static window
	{
		; OutputDebug, % "PreviousWindowID1:" . A_Tab . PreviousWindowID . "`n"
		Loop Parse, ReplacementString, c_MHDelimiter	;second parse of the same variable, this time in order to fill in the Listbox
			V1_GuiControl("", IdTT_C4_LB4, A_Index . ". " . A_LoopField . c_TextDelimiter)
		V1_GuiControl("Choose", IdTT_C4_LB4, "1")
		V1_Gui("TT_C4: Flash")	;future: flashing (blinking) in a loop until user do not take action
		WhichMenu := "SI"	;this setting will be used within F_MouseMenuCombined() to handle mouse event
	}
	Ovar := Oflag
	; OutputDebug, % A_ThisFunc . A_Space . "end" . A_Space . "v_InputString:" . v_InputString . "|" . "`n"
	Critical("Off")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_DetermineOptions(Triggerstring)	;
{
	global	a_Triggerstring, a_Options
	static	Known := V1_Assoc()	;position found the last time; it is checked, because definitions could be added or deleted
	local	key := Known[Triggerstring], index := 0, value := ""

	if (key = "") or (a_Triggerstring[key] != Triggerstring)
	{
		key := ""
		for index, value in a_Triggerstring
			if (value = Triggerstring)
			{
				key := index
				break
			}
		if (key = "")
			return ""
		Known[Triggerstring] := key
	}
	return a_Options[key]
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_IsShiftFunctions()	;list of processes is checked not more often than every 5 s, because it is needed for each hotstring
{
	static	Time := -10000, Answer := 0
	if (A_TickCount - Time > 5000)
		Answer := ProcessExist(c_ShiftFunctions . ".exe"), Time := A_TickCount
	return Answer
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_DetermineEndChar(ThisHotkey, v_Options, EndChar)
{
	if (InStr(v_Options, "*", A_StringCaseSense))
		return SubStr(ThisHotkey, -1) ;extracts the last character; This form is important to run correctly F_Undo 
	else
		return EndChar
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
ProcessQuestionMark(v_Options, ThisHotkey, v_InputString, v_EndChar)
{ ;https://www.autohotkey.com/docs/commands/Hotstring.htm: When a hotstring is first created -- either by the Hotstring function or a double-colon label in the script -- its trigger string and sequence of option characters becomes the permanent name of that hotstring as reflected by A_ThisHotkey. This name does not change even if the Hotstring function later accesses the hotstring with different option characters. Therefore it is imperative to store otpions in a separate variable / array.
	local	WhatPartTriggered := "", LengthToBeCut := 0, ShorterInputString := ""

	if (!InStr(v_Options, "*", A_StringCaseSense))
		v_InputString	:= SubStr(v_InputString, 1, -1)
	WhatPartTriggered 	:= SubStr(ThisHotkey, (InStr(ThisHotkey, ":", A_StringCaseSense, 2) + 1)<1 ? (InStr(ThisHotkey, ":", A_StringCaseSense, 2) + 1)-1 : (InStr(ThisHotkey, ":", A_StringCaseSense, 2) + 1))	
,	LengthToBeCut 		:= StrLen(WhatPartTriggered)
,	ShorterInputString	:= SubStr(v_InputString, (-LengthToBeCut + 1)<1 ? (-LengthToBeCut + 1)-1 : (-LengthToBeCut + 1))
	return ShorterInputString
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_RWinEndChar()
{
	global	;assume-global mode of operation

	if (f_EndChar)
	{
		Send("{BS}")
		f_EndChar := false
	,	v_Options := "*"	;Backspacing after RWin works the same as if immediate option "*" was applied. The F_Undo function then do not send extra Backspace.
	}	
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EndCharToSend()	;EndChar is sent again, because AutoHotkey erased it together with the triggerstring. With option B0 nothing was erased, so it is still on the screen.
{
	global	v_Options
	return InStr(v_Options, "B0") ? "" : F_LastEndChar()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SendIsOflag(OutputString, Oflag, SendFun)	;F_HMenu_Output() -> F_SendIsOflag; F_HMenu_Mouse -> F_SendIsOflag; F_SimpleOutput -> F_SendIsOflag
{
	global	;assume-global mode of operation
	local	LastChar 	:= ""
		, 	IsLCalpha := false
		, 	IsLowerCase 	:= false
		,	ini_OutSF := 2	;Output for ShiftFunctions, used to be 2
		,	EndChar := F_EndCharToSend()

	if (OutputString = "") and (Oflag or EndChar = "")	;exception, e.g. option B0 and empty hotstring
		return

	SetKeyDelay(-1, -1)	;Delay = -1, PressDuration = -1, -1: no delay at all; this can be necessary if SendInput is reduced to SendEvent (in case low level input hook is active in another script)
	Switch SendFun, false
	{
		Case "SI":	;SendInput
			; OutputDebug, % "A_SendLevel:" . A_Tab . A_SendLevel . "`n"
			; OutputDebug, % "SendInput:" . OutputString . "|" . A_Space . "A_EndChar:" . EndChar . "|" . "`n"
			if (Oflag = false)
			{
				if (EndChar)
				{
					SendInput(OutputString)
					Send("{Raw}" EndChar)		;Some of the EndChars require escaping (e.g. {}! etc.). Therefore it is better to send out EndChar in SendRaw mode.
				}
				else	;immediate definitions (*) option:
				{
					if (F_IsShiftFunctions())	;detects if ShiftFunctions.exe exists. Answer to this question is available in V1_ErrorLevel. If it exists, send out the last character with SendLevel high enough to get to ShiftFunctions. Caveat: also second instance of Hotstrings will get it.
					{
						LastChar 		:= SubStr(OutputString, -1)		;only last character is copied
						if (ini_UseManager) and (isAlpha(LastChar))
							o_Manager.ExpectEcho(LastChar)
						if isAlpha(LastChar)
							IsLCalpha := true
						if (IsLCalpha)
						{
							if isLower(LastChar)
								IsLowerCase := true
							if (IsLowerCase)
							{
								OutputString 	:= SubStr(OutputString, 1, -1)	;all but last characters are copied back to OutputString
								; OutputDebug, % "A_SendLevel:" . A_SendLevel . "|" . A_Space . "LastChar:" . LastChar . "|" . A_Space . "OutputString:" . OutputString . "|" . "`n"
								SendInput(OutputString)
								SendLevel(ini_OutSF)	;only for ShiftFunctions for which InputLevel MinSendLevel used to be set to 2.
								OutputDebug("A_SendLevel:" . A_SendLevel . "|" . A_Space . "LastChar:" . LastChar . "|" . A_Space . "OutputString:" . OutputString . "|" . "`n")
								SendInput(LastChar)	;only last character of definition is send with different level of SendLevel; thanks to that ShiftFunctions can alter it into diacritics.
								SendLevel(0)
							}
							else
							{	
								OutputString 	:= SubStr(OutputString, 1, -1)	;all but last characters are copied back to OutputString
								OutputDebug("A_SendLevel:" . A_SendLevel . "|" . A_Space . "LastChar:" . LastChar . "|" . A_Space . "OutputString:" . OutputString . "|" . "`n")
								SendInput(OutputString)
								SendLevel(ini_OutSF)	;only for ShiftFunctions for which InputLevel MinSendLevel used to be set to 2.
								Switch LastChar, false				
								{
									Case "A":	Send("{U+0041}")	;A
									Case "B":	Send("{U+0042}")	;B
									Case "C":	Send("{U+0043}")	;C
									Case "D":	Send("{U+0044}")	;D
									Case "E":	Send("{U+0045}")	;E
									Case "F":	Send("{U+0046}")	;F
									Case "G":	Send("{U+0047}")	;G
									Case "H":	Send("{U+0048}")	;H
									Case "I":	Send("{U+0049}")	;I
									Case "J":	Send("{U+004a}")	;J
									Case "K":	Send("{U+004b}")	;K
									Case "L":	Send("{U+004c}")	;L
									Case "M":	Send("{U+004d}")	;M
									Case "N":	Send("{U+004e}")	;N
									Case "O":	Send("{U+004f}")	;O
									Case "P":	Send("{U+0050}")	;P
									Case "Q":	Send("{U+0051}")	;Q
									Case "R":	Send("{U+0052}")	;R
									Case "S":	Send("{U+0053}")	;S
									Case "T":	Send("{U+0054}")	;T
									Case "U":	Send("{U+0055}")	;U
									Case "V":	Send("{U+0056}")	;V
									Case "W":	Send("{U+0057}")	;W
									Case "X":	Send("{U+0058}")	;X
									Case "Y":	Send("{U+0059}")	;Y
									Case "Z":	Send("{U+005a}")	;Z
								}
								SendLevel(0)
							}
						}
						else
							SendInput(OutputString)
					}
					else
						SendInput(OutputString)
				}
				if (ini_RWin_EndChar)
					F_RWinEndChar()
				; OutputDebug, % "Finished SendInput" . "`n"
			}
			else
				SendInput(OutputString)
		Case "SE":	;SendEvent
			if (Oflag = false)
			{
				SendEvent(OutputString)
				if (EndChar)
					Send("{Raw}" EndChar)		;Some of the EndChars require escaping (e.g. {}! etc.). Therefore it is better to send out EndChar in SendRaw mode.
				if (ini_RWin_EndChar)
					F_RWinEndChar()
			}
			else
				SendEvent(OutputString)
		Case "SP":	;SendPlay does not trigger hotkeys or hotstrings
			if (Oflag = false)
			{
				SendPlay(OutputString . EndChar)	;It seems that for SendPlay EndChars do not require escaping
				if (ini_RWin_EndChar)
					F_RWinEndChar()
			}
			else
				SendPlay(OutputString)
		Case "SR":	;SendRaw
			if (Oflag = false)
			{
				Send("{Raw}" OutputString . EndChar)
				if (ini_RWin_EndChar)
					F_RWinEndChar()
			}	
			else
				Send("{Raw}" OutputString)
		Case "CL":
			; OutputDebug, % "OutputString:" . OutputString . "|" . A_Space . "Oflag:" . Oflag . "|" . A_Space . "v_EndChar:" . v_EndChar . "|" . "`n"
			F_ClipboardPaste(OutputString, Oflag, v_EndChar)
		Case "S1":
			FirstPart			:= SubStr(OutputString, 1, -1) ;omits last character
			SecondPart		:= SubStr(OutputString, -1)	 ;extracts the last character
			; OutputDebug, % "First part:" . FirstPart . A_Space . "Second part:" . SecondPart . "|" . "`n"
			if (Oflag = false)
			{
				SendInput(FirstPart)
				if (EndChar)
					Send("{Raw}" EndChar)		;Some of the EndChars require escaping (e.g. {}! etc.). Therefore it is better to send out EndChar in SendRaw mode.
			}
			else
				SendInput(FirstPart)
			Hotstring("Reset")
			SendLevel(F_OutputLevel())
			if (Oflag = false)
			{
				SendInput(SecondPart)
				if (EndChar)
					Send("{Raw}" EndChar)		;Some of the EndChars require escaping (e.g. {}! etc.). Therefore it is better to send out EndChar in SendRaw mode.
				if (ini_RWin_EndChar)
					F_RWinEndChar()
			}
			else
				SendInput(SecondPart)
			SendLevel(0)
		Case "S2":
			; OutputDebug, % "ini_SendLevel:" . A_Space . ini_SendLevel . "`n"
			SendLevel(ini_SendLevel)
			if (OutputString = "{NumLock}") or (OutputString = "{ScrollLock}") or (OutputString = "{CapsLock}")
				Switch OutputString, false
				{
					Case "{NumLock}":
						Send("{NumLock}")
     					SendLevel(0)
						return
					Case "{ScrollLock}":
						Send("{ScrollLock}")
						SendLevel(0)
						return
					Case "{CapsLock}":
						SetStoreCapsLockMode(false)	;it doesn't work on all keyboards!
						Send("{CapsLock}")
						SendLevel(0)
						return
				}
			SendLevel(F_OutputLevel())
			if (Oflag = false)
			{
				SendInput(OutputString)
				if (EndChar)
					Send("{Raw}" EndChar)		;Some of the EndChars require escaping (e.g. {}! etc.). Therefore it is better to send out EndChar in SendRaw mode.
				if (ini_RWin_EndChar)
					F_RWinEndChar()
			}
			else
				SendInput(OutputString)
			SendLevel(0)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SimpleOutput(ReplacementString, Oflag, SendFun, *)	;the last parameter: name of the hotstring, added by AutoHotkey 2
{
	global	;assume-global mode of operation
	Critical("On")
	local	ThisHotkey 	:= F_ThisHotkey() 
		,	EndChar 		:= F_LastEndChar() 
		,	temp 		:= 0
		,	LastChar 		:= SubStr(ReplacementString, -1)
		,	TheRest 		:= ""
		,	BeforeTheLast 	:= ""

	; OutputDebug, % A_ThisFunc . A_Space . "ReplacementString:" . ReplacementString . "|" . "SendFun:" . SendFun . "|" . "`n"
	F_DestroyTriggerstringTips(ini_TTCn)
	v_UndoHotstring	:= ReplacementString	;important for F_Undo
,	v_SendFun			:= SendFun			;important for F_Undo
,	v_Options 		:= F_DetermineOptions(Triggerstring := SubStr(ThisHotkey, (InStr(ThisHotkey, ":", true, 2, 1) + 1)<1 ? (InStr(ThisHotkey, ":", true, 2, 1) + 1)-1 : (InStr(ThisHotkey, ":", true, 2, 1) + 1)))
,	v_EndChar 		:= F_DetermineEndChar(ThisHotkey, v_Options, EndChar)
	if (InStr(v_Options, "?", A_StringCaseSense))
		v_InputString := ProcessQuestionMark(v_Options, ThisHotkey, v_InputString, v_EndChar)
	
	v_UndoTriggerstring := F_CheckNonAlpha(ThisHotkey)
,	ReplacementString 	:= F_ReplaceAHKconstants(ReplacementString)
	; OutputDebug, % "F_ReplaceAHKconstants" . A_Space . "ReplacementString:" . ReplacementString . "|" . "`n"
,	ReplacementString 	:= F_FollowCaseConformity(ReplacementString, v_InputString, v_Options)
	; OutputDebug, % "F_FollowCaseConformity" . A_Space . "ReplacementString:" . ReplacementString . "|" . "`n"
,	ReplacementString 	:= F_ConvertEscapeSequences(ReplacementString)
	; OutputDebug, % "F_ConvertEscapeSequences" . A_Space . "ReplacementString:" . ReplacementString . "|" . "`n"
	if (LastChar = "``")	;if the last char is backtick (which must be escaped in that case, so "``"), then check if character just before backtick is space or tab. If it is, output the string.
	{
		TheRest := SubStr(ReplacementString, 1, -1)	;all characters, but the last one
	,	BeforeTheLast := SubStr(TheRest, -1)
		if (BeforeTheLast = A_Space) or (BeforeTheLast = A_Tab)
			ReplacementString := SubStr(ReplacementString, 1, StrLen(ReplacementString) - 1)	;without last character
	}
	if (LastChar = A_Space) or (LastChar = A_Tab)	;if the last char of the hotstring is tab or space, cut it down until this is another character and then output it
	{
		Loop
		{
			ReplacementString := SubStr(ReplacementString, 1, StrLen(ReplacementString) - 1)
		,	LastChar := SubStr(ReplacementString, -1)
			if (LastChar != A_Space) and (LastChar != A_Tab)
				break
		}	
	}	
	
	; OutputDebug, % A_ThisFunc . A_Space . "SendFun:" . SendFun . "|" . "`n"
	v_Written := ReplacementString
	F_BeginOutput()	;Stop InputHook to prevent capturing the sent replacement text
	F_SendIsOflag(ReplacementString, Oflag, SendFun)
	F_EndOutput()	;Restart InputHook
	F_EventSigOrdHotstring()
	temp := F_DetermineGain2(v_InputString, ReplacementString)
	v_CntCumGain += temp, v_LogCounter++	;counted also if the log is switched off
	; OutputDebug, % A_ThisFunc . A_Space . "ThisHotkey:" . ThisHotkey . A_Space . "v_EndChar:" . v_EndChar . "`n"
	if (ini_THLog)
		V1_FileAppend(A_Hour . ":" . A_Min . ":" . A_Sec . "|" . v_LogCounter . "|" . "SI" . "|" . v_InputString . "|" . v_EndChar . "|" . v_Options . "|" . ReplacementString . "|" . temp . "|" . v_CntCumGain . "|" . "`n", v_LogFileName)
	v_InputString 		:= ""
	; OutputDebug, % "v_Options:" . v_Options . "|" . "`n"
	if (InStr(v_Options, "z", false))	;fundamental change, now "z" parameter metters
		Hotstring("Reset")
	Critical("Off")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_DetermineGain2(Triggerstring, Hotstring)
{
	CntUpper := 0, LenHots := 0, LenTrig := 0
	Loop Parse, Triggerstring
	{
		if isUpper(A_LoopField)
			CntUpper++
	}
	LenTrig += StrLen(Triggerstring) + CntUpper
,	CntUpper := 0
	LenHots 	:= 	F_CountSpecialChar("{Enter}", 	&Hotstring)
			+ 	F_CountSpecialChar("{Left}", 		&Hotstring)
			+ 	F_CountSpecialChar("{Right}", 	&Hotstring)
			+ 	F_CountSpecialChar("{Up}", 		&Hotstring)
			+	F_CountSpecialChar("{Down}", 		&Hotstring)
			+	F_CountSpecialChar("{Backspace}", 	&Hotstring)
			+	F_CountSpecialChar("{BS}",	 	&Hotstring)
			+	F_CountSpecialChar("{Shift}", 	&Hotstring)
			+	F_CountSpecialChar("{Ctrl}", 		&Hotstring)
			+	F_CountSpecialChar("{Alt}", 		&Hotstring)
			+	F_CountSpecialChar("{LWin}", 		&Hotstring)
			+	F_CountSpecialChar("{RWin}", 		&Hotstring)
			+	F_CountSpecialChar("{+}", 		&Hotstring)
			+	F_CountSpecialChar("{!}", 		&Hotstring)
			+	F_CountSpecialChar("{{}", 		&Hotstring)
			+	F_CountSpecialChar("{}}", 		&Hotstring)
			+	F_CountSpecialChar("{Space}", 	&Hotstring)
			+	F_CountSpecialChar("{Tab}", 		&Hotstring)
			+	F_CountSpecialChar("{Home}", 		&Hotstring)
			+	F_CountSpecialChar("{End}", 		&Hotstring)
			+	F_CountSpecialChar("{PgUp}", 		&Hotstring)
			+	F_CountSpecialChar("{PgDn}", 		&Hotstring)
			+	F_CountAHKconstants(&Hotstring)
			+	F_CountUnicodeChars(&Hotstring)

	Loop Parse, Hotstring
	{
		if isUpper(A_LoopField)
			CntUpper++
	}
	LenHots += StrLen(Hotstring) + CntUpper
     return LenHots - LenTrig
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_FollowCaseConformity(ReplacementString, InputString, Options)
{
	global	;assume-global mode
	local vFirstLetter1 := "", vFirstLetter2 := "", NewReplacementString := "", vRestOfLetters := "", fRestOfLettersCap := false, fFirstLetterCap := false, key := "", value := "", ThisHotkey := ""
	
	if (!InStr(Options, "C", A_StringCaseSense)) and (!InStr(Options, "C1", A_StringCaseSense)) and (!InStr(Options, "C2", A_StringCaseSense))	;v_Options is global variable, which value comes from F_DeterminePartStrings
	{
		vFirstLetter1 		:= SubStr(InputString, 1, 1)	;it must be v_InputString, because A_ThisHotkey do not preserve letter size!
	,	vRestOfLetters 	:= SubStr(InputString, 2)		;it must be v_InputString, because A_ThisHotkey do not preserve letter size!
		if isUpper(vFirstLetter1)
			fFirstLetterCap 	:= true
		if (RegExMatch(InputString, "^[[:punct:][:digit:][:upper:][:space:]]*$"))
			fRestOfLettersCap 	:= true

		if (fFirstLetterCap and fRestOfLettersCap)
		{
			NewReplacementString := StrUpper(ReplacementString)
			NewReplacementString := StrReplace(NewReplacementString, "``N", "``n", A_StringCaseSense)	;if hotstring contains special combination "`n" it is initially converted to "`N" and then again it must be converted to "`n" in order to work correctly.
			return NewReplacementString
		}
		if (fFirstLetterCap and !fRestOfLettersCap)
		{
			vFirstLetter2 := SubStr(ReplacementString, 1, 1)
			vFirstLetter2 := StrUpper(vFirstLetter2)
			NewReplacementString := vFirstLetter2 . SubStr(ReplacementString, 2)
			return NewReplacementString
		}
		if (!fFirstLetterCap)
			return ReplacementString
	}
	if (InStr(v_Options, "C2", A_StringCaseSense))
	{
		vFirstLetter1 		:= SubStr(InputString, 1, 1)	;it must be v_InputString, because A_ThisHotkey do not preserve letter size!
	,	vRestOfLetters 	:= SubStr(InputString, 2)		;it must be v_InputString, because A_ThisHotkey do not preserve letter size!		
		if isUpper(vFirstLetter1)
			fFirstLetterCap 	:= true
		if (RegExMatch(InputString, "^[[:punct:][:digit:][:upper:][:space:]]*$"))
			fRestOfLettersCap 	:= true
		if (fFirstLetterCap and fRestOfLettersCap)
		{
			NewReplacementString := StrUpper(ReplacementString)
			NewReplacementString := StrReplace(NewReplacementString, "``N", "``n", A_StringCaseSense)	;if hotstring contains special combination "`n" it is initially converted to "`N" and then again it must be converted to "`n" in order to work correctly.
			return NewReplacementString
		}
		if (fFirstLetterCap and !fRestOfLettersCap)
		{
			NewReplacementString := RegExReplace(ReplacementString, "(^[a-z])|((\s)[a-z])|(-[a-z])", "$U0")
			return NewReplacementString
		}				
	}	
	if (InStr(v_Options, "C", A_StringCaseSense) or InStr(v_Options, "C1", A_StringCaseSense))
		return ReplacementString
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ClipboardPaste(string, Oflag, v_EndChar)
{
	global	;assume-global mode
	local 	ClipboardBackup := "", EndChar := Oflag ? "" : F_EndCharToSend()

	if (string . EndChar = "")	;exception, e.g. option B0 and empty hotstring
		return
	ClipboardBackup := ClipboardAll()

	if (Oflag = false)
	{
		A_Clipboard := string . EndChar
		V1_ClipWait()
		Send("^v")
		Sleep(ini_CPDelay) ; this sleep is required surprisingly
		if (ini_RWin_EndChar)
			F_RWinEndChar()
	}	
	else
	{
		A_Clipboard := string
		V1_ClipWait()
		Send("^v")
		Sleep(ini_CPDelay) ; this sleep is required surprisingly
	}	
	A_Clipboard := ClipboardBackup	
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SortArrayByLength(a_array)
{	;single pass: strings are grouped by length; integer keys of an object are always enumerated in ascending order. Previously the whole array was scanned once per each possible length (about 133 s for 7 696 definitions).
	local a_TempArray := [], o_Groups := Map(), value := "", a_Group := "", v_Length := 0
	for value in a_array
	{
		v_Length := StrLen(value)
		if (!o_Groups.Has(v_Length))
			o_Groups[v_Length] := []
		o_Groups[v_Length].Push(value)
	}
	for v_Length, a_Group in o_Groups
		for value in a_Group
			a_TempArray.Push(value)
	return a_TempArray
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ProcessRWin()
{
	global	;assume-global mode of operation
	Critical("On")

	if (ini_RWin_EndChar) and (v_InputString != "") and (v_InputString != " ")	;if v_InputString is empty or contains only single space, then additional space will not be backfeeded
	{
		SendLevel(ini_SendLevel)	;send it back to Hotstrings2.exe
		Send("{Space}")		;backfeed space what triggers definitions.
		SendLevel(0)
		f_EndChar := true
	}	
	ToolTip()	;this line is necessary to close tooltips.
	V1_Gui("Tt_HWT: Hide")	;Tooltip _ Hotstring Was Triggered
	V1_Gui("Tt_ULH: Hide")	;Tooltip _ Undid the Last Hotstring
	F_DestroyTriggerstringTips(ini_TTCn)
	Critical("Off")
}

; --------------------------- SECTION OF LABELS ------------------------------------------------------------------------------------------------------------------------------
TurnOff_OHE:
TurnOff_OHE()
	return
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
TurnOff_UHE:
TurnOff_UHE()
	return
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
TurnOff_Ttt:
TurnOff_Ttt()
	return

HK1_Esc() {
		global
		V1_Gui("HMenuAHK: Destroy")
		V1_Gui("HMenuCLI: Destroy")
		Send("{Raw}" v_InputString)	;SendRaw in order to correctly produce escape sequences from v_InputString ({}^!+#)
		F_MenuCancelled(v_InputString)
		v_InputString 			:= ""
	,	v_InputH.VisibleText 	:= true
	return
}
;##############################################
HK15__7() {
		global
		Critical("On")
		; OutputDebug, % "A_ThisHotkey:" . A_ThisHotKey . "`n"
		SetTimer(TurnOff_Ttt,0)
		if (WinExist("ahk_id" HMenuAHKHwnd))
			F_HMenu_Keyboard("MSI")
		if (WinExist("ahk_id" HMenuCLIHwnd))
			F_HMenu_Keyboard("MCL")
	return
}
;##############################################
HK16_Enter() {
		global
		if (WinExist(SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"]))	;if msgbox explaining shortcuts for this menu is open, close it upon enter
		{
			WinClose(SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"])
			return
		}	
		else	;if not, handle choice made by user
		{
			Critical("On")
			; OutputDebug, % "A_ThisHotkey:" . A_ThisHotKey . "`n"
			SetTimer(TurnOff_Ttt,0)
			if (WinExist("ahk_id" HMenuAHKHwnd))
				F_HMenu_Keyboard("MSI")
			if (WinExist("ahk_id" HMenuCLIHwnd))
				F_HMenu_Keyboard("MCL")
			return
		}	
}
;##############################################
HK17_LButton_UP() {
		global
		Critical("On")
		if (WinExist("ahk_id" HMenuAHKHwnd))
			F_HMenu_Mouse("MSI")
		if (WinExist("ahk_id" HMenuCLIHwnd))
			F_HMenu_Mouse("MCL")
	return
}
;##############################################
HK18_() {
		global
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Shortcuts available for hotstring menu:"] . "`n`n" . F_Column("Tab", 3) . TransA["down"] . "`n" . F_Column("Shift + Tab", 3) . TransA["up"] . "`n" . F_Column("↓", 3) . TransA["down"] . "`n" . F_Column("↑", 3) . TransA["up"] . "`n" . F_Column("Enter", 3) . TransA["enter selected hotstring"] . "`n" . F_Column("Left Mouse Button", 3) . TransA["enter selected hotstring"] . "`n" . F_Column("Esc", 3) . TransA["Close and interrupt"])	;it cannot be modal (always on top) as HMenuAHKHwnd has already feature "always on top"
	return
}
;##############################################
HK21_F3() {
		global
		HS3SearchGuiEscape()
	return	;end of this thread
}
;##############################################
HK22_Down() {
		global
		F_DestroyTriggerstringTips(ini_TTCn)
		F_HS3Search_Down()
	return
}
;##############################################
HK23_Up() {
		global
		F_DestroyTriggerstringTips(ini_TTCn)
		F_HS3Search_Up()
	return
}
;##############################################
HK24_Right() {
		global
		F_DestroyTriggerstringTips(ini_TTCn)
		F_HS3SearchRight()
	return
}
;##############################################
HK25_Left() {
		global
		F_DestroyTriggerstringTips(ini_TTCn)
		F_HS3SearchLeft()
	return
}
;##############################################
HK26_Tab() {
		global
	return
}
;##############################################
HK27_F7() {
		global
		HSDelGuiClose()	;Gui event!
		HSDelGuiEscape()	;Gui event!
	return
}
;##############################################
HK28_F1() {
		global
		F_DestroyTriggerstringTips(ini_TTCn)
		F_GuiAboutLink1()
	return
}
;##############################################
HK29_F1() {
		global
		F_DestroyTriggerstringTips(ini_TTCn)
		F_GuiAboutLink2()
	return
}
;##############################################
HK30_F2() {
		global
		F_DestroyTriggerstringTips(ini_TTCn)
		Switch F_WhichGui(), false
		{
			Case "HS3":
				V1_Gui("HS3: Submit", "NoHide")
				if (!v_SelectHotstringLibrary) or (v_SelectHotstringLibrary = TransA["↓ Click here to select hotstring library ↓"])
				{
					V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["In order to display library content please at first select hotstring library"] . ".")
					return
				}
				V1_GuiControl("HS3: Focus", "v_SelectHotstringLibrary")
				V1_GuiControl("Focus", IdListView1)
				if (V1_LV_GetNext(0, "Focused"))
					V1_LV_Modify(V1_LV_GetNext(0, "Focused"), "+Select +Focus")
				else
					V1_LV_Modify(1, "+Select +Focus")
				return
			Case "HS4": return
		}
}
;##############################################
HK31_s() {
		global
		F_SaveGUIPos()
	return
}
;##############################################
HK33_F3() {
		global
		F_DestroyTriggerstringTips(ini_TTCn)
		F_Searching()	;To disable all hotstrings definitions within search window.
	return
}
;##############################################
HK34_F4() {
		global
		F_DestroyTriggerstringTips(ini_TTCn)
		F_ToggleRightColumn()
	return
}
;##############################################
HK35_F5() {
		global
		F_DestroyTriggerstringTips(ini_TTCn)
		F_WhichGui()
		F_Clear()
	return
}
;##############################################
HK36_F6() {
		global
		F_DestroyTriggerstringTips(ini_TTCn)
		if (!ini_Sandbox) or (V1_A_Gui = "HS4")
			return
		else
			V1_GuiControl("Focus", IdEdit10)
	return
}
;##############################################
HK37_F7() {
		global
		F_DestroyTriggerstringTips(ini_TTCn)
		V1_Gui(F_WhichGui() . ": +Disabled")	;thanks to this line user won't be able to interact with main hotstring window if TTStyling window is available
		F_GuiHSdelay()
	return
}
;##############################################
HK38_F9() {
		global
		F_DestroyTriggerstringTips(ini_TTCn)
		F_AddHotstring()
		v_InputString := ""	;in order to reset internal recognizer and let triggerstring tips to appear
	return
}
;##############################################
HK39_F10() {
		global
		F_SuspendTipsAndHotkeys()							;suspend hotstrings
	return
}
;##############################################
HK40_F11() {
		global
		F_SuspendAllTips("toggle", true)
	return 
}
;##############################################
HK41_r() {
		global
		F_ReloadApplication()							;reload into default mode of operation
	return
}
;##############################################
HK42_F6() {
		global
		F_DestroyTriggerstringTips(ini_TTCn)
		F_ToggleSandbox()
	return
}
;##############################################
HK43_s() {
		global
		F_AppStats()									;show application statistics
	return
}
;##############################################
HK44_F12() {
		global
		F_DestroyTriggerstringTips(ini_TTCn)
	return
}
;##############################################
HK45_F8() {
		global
		F_Move()
	return
}
;##############################################
HK60_RShift() {
	global
	ToolTip()			;this line is necessary to close tooltips.
	V1_Gui("Tt_HWT: Hide")	;Tooltip _ Hotstring Was Triggered
	V1_Gui("Tt_ULH: Hide")	;Tooltip _ Undid the Last Hotstring
	F_DestroyTriggerstringTips(ini_TTCn)
return
}
;##############################################
HK62_Del() {
	global
	F_ResetRecognition()
	ToolTip()	;this line is necessary to close tooltips.
	V1_Gui("Tt_HWT: Hide")	;Tooltip _ Hotstring Was Triggered
	V1_Gui("Tt_ULH: Hide")	;Tooltip _ Undid the Last Hotstring
	F_DestroyTriggerstringTips(ini_TTCn)
	if (!WinExist("ahk_id" HMenuCLIHwnd)) and (!WinExist("ahk_id" HMenuAHKHwnd))
		v_InputString := ""
return
}
;##############################################
HK63_Control() {
	global
	; OutputDebug, % "Ordinary control" . "`n"
	ToolTip()	;this line is necessary to close tooltips.
	V1_Gui("Tt_HWT: Hide")	;Tooltip _ Hotstring Was Triggered
	V1_Gui("Tt_ULH: Hide")	;Tooltip _ Undid the Last Hotstring
	; if (ini_TTCn = 4)	;absolutely crucial line for static window; v_InputString cannot be cleared, triggerstring tips cannot be destroyed
		; return	
	F_DestroyTriggerstringTips(ini_TTCn)
	if (!WinExist("ahk_id" HMenuCLIHwnd)) and (!WinExist("ahk_id" HMenuAHKHwnd))
	{
		; OutputDebug, % "Hotstring(""reset"")" . "`n"
		F_ResetRecognition()
		v_InputString := ""
	}	
return 
}
;##############################################
HK64_Esc() {
	global
	; OutputDebug, % "~Esc:" . "`n"
	ToolTip()	;this line is necessary to close tooltips.
	V1_Gui("Tt_HWT: Hide")	;Tooltip _ Hotstring Was Triggered
	V1_Gui("Tt_ULH: Hide")	;Tooltip _ Undid the Last Hotstring
	F_DestroyTriggerstringTips(ini_TTCn)
	if (!WinExist("ahk_id" HMenuCLIHwnd)) and (!WinExist("ahk_id" HMenuAHKHwnd))
		v_InputString := ""
	F_ResetRecognition()
return
}
;##############################################
HK66_Alt_UP() {
	global
	; OutputDebug, % "A_ThisHotkey:" . A_ThisHotkey . "`n"
	Sleep(100)	;100 ms = default value of SetWinDelay; for some reasons SetWinDelay isn't set for WinActive command. A window sometimes needs a period of "rest" after being activated (description copied from SetWinDelay).
	if (WinActive("ahk_id" HS3SearchHwnd))
	{
		Suspend(true)
		; OutputDebug, % "S On" . "`n"
	}	
	else
	{
		Suspend(false)
		; OutputDebug, % "S Off" . "`n"
	}	
return
}
;##############################################
HK78_Down() {
		global
		OutputDebug("WinActive(ahk_id TT_C4Hwnd)" . "`n")
		F_StaticMenu_Keyboard(CheckPreviousWindowID := true)
		return
}
;##############################################
HK93_Down() {
	global
	; OutputDebug, % "WinExist(ahk_id TT_C4Hwnd)" . "`n"
		F_StaticMenu_Keyboard()
	return
}
;##############################################
HK94_Control_UP() {
		global
		F_DestroyTriggerstringTips(ini_TTCn)
	return
}
;##############################################
HK95_Esc() {
		global
		V1_GuiControl("", IdTT_C4_LB4, c_TextDelimiter)
		OutputDebug("v_InputString:" . A_Tab . v_InputString . A_Tab . "v_EndChar:" . A_Tab . v_EndChar)
		v_InputString 			:= ""	
		return
}
;##############################################
HK96_BS() {
		global
		Send("^+{Left}{Del}")
		F_DestroyTriggerstringTips(ini_TTCn)
		return
}
;##############################################
HK97_Del() {
		global
		Send("^+{Right}{Del}")
		F_DestroyTriggerstringTips(ini_TTCn)
		return
}
;##############################################
TurnOff_OHE() {
	global
	V1_Gui("Tt_HWT: Hide")	;Tooltip: Basic hotstring was triggered
	return
}
;##############################################
TurnOff_UHE() {
	global
	V1_Gui("Tt_ULH: Hide")	;Undid the last hotstring
	return
}
;##############################################
TurnOff_Ttt() {
	global
	F_DestroyTriggerstringTips(ini_TTCn)
	return
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -	
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CheckShiftFunctions()	;see the note in lib\Processes.ahk
{
	global	;assume-global mode of operation
	local	Script := F_FindScript(c_ShiftFunctions)
		,	Title := SubStr(A_ScriptName, 1, -4) . ":" . A_Space

	if (!Script) or (!F_StartedBeforeMe(Script))
		return true
	if (!V1_IniRead(ini_HADConfig, "Configuration", "RestartShiftFunctions", 0))
	{
		V1_MsgBox(c_MB_B_YesNo + c_MB_I_Question, Title . TransA["question"], Format(F_Text("{1} was started before {2}. In this order hotstrings do not work, because each character is recognized twice."), c_ShiftFunctions, SubStr(A_ScriptName, 1, -4)) . "`n`n" . Format(F_Text("Do you want to restart {1} now?"), c_ShiftFunctions) . "`n`n" . F_Text("If you answer `"Yes`", it will also be done automatically in the future."))
		if (V1_MsgResult = "No")
			return false
		V1_IniWrite(1, ini_HADConfig, "Configuration", "RestartShiftFunctions")
	}
	if (F_RestartScript(Script))
		return true
	V1_MsgBox(c_MB_I_Exclamation, Title . TransA["information"], Format(F_Text("{1} could not be restarted. Please exit it and start it again, otherwise hotstrings will not work."), c_ShiftFunctions))
	return false
}
