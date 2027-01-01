F_SetMinSendLevel()
{
	global	;assume-global mode of operation

	Loop 4
	{
		if (A_Index - 1 = V1_A_ThisMenuItem)
		{
			V1_Menu("MinSendLevelSubm", "Check", A_Index - 1)
			ini_MinSendLevel 		:= A_Index - 1
		,	v_InputH.MinSendLevel 	:= ini_MinSendLevel
			V1_IniWrite(ini_MinSendLevel, ini_HADConfig, "Configuration", "MinSendLevel")
		}
		else
			V1_Menu("MinSendLevelSubm", "UnCheck", A_Index - 1)
	}
	OutputDebug("ini_MinSendLevel:" . ini_MinSendLevel . "`n")

}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SetSendLevel()
{
	global	;assume-global mode of operation

	Loop 4
	{
		if (A_Index - 1 = V1_A_ThisMenuItem)
		{
			V1_Menu("SendLevelSumbmenu", "Check", A_Index - 1)
			ini_SendLevel := A_Index - 1
			V1_IniWrite(ini_SendLevel, ini_HADConfig, "Configuration", "SendLevel")
		}
		else
			V1_Menu("SendLevelSumbmenu", "UnCheck", A_Index - 1)
	}
	; OutputDebug, % "ini_SendLevel:" . ini_SendLevel . "`n"
}

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Empty()	;empty / dummy function. Applicable for debugging purposes or as destination for Menu command.
{	
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_PathtoClipboard()
{
	global	;assume-global mode of operation

	A_Clipboard := ""
	Switch V1_A_ThisMenuItem, false
	{
		Case TransA["Copy Log folder path to Clipboard"]:
			A_Clipboard := v_ScriptDir . "\" . "Log"

		Case TransA["Copy Libraries folder path to Clipboard"]:
			A_Clipboard := ini_HADL
		
		Case TransA["Copy Config.ini folder path to Clipboard"]:
			A_Clipboard := SubStr(ini_HADConfig, 1, -10)	;-10 = length of "Config.ini" text string
	}
	V1_ClipWait()	; Wait for the clipboard to contain text.
	V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Required content is copied to the Clipboard"])
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Column(Label, Column)	;label and as many tabs as necessary to reach the column of a message box; their number depends on the language and on the scale of the screen
{
	static	DeviceContext := 0, TabWidth := 0
	local	Metrics := Buffer(504, 0), Width := 0
	if (!DeviceContext)	;the font of message boxes
	{
		NumPut("UInt", 504, Metrics), DllCall("SystemParametersInfoW", "UInt", 0x29, "UInt", 504, "Ptr", Metrics, "UInt", 0)	;SPI_GETNONCLIENTMETRICS; 408 = lfMessageFont
		DeviceContext := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr"), DllCall("SelectObject", "Ptr", DeviceContext, "Ptr", DllCall("CreateFontIndirectW", "Ptr", Metrics.Ptr + 408, "Ptr"))
		TabWidth := DllCall("GetTabbedTextExtentW", "Ptr", DeviceContext, "Str", "`t", "Int", 1, "Int", 0, "Ptr", 0, "UInt") & 0xFFFF
	}
	Width := DllCall("GetTabbedTextExtentW", "Ptr", DeviceContext, "Str", Label, "Int", StrLen(Label), "Int", 0, "Ptr", 0, "UInt") & 0xFFFF
	loop Max(1, Column - Width // TabWidth)
		Label .= "`t"
	return Label
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ToggleTt()
{
	global	;assume-global mode of operation
	ini_TTTtEn := !ini_TTTtEn, F_ResumeTips()
	V1_IniWrite(ini_TTTtEn, ini_HADConfig, "Event_TriggerstringTips", "TTTtEn")
	F_UpdateStateOfLockKeys(ini_HK_ToggleTt, ini_TTTtEn)	
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_OpenLogFolder()
{
	global	;assume-global mode of operation
	V1_Run("explore" . A_Space . c_AppDataLocal . "\" . SubStr(A_ScriptName, 1, -4) . "\" . "Log")
}

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_OpenConfigIniLocation()
{
	global	;assume-global mode of operation
	V1_Run("explore" . A_Space . c_AppDataLocal . "\" . SubStr(A_ScriptName, 1, -4))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_OpenConfigIniInEditor()
{
	global	;assume-global mode of operation
	V1_Run("edit " . ini_HADConfig)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_OpenLibrariesFolderInExplorer()
{
	global	;assume global-mode
	V1_Run("explore " . ini_HADL)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_PublicLibraries()
{
	V1_Run("https://github.com/mslonik/Hotstrings-Libraries")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiAboutLink1()
{
	V1_Run("https://github.com/mslonik/Hotstrings")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiAboutLink2()
{
	V1_Run("https://www.autohotkey.com/docs/v2/Hotstrings.htm")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_TrayExit()
{
	ExitApp(2)	;2 = by Tray
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SuspendTipsAndHotkeys(parameter*)	;F10; parameter: "enable", "disable" or anything else (e.g. name of the menu item) = opposite to the current state
{
	global	;assume-global mode: v_InputH
	static	IsSwitching := false
	local	Before := f_HotstringsSuspended

	if (IsSwitching)	;thousands of definitions are switched in a few seconds; F10 pressed again in this time would leave a part of them in the opposite state
		return
	IsSwitching := true
	f_HotstringsSuspended := parameter[1] = "enable" ? false : parameter[1] = "disable" ? true : !f_HotstringsSuspended
	if (f_HotstringsSuspended)
	{
		F_StopInput()
		F_SuspendAllTips(false, false)	;disable all triggerstring tips
		F_DestroyTriggerstringTips(ini_TTCn)
		F_SwitchHotstrings("disabled")
		if (!Before)	;Disable all GuiControls for time of adding / editing of d(t, o, h), in both windows
			F_GuiHS3_EnDis("Disable"), F_GuiHS4_EnDis("Disable")
		F_ShowTicks()
		IsSwitching := false
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Hotstring definitions are now SUSPENDED."] . "`n`n" . TransA["It means other script threads are still running. Triggerstring tips are off for your convenience."])
	}
	else
	{
		F_StartInput()
		F_SuspendAllTips(true, false)	;enable all triggerstring tips
		F_SwitchHotstrings("enabled")
		if (Before)
			F_GuiHS3_EnDis("Enable"), F_GuiHS4_EnDis("Enable")
		F_ResetRecognition()
		v_InputString := ""
		F_ShowTicks()
		IsSwitching := false
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Hotstring definitions are now ACTIVE."] . "`n`n" . TransA["It means triggerstring tips state is restored and hotstring definitions will be triggered as usual."])
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SuspendAllTips(AllTipsState, MsgBoxState)	;F11; AllTipsState: true = tips on, false = tips off, anything else ("toggle", name of the menu item) = opposite to the current state
{
	global	;assume global mode
	static	temp_ini_OHTtEn := true	;set of variables to store in memory state of variables
		,	temp_ini_UHTtEn := true
		,	temp_ini_TTTtEn := true
	local	Hotstrings := TransA[f_HotstringsSuspended ? "Hotstring definitions are now SUSPENDED." : "Hotstring definitions are still active."]

	if (IsNumber(AllTipsState) ? AllTipsState : !ini_TTTtEn)	;enable previously disabled tooltips
	{
		F_StartInput()	;stopped by F10
		if (f_TipsSuspended)
		{
			if (temp_ini_OHTtEn)
				ini_OHTtEn := true
			if (temp_ini_UHTtEn)
				ini_UHTtEn := true
			if (temp_ini_TTTtEn)
				ini_TTTtEn := true
		}
		if (!IsNumber(AllTipsState))	;F11 pressed when triggerstring tips were switched off in configuration
			ini_TTTtEn := true
		f_TipsSuspended := false
		F_ShowTicks()
		F_ResetRecognition()
		v_InputString := ""
		if (MsgBoxState)
			V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["All tips (e.g. triggerstring tips, tips displayed after definition is completed, udno) are now ACTIVE."] . "`n`n" . Hotstrings)
	}
	else	;disable tooltips
	{
		if (!f_TipsSuspended)	;if tips are already disabled (F11 and then F10), the previous state has to stay in memory
			temp_ini_OHTtEn := ini_OHTtEn, temp_ini_UHTtEn := ini_UHTtEn, temp_ini_TTTtEn := ini_TTTtEn
		f_TipsSuspended := true
		ini_OHTtEn := false	;Ordinary Hotstring Triggerstring tip Enable
		ini_UHTtEn := false	;Undid Hotstring Triggerstring tip Enable
		ini_TTTtEn := false	;Triggerstring Tips Enable
		F_DestroyTriggerstringTips(ini_TTCn)
		F_ShowTicks()
		if (MsgBoxState)
			V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["All tips (e.g. triggerstring tips, tips displayed after definition is completed, udno) are now SUSPENDED."] . "`n`n" . Hotstrings)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ResumeTips()	;called after tips were switched in another way (shortcut, hstoggle/, configuration window). If all tips were suspended by F11 before, they are active again.
{
	global	;assume global mode
	if (f_TipsSuspended and (ini_OHTtEn or ini_UHTtEn or ini_TTTtEn))
		F_SuspendAllTips(true, false)
	F_ShowTicks()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShowTicks()	;F10 and F11 in both menus, a tick means: it works
{
	global	;assume global mode
	V1_Menu("Tray", f_HotstringsSuspended ? "UnCheck" : "Check", TransA["Hotstrings active"] . "`tF10")
	V1_Menu("Tray", ini_TTTtEn ? "Check" : "UnCheck", TransA["Triggerstring tips active"] . "`tF11")
	F_ShowEnDis("AppSubmenu", TransA["Hotstrings active"] . "`tF10", "SubmenuHotstrings", !f_HotstringsSuspended)
	F_ShowEnDis("AppSubmenu", TransA["Triggerstring tips active"] . "`tF11", "SubmenuTips", ini_TTTtEn)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_InitiateTrayMenus(v_SilentMode)
{
	global	;assume-global mode
	Switch v_SilentMode, false
	{
		Case "l":
		V1_Menu("Tray", "NoStandard")	; remove all the rest of standard tray menu
		if (!FileExist(AppIcon)) and (!A_IsCompiled)					; if the file is compiled, then icon is inside of .exe file.
		{
			V1_MsgBox("68", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Information"], F_Text("The following icon file does not exist in the application folder") . ":" . "`n`n" . AppIcon . "`n`n" . F_Text("Would you like to download it?") . "`n`n" . TransA["If you answer `"Yes`", the icon file will be downloaded. If you answer `"No`", the default AutoHotkey icon will be used."])
			if (V1_MsgResult = "Yes")
			{
				V1_URLDownloadToFile("https://raw.githubusercontent.com/mslonik/Hotstrings/HEAD/v2/hotstrings.ico", AppIcon)
				V1_Menu("Tray", "Icon", AppIcon)	;GUI window uses the tray icon that was in effect at the time the window was created. FlatIcon: https://www.flaticon.com/ Cloud Convert: https://www.cloudconvert.com/
			}	
			if (V1_MsgResult = "No")
				V1_Menu("Tray", "Icon", "*")	;Specify an asterisk (*) for FileName to restore the script to its default icon.
		}
		if (A_IsCompiled)
			V1_Menu("Tray", "Icon", "*")	;Specify an asterisk (*) for FileName to restore the script to its default icon.
		else
			V1_Menu("Tray", "Icon", AppIcon)	;GUI window uses the tray icon that was in effect at the time the window was created. FlatIcon: https://www.flaticon.com/ Cloud Convert: https://www.cloudconvert.com/
			
		V1_Menu("Tray", "Add", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Silent mode"], "F_GuiAbout")
		V1_Menu("Tray", "Default", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Silent mode"])
		V1_Menu("Tray", "Add", TransA["Reload in default mode"] . "`tShift+Ctrl+R", "F_ReloadApplication")	;it is possible to reload, but then application will be run in default mode of operation (opposit to silent mode)
		V1_Menu("Tray", "Add")	;line separator
		V1_Menu("Tray", "Add", TransA["Hotstrings active"] . "`tF10", "F_SuspendTipsAndHotkeys")
		V1_Menu("Tray", "Add", TransA["Triggerstring tips active"] . "`tF11", "F_SuspendAllTips")
		V1_Menu("Tray", "Add", TransA["Exit application"], "F_TrayExit")

		Case "":
			V1_Menu("Tray", "NoStandard")	; remove all the rest of standard tray menu
			; OutputDebug, % "AppIcon:" . AppIcon . "`n" . "v_ScriptDir:" . A_Tab . v_ScriptDir .  "`n" . "A_WorkingDir:" . A_Tab . A_WorkingDir . "`n" . "FileExist(AppIcon):" . A_Tab . FileExist(AppIcon) . "`n"
			if (!FileExist(AppIcon)) and (!A_IsCompiled)				; if the file is compiled, then icon is inside of .exe file.
			{
				V1_MsgBox("68", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Information"], F_Text("The following icon file does not exist in the application folder") . ":" . "`n`n" . AppIcon . "`n`n" . F_Text("Would you like to download it?") . "`n`n" . TransA["If you answer `"Yes`", the icon file will be downloaded. If you answer `"No`", the default AutoHotkey icon will be used."])
				if (V1_MsgResult = "Yes")
				{
					; OutputDebug, % "AppIcon:" . A_Tab . AppIcon
					V1_URLDownloadToFile("https://raw.githubusercontent.com/mslonik/Hotstrings/HEAD/v2/hotstrings.ico", AppIcon)
					V1_Menu("Tray", "Icon", AppIcon)	;GUI window uses the tray icon that was in effect at the time the window was created. FlatIcon: https://www.flaticon.com/ Cloud Convert: https://www.cloudconvert.com/
				}
				if (V1_MsgResult = "No")
					V1_Menu("Tray", "Icon", "*")	;Specify an asterisk (*) for FileName to restore the script to its default icon.
			}
			if (A_IsCompiled)
				V1_Menu("Tray", "Icon", "*")	;Specify an asterisk (*) for FileName to restore the script to its default icon.
			else
				V1_Menu("Tray", "Icon", AppIcon)	;GUI window uses the tray icon that was in effect at the time the window was created. FlatIcon: https://www.flaticon.com/ Cloud Convert: https://www.cloudconvert.com/

			V1_Menu("Tray", "Add", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Default mode"], "F_GuiAbout")
			V1_Menu("Tray", "Add")	;line separator
			V1_Menu("Tray", "Add", TransA["Edit Hotstrings"] . "`tCtrl + Win + H", "F_GUIinit")
			V1_Menu("Tray", "Default", TransA["Edit Hotstrings"] . "`tCtrl + Win + H")
			V1_Menu("Tray", "Add")	;line separator
			V1_Menu("Tray", "Add", TransA["Help: Hotstrings application"] . "`tF1", "F_GuiAboutLink1")
			V1_Menu("Tray", "Add", TransA["Help: AutoHotkey Hotstrings reference guide"] . "`tCtrl + F1", "F_GuiAboutLink2")
			V1_Menu("Tray", "Add")	;line separator
			V1_Menu("TraySubmenuReload", "Add", TransA["Reload in default mode"] . "`tShift+Ctrl+R", "F_ReloadApplication")
			V1_Menu("TraySubmenuReload", "Add", TransA["Reload in silent mode"], "F_ReloadApplication")
			V1_Menu("Tray", "Add", TransA["Reload"], ":TraySubmenuReload")
			V1_Menu("Tray", "Add")	;line separator
			V1_Menu("Tray", "Add", TransA["Application statistics"], "F_AppStats")
			V1_Menu("Tray", "Add")	;line separator
			V1_Menu("Tray", "Add", TransA["Hotstrings active"] . "`tF10", "F_SuspendTipsAndHotkeys")
			V1_Menu("Tray", "Add", TransA["Triggerstring tips active"] . "`tF11", "F_SuspendAllTips")
			V1_Menu("Tray", "Add", TransA["Exit application"], "F_TrayExit")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ChangeLanguage()
{
	global	;assume-global mode
	static	OneTimeOnly := true
	
	if (OneTimeOnly)
	{
		Loop Files, v_ScriptDir . "\Languages\*.txt"
		{
			if (ini_Language == A_LoopFileName)
				V1_Menu("SubmenuLanguage", "Check", A_LoopFileName)
			else
				V1_Menu("SubmenuLanguage", "UnCheck", A_LoopFileName)
		}
		OneTimeOnly := false
	}
	else
	{
		ini_Language := V1_A_ThisMenuItem
		V1_IniWrite(ini_Language, ini_HADConfig, "GraphicalUserInterface", "Language")
		Loop Files, v_ScriptDir . "\Languages\*.txt"
		{
			if (ini_Language == A_LoopFileName)
				V1_Menu("SubmenuLanguage", "Check", A_LoopFileName)
			else
				V1_Menu("SubmenuLanguage", "UnCheck", A_LoopFileName)
		}
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Application language changed to:"] . A_Space . SubStr(ini_Language, 1, -4) . "`n`n" . TransA["The application will be reloaded with the new language file."])
		F_SaveFontType()
		F_SaveGUIPos("reset")
		ini_GuiReload := true
		V1_IniWrite(ini_GuiReload, ini_HADConfig, "GraphicalUserInterface", "GuiReload")
		Reload()
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_StartLog()	;if logging is enabled: new file, or new lines in the file of this day
{
	global	;assume-global mode
	F_ShowEnDis("AppSubmenu", TransA["Log triggered hotstrings"], "SubmenuLog", ini_THLog)
	if (ini_THLog)
	{
		v_LogFileName := v_ScriptDir . "\" . "Log" . "\" . A_YYYY . A_MM . A_DD . "_" . "HotstringsLog" . ".txt"
		V1_FileAppend("--------------------------------------------------------------------------------------------------------------" . "`n" . "hh:mm:ss" . "|" . "hotstring counter" . "|" . "entered triggerstring" . "|" . "trigger" . "|" . "triggerstring options" . "|" . "hotstring" . "|" . "gain" . "|" . "cumulative gain" . "|" . "`n", v_LogFileName, "UTF-8")	; amount of "-" characters as for mono typeface (Courier)
		V1_FileAppend(A_Hour . ":" . A_Min . ":" . A_Sec . "|" . A_Space . SubStr(A_ScriptName, 1, -4) . A_Space . TransA["started"] . "." . "`n", v_LogFileName)
	}
}
; - - - - - - - - - - - - - - positions of menus with "enable" and "disable" - - - - - - - - - - - - - -
F_AddEnDis(Parent, Text, Submenu, Fn)
{
	global	TransA
	V1_Menu(Submenu, "Add", TransA["enable"], Fn)
	V1_Menu(Submenu, "Add", TransA["disable"], Fn)
	V1_Menu(Parent, "Add", Text, ":" . Submenu)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShowEnDis(Parent, Text, Submenu, IsOn)	;three ticks: at the position itself, at "enable" and at "disable"
{
	global	TransA
	V1_Menu(Parent, IsOn ? "Check" : "UnCheck", Text)
	V1_Menu(Submenu, IsOn ? "Check" : "UnCheck", TransA["enable"])
	V1_Menu(Submenu, IsOn ? "UnCheck" : "Check", TransA["disable"])
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_IsNewState(Item, IsOn)	;false if the user has chosen the state which is already set
{
	global	TransA
	return (Item = TransA["enable"]) != (IsOn ? true : false)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_MenuHotstrings(Item, *)	;menu Application, Hotstrings active
{
	global	f_HotstringsSuspended
	if (F_IsNewState(Item, !f_HotstringsSuspended))
		F_SuspendTipsAndHotkeys(f_HotstringsSuspended ? "enable" : "disable")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_MenuTips(Item, *)	;menu Application, Triggerstring tips active
{
	global	ini_TTTtEn
	if (F_IsNewState(Item, ini_TTTtEn))
		F_SuspendAllTips("toggle", true)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_MenuLog(Item, *)	;menu Application, Log triggered hotstrings
{
	global	ini_THLog, ini_HADConfig
	if (!F_IsNewState(Item, ini_THLog))
		return
	ini_THLog := !ini_THLog
	V1_IniWrite(ini_THLog, ini_HADConfig, "Configuration", "THLog")
	F_StartLog()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_MenuManager(Item, *)	;menu Configuration, Use InputHookManager and layers
{
	global	ini_UseManager
	if (F_IsNewState(Item, ini_UseManager))
		F_ToggleManager()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShowManagerInMenu()	;if InputHookManager is used, both levels are constant, see F_InputLevel
{
	global	TransA, ini_UseManager
	local	Text := ""
	F_ShowEnDis("Configuration", F_Text("Use InputHookManager and layers"), "SubmenuManager", ini_UseManager)
	V1_Menu("Configuration", ini_UseManager ? "Enable" : "Disable", F_Text("Layers configuration"))
	for Text in ["Output (SendLevel) value", "Input (MinSendLevel) value"]
		V1_Menu("Configuration", ini_UseManager ? "Disable" : "Enable", TransA[Text])
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_MenuShowIntro()
{
	global	;assume-global mode
	static	FirstRun := true
	
	if (FirstRun)
	{
		if (ini_ShowIntro)
		{
			V1_Menu("IntroSubDecision", "Check", TransA["Yes"])
			V1_Menu("IntroSubDecision", "UnCheck", TransA["No"])
		}
		else
		{
			V1_Menu("IntroSubDecision", "UnCheck", TransA["Yes"])
			V1_Menu("IntroSubDecision", "Check", TransA["No"])
		}
		FirstRun := false
	}
	else
	{
		ini_ShowIntro := !ini_ShowIntro
		if (ini_ShowIntro)
		{
			V1_Menu("IntroSubDecision", "Check", TransA["Yes"])
			V1_Menu("IntroSubDecision", "UnCheck", TransA["No"])
		}
		else
		{
			V1_Menu("IntroSubDecision", "UnCheck", TransA["Yes"])
			V1_Menu("IntroSubDecision", "Check", TransA["No"])
		}
		V1_Iniwrite(ini_ShowIntro, ini_HADConfig, "Configuration", "ShowIntro")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ToggleEndChars()
{	
	global	;assume-global mode
	local	key := "", val := ""
	static OneTimeMemory := true, NextName := []
	
	if (OneTimeMemory)
	{
		for key, val in a_HotstringEndChars
		{
			NextName[A_Index] := key
			if (a_HotstringEndChars[key])
				V1_Menu("SubmenuEndChars", "Check", TransA[key])
			else
				V1_Menu("SubmenuEndChars", "UnCheck", TransA[key])
		}
		OneTimeMemory := false
	}
	else
	{
		if (a_HotstringEndChars[V1_A_ThisMenuItem])
		{
			V1_Menu("SubmenuEndChars", "UnCheck", V1_A_ThisMenuItem)
			a_HotstringEndChars[V1_A_ThisMenuItem] := false
			V1_IniWrite(false, ini_HADConfig, "EndChars", NextName[V1_A_ThisMenuItemPos])
		}
		else
		{
			V1_Menu("SubmenuEndChars", "Check", V1_A_ThisMenuItem)
			a_HotstringEndChars[V1_A_ThisMenuItem] := true
			V1_IniWrite(true, ini_HADConfig, "EndChars", NextName[V1_A_ThisMenuItemPos])
		}
		F_LoadEndChars()
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_AddToAutostart()
{
	global	;assume-global mode
	local 	Target 		:= A_ScriptFullPath
	,		LinkFile_DM	:= A_Startup . "\" . SubStr(A_ScriptName, 1, -4) . "_DM" . "." . "lnk"
	,		LinkFile_SM	:= A_Startup . "\" . SubStr(A_ScriptName, 1, -4) . "_SM" . "." . "lnk"
	,		WorkingDir 	:= v_ScriptDir
	,		Args_DM 		:= ""
	,		Args_SM		:= "l"
	,		Description 	:= TransA["Facilitate working with AutoHotkey triggerstring and hotstring concept, with GUI and libraries"] . "."
	,		IconFile 		:= AppIcon
	
	Switch V1_A_ThisMenuItem, false
	{
		Case TransA["Default mode"]:
			Try
			{
				if (A_IsCompiled)
					V1_FileCreateShortcut(Target, LinkFile_DM, WorkingDir, Args_DM, Description, "A_ScriptFullPath", "h", "", "7")	;h = shortcut: Ctrl + Shift + h, 7 = Minimized
				else 
					V1_FileCreateShortcut(Target, LinkFile_DM, WorkingDir, Args_DM, Description, IconFile, "h", "", "7")	;h = shortcut: Ctrl + Shift + h, 7 = Minimized
			}
			Catch
			{
				V1_MsgBox("16", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Error"], TransA["Something went wrong with link file (.lnk) creation"] . "`n`n" . A_ThisFunc . ":" . A_Space . V1_ErrorLevel)
			}
			F_WhichGui()
			if (!V1_ErrorLevel)
				V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Link file (.lnk) was created in AutoStart folder"] . ":" . "`n`n" . A_Startup . "\" . SubStr(A_ScriptName, 1, -4) . "_DM" . "." . "lnk" . A_Space . "(" . TransA["Default mode"] . ")")
		Case TransA["Silent mode"]:
			Try
			{
				if (A_IsCompiled)
					V1_FileCreateShortcut(Target, LinkFile_SM, WorkingDir, Args_SM, Description, "A_ScriptFullPath", "h", "", "7")	;h = shortcut: Ctrl + Shift + h, 7 = Minimized
				else 
					V1_FileCreateShortcut(Target, LinkFile_SM, WorkingDir, Args_SM, Description, IconFile, "h", "", "7")	;h = shortcut: Ctrl + Shift + h, 7 = Minimized
			}
			Catch
			{
				V1_MsgBox("16", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Error"], TransA["Something went wrong with link file (.lnk) creation"] . "`n`n" . A_ThisFunc . ":" . A_Space . V1_ErrorLevel)
			}
			F_WhichGui()
			if (!V1_ErrorLevel)
				V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Link file (.lnk) was created in AutoStart folder"] . ":" . "`n`n" . A_Startup . "\" . SubStr(A_ScriptName, 1, -4) . "_SM" . "." . "lnk" . A_Space . "(" . TransA["Silent mode"] . ")")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_CreateMenu_SizeOfMargin()
{
	global	;assume-global mode
	local	key := 0, value := 0
	
	for key, value in SizeOfMargin
		V1_Menu("SizeOfMX", "Add", SizeOfMargin[key], "F_SizeOfMargin")
	for key, value in SizeOfMargin
		V1_Menu("SizeOfMY", "Add", SizeOfMargin[key], "F_SizeOfMargin")
	
	V1_Menu("SizeOfMX", "Check", c_xmarg)
	V1_Menu("SizeOfMY", "Check", c_ymarg)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_RefreshListOfLibraryTips()
{
	global	;assume-global
	local	key := 0, value := 0
	
	V1_Menu("ToggleLibTrigTipsSubmenu", "Delete")	;only its content
	for key, value in ini_ShowTipsLib
	{
		V1_Menu("ToggleLibTrigTipsSubmenu", "Add", key, "F_ToggleLibraryTips")
		if (!ini_LoadLib[key])
			V1_Menu("ToggleLibTrigTipsSubmenu", "Disable", key)
		else if (value)
			V1_Menu("ToggleLibTrigTipsSubmenu", "Check", key)
	}
	if (!ini_ShowTipsLib.Count)
		V1_Menu("ToggleLibTrigTipsSubmenu", "Add", TransA["No libraries have been found!"], "F_ToggleLibraryTips")
	V1_Menu("LibrariesSubmenu", "Add", TransA["Enable/disable triggerstring tips"], ":ToggleLibTrigTipsSubmenu")	;the item already exists, so it keeps its position
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_RefreshListOfLibraries()
{
	global	;assume-global mode of operation
	local key := "", value := 0
	
	V1_Menu("EnDisLib", "Delete")	;only its content
	for key, value in ini_LoadLib
	{
		V1_Menu("EnDisLib", "Add", key, "F_ToggleLibrary")
		if (value)
			V1_Menu("EnDisLib", "Check", key)
	}
	if (!ini_LoadLib.Count)
		V1_Menu("EnDisLib", "Add", TransA["No libraries have been found!"], "F_ToggleLibrary")
	V1_Menu("LibrariesSubmenu", "Add", TransA["Enable/disable libraries"], ":EnDisLib")	;the item already exists, so it keeps its position
	F_RefreshListOfLibraryTips()	;if library is enabled again, enable switching of library tip (another position in menu)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_FontType()
{
	global	;assume-global mode
	local a_FontType := map(1, "Arial", 2, "Calibri", 3, "Consolas", 4, "Courier", 5, "Verdana")
	
	for key, value in a_FontType
		if (a_FontType[key] = V1_A_ThisMenuItem)
			V1_Menu("FontTypeMenu", "Check", a_FontType[key])
	else
		V1_Menu("FontTypeMenu", "UnCheck", a_FontType[key])
	
	c_FontType := V1_A_ThisMenuItem
	V1_MsgBox("36", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["question"], TransA["In order to aplly new font type it's necesssary to reload the application."] . "`n" . TransA["(Current configuration will be saved befor reload takes place)."] . "`n`n" . TransA["Do you want to reload application now?"])
	if (V1_MsgResult = "Yes")
	{
		F_SaveFontType()
		F_SaveGUIPos("reset")
		ini_GuiReload := true
		V1_IniWrite(ini_GuiReload, ini_HADConfig, "GraphicalUserInterface", "GuiReload")
		Reload()
	}
	if (V1_MsgResult = "No")
		return 
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SizeOfMargin()
{
	global	;assume-global mode
	local key := 0, value := 0
	
	Switch V1_A_ThisMenu, false
	{
		Case "SizeOfMX": 
		for key, value in SizeOfMargin
			if (SizeOfMargin[key] = V1_A_ThisMenuItem)
				V1_Menu("SizeOfMX", "Check", SizeOfMargin[key])
		else
			V1_Menu("SizeOfMX", "UnCheck", SizeOfMargin[key])
		c_xmarg := V1_A_ThisMenuItem
		Case "SizeOfMY":
		for key, value in SizeOfMargin
			if (SizeOfMargin[key] = V1_A_ThisMenuItem)
				V1_Menu("SizeOfMY", "Check", SizeOfMargin[key])
		else
			V1_Menu("SizeOfMY", "UnCheck", SizeOfMargin[key])
		c_ymarg := V1_A_ThisMenuItem
	}
	V1_MsgBox("36", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["question"], TransA["In order to aplly new size of margin it's necesssary to reload the application."] . "`n" . TransA["(Current configuration will be saved befor reload takes place)."] . "`n`n" . TransA["Do you want to reload application now?"])
	if (V1_MsgResult = "Yes")
	{
		F_SaveSizeOfMargin()
		F_SaveGUIPos("reset")
		ini_GuiReload := true
		V1_IniWrite(ini_GuiReload, ini_HADConfig, "GraphicalUserInterface", "GuiReload")
		Reload()
	}
	if (V1_MsgResult = "No")
		return 
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SizeOfFont()
{
	global ;assume-global mode
	local a_SizeOfFont := map(1, 8, 2, 9, 3, 10, 4, 11, 5, 12)
	
	for key, value in a_SizeOfFont
		if (a_SizeOfFont[key] = V1_A_ThisMenuItem)
			V1_Menu("SizeOfFont", "Check", a_SizeOfFont[key])
	else
		V1_Menu("SizeOfFont", "UnCheck", a_SizeOfFont[key])
	
	c_FontSize := V1_A_ThisMenuItem
	V1_MsgBox("36", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["question"], TransA["In order to aplly new font style it's necesssary to reload the application."] . "`n" . TransA["(Current configuration will be saved befor reload takes place)."] . "`n`n" . TransA["Do you want to reload application now?"])
	if (V1_MsgResult = "Yes")
	{
		F_SaveFontSize()
		F_SaveGUIPos("reset")
		ini_GuiReload := true
		V1_IniWrite(ini_GuiReload, ini_HADConfig, "GraphicalUserInterface", "GuiReload")
		Reload()
	}
	if (V1_MsgResult = "No")
		return 
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_StyleOfGUI()
{
	global ;assume-global mode
	static OneTimeMemory := true
	
	if (OneTimeMemory)
	{
		Switch c_FontColor, false
		{
			Case "Black": ;Light (default)
			V1_Menu("StyleGUIsubm", "Check", TransA["Light (default)"])
			V1_Menu("StyleGUIsubm", "UnCheck", TransA["Dark"])
			Case "White": ;Dark
			V1_Menu("StyleGUIsubm", "UnCheck", TransA["Light (default)"])
			V1_Menu("StyleGUIsubm", "Check", TransA["Dark"])
		}
		OneTimeMemory := false
		return
	}	
	else
	{
		Switch V1_A_ThisMenuItemPos, false
		{
			Case 1: ;Light (default)
			c_FontColor				:= "Black"
			c_FontColorHighlighted		:= "Blue"
			c_WindowColor				:= "Default"
			c_ControlColor 			:= "Default"
			V1_Menu("StyleGUIsubm", "Check", TransA["Light (default)"])
			V1_Menu("StyleGUIsubm", "UnCheck", TransA["Dark"])
			Case 2: ;Dark
			c_FontColor				:= "White"
			c_FontColorHighlighted		:= "Teal"
			c_WindowColor				:= "Black"
			c_ControlColor 			:= "Gray"
			V1_Menu("StyleGUIsubm", "UnCheck", TransA["Light (default)"])
			V1_Menu("StyleGUIsubm", "Check", TransA["Dark"])
		}
		V1_MsgBox("36", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["question"], TransA["In order to aplly new style it's necesssary to reload the application."] . "`n" . TransA["(Current configuration will be saved befor reload takes place)."] . "`n`n" . TransA["Do you want to reload application now?"])
		if (V1_MsgResult = "Yes")
		{
			F_SaveGUIstyle()
			ini_GuiReload := true
			V1_IniWrite(ini_GuiReload, ini_HADConfig, "GraphicalUserInterface", "GuiReload")
			Reload()
		}
		if (V1_MsgResult = "No")
			return 
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CompileSubmenu()
{
	local v_TempOutStr := ""
	Loop Parse, A_AhkPath, "`"\`""
	{
		if (InStr(A_LoopField, ".exe"))
			break
		v_TempOutStr .= A_LoopField . "\"
	}
	v_TempOutStr .= "Compiler" . "\" 
	
	if (FileExist(v_TempOutStr . "Ahk2Exe.exe"))
	{
		V1_Menu("AhkBitSubmenu", "Add", "64-bit", "F_Compile")
		V1_Menu("AhkBitSubmenu", "Add", "32-bit", "F_Compile")
		V1_Menu("CompileSubmenu", "Add", TransA["Standard executable (Ahk2Exe.exe)"], ":AhkBitSubmenu")
		V1_Menu("AppSubmenu", "Add", TransA["Convert to executable (.exe)"], ":CompileSubmenu")
	}
	if (FileExist(v_TempOutStr . "upx.exe"))
	{
		V1_Menu("UpxBitSubmenu", "Add", "64-bit", "F_Compile")
		V1_Menu("UpxBitSubmenu", "Add", "32-bit", "F_Compile")
		V1_Menu("CompileSubmenu", "Add", TransA["Compressed executable (upx.exe)"], ":UpxBitSubmenu")
	}
	if (FileExist(v_TempOutStr . "mpress.exe"))
	{
		V1_Menu("MpressBitSubmenu", "Add", "64-bit", "F_Compile")
		V1_Menu("MpressBitSubmenu", "Add", "32-bit", "F_Compile")
		V1_Menu("CompileSubmenu", "Add", TransA["Compressed executable (mpress.exe)"], ":MpressBitSubmenu")
	}
	if (!FileExist(A_AhkPath)) ;if AutoHotkey isn't installed
	{
		V1_Menu("AppSubmenu", "Add", TransA["Convert to executable (.exe)"], "F_Compile")
		V1_Menu("AppSubmenu", "Disable", TransA["Convert to executable (.exe)"])
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Compile()
{	;https://www.autohotkey.com/boards/viewtopic.php?f=86&t=90196&p=398198#p398198
	local v_TempOutStr := "" ;, v_TempOutStr2 := "", v_TempOutStr3 := ""
	
	SplitPath(A_AhkPath, , &v_TempOutStr)
	v_TempOutStr .= "\" . "Compiler" . "\" 
	Switch V1_A_ThisMenu, false
	{
		;Case TransA["Standard executable (Ahk2Exe.exe)"]:
		Case "AhkBitSubmenu":
		if (V1_A_ThisMenuItem = "64-bit")
		{
			if (FileExist(v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . "." . "exe"))
				V1_FileDelete(v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . "." . "exe")
			V1_RunWait(v_TempOutStr . "Ahk2Exe.exe" . A_Space . "/in"       . A_Space . v_ScriptDir . "\" . A_ScriptName . A_Space . "/out"      . A_Space . v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . "." . "exe" . A_Space . "/icon"     . A_Space . v_ScriptDir . "\" . AppIcon . A_Space . "/bin"      . A_Space . "`"" . v_TempOutStr . "Unicode 64-bit.bin" . "`"" . A_Space . "/cp"       . A_Space . "65001" . A_Space . "/compress" . A_Space . "0")	;Unicode (UTF-8) ;. A_Space . "/ahk"      . A_Space . """" . v_TempOutStr . "\" . "AutoHotkey.exe" . """" ;not clear yet when this option should be applied
			if (!V1_ErrorLevel)		
				V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The executable file is prepared by Ahk2Exe, but not compressed:"] . "`n`n" . v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . ".exe" . "`n`n" . "/bin" . ":" . A_Space . "Unicode 64-bit.bin" . A_Space . "cp:" . A_Space . "65001" . A_Space . "(Unicode (UTF-8))" . "`n" . TransA["Built with Autohotkey.exe version"] . ":" . A_Space . A_AhkVersion)
		}
		if (V1_A_ThisMenuItem = "32-bit")
		{
			if (FileExist(v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . "." . "exe"))
				V1_FileDelete(v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . "." . "exe")
			V1_RunWait(v_TempOutStr . "Ahk2Exe.exe" . A_Space . "/in"       . A_Space . v_ScriptDir . "\" . A_ScriptName . A_Space . "/out"      . A_Space . v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . "." . "exe" . A_Space . "/icon"     . A_Space . v_ScriptDir . "\" . AppIcon . A_Space . "/bin"      . A_Space . "`"" . v_TempOutStr . "Unicode 32-bit.bin" . "`"" . A_Space . "/cp"       . A_Space . "65001" . A_Space . "/compress" . A_Space . "0")	;Unicode (UTF-8) ;. A_Space . "/ahk"      . A_Space . """" . v_TempOutStr . "\" . "AutoHotkey.exe" . """" ;not clear yet when this option should be applied
			if (!V1_ErrorLevel)		
				V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The executable file is prepared by Ahk2Exe, but not compressed:"] . "`n`n" . v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . ".exe" . "`n`n" . "/bin" . ":" . A_Space . "Unicode 32-bit.bin" . A_Space . "cp:" . A_Space . "65001" . A_Space . "(Unicode (UTF-8))" . "`n" . TransA["Built with Autohotkey.exe version"] . ":" . A_Space . A_AhkVersion)
		}
		Case "UpxBitSubmenu":
		if (V1_A_ThisMenuItem = "64-bit")
		{
			if (FileExist(v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . "." . "exe"))
				V1_FileDelete(v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . "." . "exe")
			V1_RunWait(v_TempOutStr . "Ahk2Exe.exe" . A_Space . "/in"   	. A_Space . v_ScriptDir . "\" . A_ScriptName . A_Space . "/out"  	. A_Space . v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . "." . "exe" . A_Space . "/icon" 	. A_Space . v_ScriptDir . "\" . AppIcon . A_Space . "/bin"      . A_Space . "`"" . v_TempOutStr . "Unicode 64-bit.bin" . "`"" . A_Space . "/cp"   	. A_Space . "65001" . A_Space . "/compress" 	. A_Space . "2")	;Unicode (UTF-8) ;. A_Space . "/ahk"      . A_Space . """" . v_TempOutStr . "\" . "AutoHotkey.exe" . """" ;not clear yet when this option should be applied
			if (!V1_ErrorLevel)		
				V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The executable file is prepared by Ahk2Exe and compressed by upx.exe:"] . "`n`n" . v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . ".exe" . "`n`n" . "/bin" . ":" . A_Space . "Unicode 64-bit.bin" . A_Space . "cp:" . A_Space . "65001" . A_Space . "(Unicode (UTF-8))" . "`n" . TransA["Built with Autohotkey.exe version"] . ":" . A_Space . A_AhkVersion)
		}
		if (V1_A_ThisMenuItem = "32-bit")
		{
			if (FileExist(v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . "." . "exe"))
				V1_FileDelete(v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . "." . "exe")
			V1_RunWait(v_TempOutStr . "Ahk2Exe.exe" . A_Space . "/in"   	. A_Space . v_ScriptDir . "\" . A_ScriptName . A_Space . "/out"  	. A_Space . v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . "." . "exe" . A_Space . "/icon" 	. A_Space . v_ScriptDir . "\" . AppIcon . A_Space . "/bin"      . A_Space . "`"" . v_TempOutStr . "Unicode 32-bit.bin" . "`"" . A_Space . "/cp"   	. A_Space . "65001" . A_Space . "/compress" 	. A_Space . "2")	;Unicode (UTF-8) ;. A_Space . "/ahk"      . A_Space . """" . v_TempOutStr . "\" . "AutoHotkey.exe" . """" ;not clear yet when this option should be applied
			if (!V1_ErrorLevel)		
				V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The executable file is prepared by Ahk2Exe and compressed by upx.exe:"] . "`n`n" . v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . ".exe" . "`n`n" . "/bin" . ":" . A_Space . "Unicode 32-bit.bin" . A_Space . "cp:" . A_Space . "65001" . A_Space . "(Unicode (UTF-8))" . "`n" . TransA["Built with Autohotkey.exe version"] . ":" . A_Space . A_AhkVersion)
		}
		Case "MpressBitSubmenu":
		if (V1_A_ThisMenuItem = "64-bit")
		{
			if (FileExist(v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . "." . "exe"))
				V1_FileDelete(v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . "." . "exe")
			V1_RunWait(v_TempOutStr . "Ahk2Exe.exe" . A_Space . "/in" . A_Space . v_ScriptDir . "\" . A_ScriptName . A_Space . "/out" . A_Space . v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . "." . "exe" . A_Space . "/icon" . A_Space . v_ScriptDir . "\" . AppIcon . A_Space . "/bin"      . A_Space . "`"" . v_TempOutStr . "Unicode 64-bit.bin" . "`"" . A_Space . "/cp"   	. A_Space . "65001" . A_Space . "/compress" . A_Space . "1")	;Unicode (UTF-8) ;. A_Space . "/ahk"      . A_Space . """" . v_TempOutStr . "\" . "AutoHotkey.exe" . """" ;not clear yet when this option should be applied
			if (!V1_ErrorLevel)
				V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The executable file is prepared by Ahk2Exe and compressed by mpress.exe:"] . "`n`n" . v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . ".exe" . "`n`n" . "/bin" . ":" . A_Space . "Unicode 64-bit.bin" . A_Space . "cp:" . A_Space . "65001" . A_Space . "(Unicode (UTF-8))" . "`n" . TransA["Built with Autohotkey.exe version"] . ":" . A_Space . A_AhkVersion)
		}
		if (V1_A_ThisMenuItem = "32-bit")
		{
			if (FileExist(v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . "." . "exe"))
				V1_FileDelete(v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . "." . "exe")
			V1_RunWait(v_TempOutStr . "Ahk2Exe.exe" . A_Space . "/in" . A_Space . v_ScriptDir . "\" . A_ScriptName . A_Space . "/out" . A_Space . v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . "." . "exe" . A_Space . "/icon" . A_Space . v_ScriptDir . "\" . AppIcon . A_Space . "/bin"      . A_Space . "`"" . v_TempOutStr . "Unicode 32-bit.bin" . "`"" . A_Space . "/cp"   	. A_Space . "65001" . A_Space . "/compress" . A_Space . "1")	;Unicode (UTF-8) ;. A_Space . "/ahk"      . A_Space . """" . v_TempOutStr . "\" . "AutoHotkey.exe" . """" ;not clear yet when this option should be applied
			if (!V1_ErrorLevel)
				V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The executable file is prepared by Ahk2Exe and compressed by mpress.exe:"] . "`n`n" . v_ScriptDir . "\" . SubStr(A_ScriptName, 1, -4) . ".exe" . "`n`n" . "/bin" . ":" . A_Space . "Unicode 32-bit.bin" . A_Space . "cp:" . A_Space . "65001" . A_Space . "(Unicode (UTF-8))" . "`n" . TransA["Built with Autohotkey.exe version"] . ":" . A_Space . A_AhkVersion)
		}
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ReloadApplication(params*)	;ItemName, ItemPos, MenuName
{
	global ;assume-global mode

	if (WinExist("ahk_id" HS3GuiHwnd) or WinExist("ahk_id" HS4GuiHwnd))
	{
		V1_MsgBox("36", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["question"], TransA["Are you sure you want to reload this application now?"] . "`n" . TransA["(Current configuration will be saved befor reload takes place)."])
		if (V1_MsgResult = "Yes")
		{
			F_SaveGUIPos()
			ini_GuiReload := true
			V1_IniWrite(ini_GuiReload, ini_HADConfig, "GraphicalUserInterface", "GuiReload")
			Switch V1_A_ThisMenuItem, false
			{
				Case TransA["Reload in default mode"]:
				Switch A_IsCompiled, false
				{
					Case true:	V1_Run(A_ScriptFullPath . A_Space . "/r")
					Case false:		Reload()
				}
				Case TransA["Reload in silent mode"]:
				Switch A_IsCompiled, false
				{
					Case true:	V1_Run(A_ScriptFullPath . A_Space . "l")
					Case false: 		V1_Run(A_AhkPath . A_Space . "`"" . A_ScriptFullPath . "`"" . A_Space . "l")	;double quotes ("") are necessary to escape " and to run script if its path contains space.
				}
				Default:	;when button was pressed "Download repository version"
				Switch A_IsCompiled, false
				{
					Case true:	V1_Run(A_ScriptFullPath . A_Space . "/r")
					Case false: 		Reload()
				}
			}
			try	;if no try, some warnings are still catched; with try no more warnings
				ExitApp(0)
		}
		if (V1_MsgResult = "No")
			return
	}
	else	;source of event: SysTray
	{
		Switch params[1], false
		{
			Case TransA["Reload in silent mode"]:
				Switch A_IsCompiled, false
				{
					Case true:	V1_Run(A_ScriptFullPath . A_Space . "l")
					Case false: 		V1_Run(A_AhkPath . A_Space . "`"" . A_ScriptFullPath . "`"" . A_Space . "l")	;double quotes ("") are necessary to escape " and to run script if its path contains space.
				}
			Default:	;if params[1] = ""
				Switch A_IsCompiled, false
				{
					Case true:	V1_Run(A_ScriptFullPath . A_Space . "/r")
					Case false: 		Reload()
				}
		}
		try	;if no try, some warnings are still catched; with try no more warnings
			ExitApp(0)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Exit()
{
	global ;assume-global mode
	V1_MsgBox("36", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["question"], TransA["Are you sure you want to exit this application now?"])
	if (V1_MsgResult = "Yes")
		ExitApp(0) ;Zero is traditionally used to indicate success.
	if (V1_MsgResult = "No")
		return
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ToggleLibraryTips()
{
	global ;assume-global mode of operation
	local v_LibraryFlag := 0 
	
	V1_Menu("ToggleLibTrigTipsSubmenu", "ToggleCheck", V1_A_ThisMenuItem)
	v_LibraryFlag := V1_IniRead(ini_HADConfig, "ShowTipsLibraries", V1_A_ThisMenuItem)
	v_LibraryFlag := !(v_LibraryFlag)
	V1_IniWrite(v_LibraryFlag, ini_HADConfig, "ShowTipsLibraries", V1_A_ThisMenuItem)
	F_ValidateIniLibSections()
	F_RefreshTips()

	if (v_LibraryFlag)
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Triggerstring tips have been loaded from the following library file to memory:"] . "`n`n" . V1_A_ThisMenuItem)
	}
	else
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Triggerstring tips related to the following library file have been unloaded from memory:"] . "`n`n" . V1_A_ThisMenuItem)
	}
}
; ------------------------------------------------------------------------------------------------------------------------------------
HS3GuiContextMenu(GuiHwnd, CtrlHwnd, EventInfo, IsRightClick, X, Y)
{
	global ;assume-global mode 
	if (CtrlHwnd != IdListView1)
		return
	V1_Menu("ListView1_ContextMenu", "Show", X, Y)
}
; ------------------------------------------------------------------------------------------------------------------------------------
HideTrayTip() 
{
    TrayTip()  ; Attempt to hide it the normal way.
    if SubStr(A_OSVersion, 1, 3) = "10." 
	{
        V1_Menu("Tray", "NoIcon")
        Sleep(200)  ; It may be necessary to adjust this sleep.
        V1_Menu("Tray", "Icon")
    }
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
