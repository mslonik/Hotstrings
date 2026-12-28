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
F_AppStats()
{
	global	;assume-global mode of operation
	local	TimeNow := A_Now, HowManyHours := TimeNow, HowManyMinutes := TimeNow
	HowManyHours := DateDiff((HowManyHours != "" ? HowManyHours : A_Now), (AppStartTime != "" ? AppStartTime : A_Now), "Hours")
	HowManyMinutes := DateDiff((HowManyMinutes != "" ? HowManyMinutes : A_Now), (AppStartTime != "" ? AppStartTime : A_Now), "Minutes")
	V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Application statistics"] . ":" . "`n`n" . TransA["Start-up time"] . A_Tab . A_Tab . A_Tab . SubStr(AppStartTime, 1, 4) . "-" . SubStr(AppStartTime, 5, 2) . "-" . SubStr(AppStartTime, 7, 2) . A_Space . SubStr(AppStartTime, 9, 2) . ":" . SubStr(AppStartTime, 11, 2) . "`n" . TransA["Current time"]  . A_Tab . A_Tab . A_Tab . SubStr(TimeNow, 1, 4) . "-" . SubStr(TimeNow, 5, 2) . "-" . SubStr(TimeNow, 7, 2) . A_Space . SubStr(TimeNow, 9, 2) . ":" . SubStr(TimeNow, 11, 2) . "`n" . TransA["Application has been running since"] . A_Tab . HowManyHours . A_Space . "[h]" . A_Space . TransA["or"] . A_Space . HowManyMinutes . A_Space . "[min.]" . "`n`n" . TransA["Number of loaded d(t, o, h)"] . A_Tab . A_Tab . v_TotalHotstringCnt . "`n" . TransA["Number of fired hotstrings"]  . A_Tab . A_Tab . v_LogCounter . "`n" . TransA["Cumulative gain [characters]"] . A_Tab . v_CntCumGain . "`n" . TransA["Logging of d(t, o, h)"] . A_Tab . A_Tab . (ini_THLog ? TransA["yes"] : TransA["no"]))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ToggleTt()
{
	global	;assume-global mode of operation
	ini_TTTtEn := !ini_TTTtEn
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
	V1_Run("https://www.autohotkey.com/docs/Hotstrings.htm")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_TrayExit()
{
	ExitApp(2)	;2 = by Tray
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SuspendTipsAndHotkeys(parameter*)	;F10
{
	global	;assume-global mode: v_InputH
	static	PreviousState := true

	Switch parameter[1], false
	{
		Case "enable":
		EnableTipsAndHotkeys:
			v_InputH.Start()
			F_SuspendAllTips(true, false)	;enable all triggerstring tips
			F_SwitchHotstrings("enabled")
			Switch WhichGuiEnable := F_WhichGui(), false	;Disable all GuiControls for time of adding / editing of d(t, o, h)	
			{
				Case "HS3":	F_GuiHS3_EnDis("Enable")
				Case "HS4": 	F_GuiHS4_EnDis("Enaable")
			}
			Hotstring("Reset")
			v_InputString := ""
			V1_Menu("Tray", "UnCheck", TransA["Suspend Hotstrings and all tips"] . "`tF10")
			V1_Menu("AppSubmenu", "UnCheck", TransA["Suspend Hotstrings and all tips"] . "`tF10")
			V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Hotstring definitions are now ACTIVE."] . "`n`n" . TransA["It means triggerstring tips state is restored and hotstring definitions will be triggered as usual."])

		Case "disable":
		DisableTipsAndHotkeys:
			v_InputH.Stop()
			F_SuspendAllTips(false, false)	;disable all triggerstring tips
			F_DestroyTriggerstringTips(ini_TTCn)
			F_SwitchHotstrings("disabled")
			Switch WhichGuiEnable := F_WhichGui(), false	;Disable all GuiControls for time of adding / editing of d(t, o, h)	
			{
				Case "HS3":	F_GuiHS3_EnDis("Disable")
				Case "HS4": 	F_GuiHS4_EnDis("Disable")
			}
			V1_Menu("Tray", "Check", TransA["Suspend Hotstrings and all tips"] . "`tF10")
			V1_Menu("AppSubmenu", "Check", TransA["Suspend Hotstrings and all tips"] . "`tF10")
			V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Hotstring definitions are now SUSPENDED."] . "`n`n" . TransA["It means other script threads are still running. Triggerstring tips are off for your convenience."])

		Default:	;including "toggle"
			PreviousState := !PreviousState
			if (PreviousState)
			{
				Goto("EnableTipsAndHotkeys")
				Return
			}
			else
			{
				Goto("DisableTipsAndHotkeys")
				Return
			}
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SuspendAllTips(AllTipsState, MsgBoxState)	;F11
{
	global	;assume global mode
	static	temp_ini_OHTtEn := true	;set of variables to store in memory state of variables
		,	temp_ini_UHTtEn := true
		,	temp_ini_TTTtEn := true
		,	PreviousState := true

	Switch AllTipsState, false
	{
		Case true:	;enable previously disabled tooltips
		enable:
			if (temp_ini_OHTtEn)
				ini_OHTtEn := true
			if (temp_ini_UHTtEn)
				ini_UHTtEn := true
			if (temp_ini_TTTtEn)
				ini_TTTtEn := true
			Hotstring("Reset")
			v_InputString := ""
			V1_Menu("Tray", "UnCheck", TransA["Suspend all tips"] . "`tF11")
			V1_Menu("AppSubmenu", "UnCheck", TransA["Suspend all tips"] . "`tF11")
			if (MsgBoxState)
				V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["All tips (e.g. triggerstring tips, tips displayed after definition is completed, udno) are now ACTIVE."] . "`n`n" . TransA["Hotstring definitions are still active."])

		Case false: 	;disable tooltips
		disable:
			temp_ini_OHTtEn := ini_OHTtEn
		,	temp_ini_UHTtEn := ini_UHTtEn
		,	temp_ini_TTTtEn := ini_TTTtEn

			if (ini_OHTtEn)	;Ordinary Hotstring Triggerstring tip Enable
				ini_OHTtEn := false
			if (ini_UHTtEn)	;Undid Hotstring Triggerstring tip Enable
				ini_UHTtEn := false
			if (ini_TTTtEn)	;Triggerstring Tips Enable
				ini_TTTtEn := false
			F_DestroyTriggerstringTips(ini_TTCn)
			V1_Menu("Tray", "Check", TransA["Suspend all tips"] . "`tF11")
			V1_Menu("AppSubmenu", "Check", TransA["Suspend all tips"] . "`tF11")
			if (MsgBoxState)
				V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["All tips (e.g. triggerstring tips, tips displayed after definition is completed, udno) are now SUSPENDED."] . "`n`n" . TransA["Hotstring definitions are still active."])
		Default:		;including "toggle"
			PreviousState := !PreviousState
			if (PreviousState)
			{
				Goto("enable")
				Return
			}
			else
			{
				Goto("disable")
				Return
			}
	}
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
			V1_MsgBox("68", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Information"], TransA["The icon file"] . ":" . "`n`n" . AppIcon . "`n`n" . TransA["doesn't exist in application folder"] . "." . A_Space . TransA["Would you like to download the icon file?"] . "`n`n" . TransA["If you answer `"Yes`", the icon file will be downloaded. If you answer `"No`", the default AutoHotkey icon will be used."])
			if (V1_MsgResult = "Yes")
			{
				V1_URLDownloadToFile("https://raw.githubusercontent.com/mslonik/Hotstrings/master/hotstrings.ico", AppIcon)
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
		V1_Menu("Tray", "Add", TransA["Suspend Hotstrings and all tips"] . "`tF10", "F_SuspendTipsAndHotkeys")
		V1_Menu("Tray", "Add", TransA["Suspend all tips"] . "`tF11", "F_SuspendAllTips")
		V1_Menu("Tray", "Add", TransA["Exit application"], "F_TrayExit")

		Case "":
			V1_Menu("Tray", "NoStandard")	; remove all the rest of standard tray menu
			; OutputDebug, % "AppIcon:" . AppIcon . "`n" . "v_ScriptDir:" . A_Tab . v_ScriptDir .  "`n" . "A_WorkingDir:" . A_Tab . A_WorkingDir . "`n" . "FileExist(AppIcon):" . A_Tab . FileExist(AppIcon) . "`n"
			if (!FileExist(AppIcon)) and (!A_IsCompiled)				; if the file is compiled, then icon is inside of .exe file.
			{
				V1_MsgBox("68", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Information"], TransA["The icon file"] . ":" . "`n`n" . AppIcon . "`n`n" . TransA["doesn't exist in application folder"] . "." . A_Space . TransA["Would you like to download the icon file?"] . "`n`n" . TransA["If you answer `"Yes`", the icon file will be downloaded. If you answer `"No`", the default AutoHotkey icon will be used."])
				if (V1_MsgResult = "Yes")
				{
					; OutputDebug, % "AppIcon:" . A_Tab . AppIcon
					V1_URLDownloadToFile("https://raw.githubusercontent.com/mslonik/Hotstrings/master/hotstrings.ico", AppIcon)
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
			V1_Menu("Tray", "Add", TransA["Suspend Hotstrings and all tips"] . "`tF10", "F_SuspendTipsAndHotkeys")
			V1_Menu("Tray", "Add", TransA["Suspend all tips"] . "`tF11", "F_SuspendAllTips")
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
F_MenuLogEnDis()
{
	global	;assume-global mode
	static OneTimeMemory := true
	
	if (OneTimeMemory)
	{
		if (ini_THLog)
			V1_Menu("SubmenuLog", "Check", TransA["enable"])
		else
			V1_Menu("SubmenuLog", "Check", TransA["disable"])
		OneTimeMemory := false
	}
	else
	{
		ini_THLog := !(ini_THLog)
		if (ini_THLog)
		{
			V1_Menu("SubmenuLog", "Check", TransA["enable"])
			V1_Menu("SubmenuLog", "UnCheck", TransA["disable"])
		}
		else
		{
			V1_Menu("SubmenuLog", "Check", TransA["disable"])
			V1_Menu("SubmenuLog", "UnCheck", TransA["enable"])
		}
		V1_IniWrite(ini_THLog, ini_HADConfig, "Configuration", "THLog")
	}
	if (ini_THLog) ;If logging is enabled, prepare new folder and create file named as specified in the following pattern.
	{	
		v_LogFileName := v_ScriptDir . "\" . "Log" . "\" . A_YYYY . A_MM . A_DD . "_" . "HotstringsLog" . ".txt"
		V1_FileAppend("--------------------------------------------------------------------------------------------------------------" . "`n" . "hh:mm:ss" . "|" . "hotstring counter" . "|" . "entered triggerstring" . "|" . "trigger" . "|" . "triggerstring options" . "|" . "hotstring" . "|" . "gain" . "|" . "cumulative gain" . "|" . "`n", v_LogFileName, "UTF-8")	; amount of "-" characters as for mono typeface (Courier)
		V1_FileAppend(A_Hour . ":" . A_Min . ":" . A_Sec . "|" . A_Space . SubStr(A_ScriptName, 1, -4) . A_Space . TransA["started"] . "." . "`n", v_LogFileName)
	}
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
					V1_FileCreateShortcut(Target, LinkFile_SM, WorkingDir, Args_SM, Description, "A_ScriptFullPath", "h", "", "7")	;h = shortcut: Ctrl + Shift + h, 7 = Minimized
				else 
					V1_FileCreateShortcut(Target, LinkFile_DM, WorkingDir, Args_DM, Description, IconFile, "h", "", "7")	;h = shortcut: Ctrl + Shift + h, 7 = Minimized
			}
			Catch
			{
				V1_MsgBox("16", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Error"], A_ThisFunc . A_Space . TransA["Something went wrong with link file (.lnk) creation"] . ":" . A_Space . V1_ErrorLevel)
			}
			F_WhichGui()
			if (!V1_ErrorLevel)
				V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Link file (.lnk) was created in AutoStart folder"] . ":" . "`n`n" . A_Startup . "\" . SubStr(A_ScriptName, 1, -4) . "_DM" . "." . "lnk" . "," . A_Space . TransA["Default mode"])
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
				V1_MsgBox("16", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Error"], A_ThisFunc . A_Space . TransA["Something went wrong with link file (.lnk) creation"] . ":" . A_Space . V1_ErrorLevel)
			}
			F_WhichGui()
			if (!V1_ErrorLevel)
				V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Link file (.lnk) was created in AutoStart folder"] . ":" . "`n`n" . A_Startup . "\" . SubStr(A_ScriptName, 1, -4) . "_SM" . "." . "lnk" . "," . A_Space . TransA["Silent mode"])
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
	
	if (ini_ShowTipsLib.Count)
	{
		V1_Menu("ToggleLibTrigTipsSubmenu", "UseErrorLevel")
		V1_Menu("ToggleLibTrigTipsSubmenu", "Delete")	;try to delete: if it's not yet created, will return V1_ErrorLevel = 1
		if (V1_ErrorLevel)	;V1_ErrorLevel = 1 = impossible to delete = do not exists yet
		{
			for key, value in ini_ShowTipsLib
			{
				V1_Menu("ToggleLibTrigTipsSubmenu", "Add", key, "F_ToggleLibraryTips")
				if (ini_LoadLib[key])
				{
					if (value)
						V1_Menu("ToggleLibTrigTipsSubmenu", "Check", key)
					else
						V1_Menu("ToggleLibTrigTipsSubmenu", "UnCheck", key)
				}
				else
					V1_Menu("ToggleLibTrigTipsSubmenu", "Disable", key)
			}
			V1_Menu(TransA["No libraries have been found!"], "UseErrorLevel")	;check if this menu exists
			if (!V1_ErrorLevel)
				V1_Menu("ToggleLibTrigTipsSubmenu", "Delete", TransA["No libraries have been found!"])	;if exists, delete it
			V1_Menu("LibrariesSubmenu", "Add", TransA["Enable/disable triggerstring tips"], ":ToggleLibTrigTipsSubmenu")
		}
		else		;recreate menu and shift it to correct position
		{
			for key, value in ini_ShowTipsLib
			{
				V1_Menu("ToggleLibTrigTipsSubmenu", "Add", key, "F_ToggleLibraryTips")
				if (ini_LoadLib[key])
				{
					if (value)
						V1_Menu("ToggleLibTrigTipsSubmenu", "Check", key)
					else
						V1_Menu("ToggleLibTrigTipsSubmenu", "UnCheck", key)
				}
				else
					V1_Menu("ToggleLibTrigTipsSubmenu", "Disable", key)
			}
			V1_Menu(TransA["No libraries have been found!"], "UseErrorLevel")	;check if this menu exists
			if (!V1_ErrorLevel)
				V1_Menu("ToggleLibTrigTipsSubmenu", "Delete", TransA["No libraries have been found!"])	;if exists, delete it
			
			V1_Menu("LibrariesSubmenu", "Delete", "2&")	;delete separator line
			V1_Menu("LibrariesSubmenu", "Insert", TransA["Visit public libraries webpage"], TransA["Enable/disable triggerstring tips"], ":ToggleLibTrigTipsSubmenu")
			V1_Menu("LibrariesSubmenu", "Insert", TransA["Visit public libraries webpage"])	;separator line
		}
	}
	else
	{
		V1_Menu("ToggleLibTrigTipsSubmenu", "Add", TransA["No libraries have been found!"], "F_ToggleLibraryTips")
		V1_Menu("LibrariesSubmenu", "Add", TransA["Enable/disable triggerstring tips"], ":ToggleLibTrigTipsSubmenu")
	}
	V1_Menu("ToggleLibTrigTipsSubmenu", "UseErrorLevel", "OFF")	;This setting is global, meaning it affects all menus, not just MenuName.
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_RefreshListOfLibraries()
{
	global	;assume-global mode of operation
	local key := "", value := 0
	
	if (ini_LoadLib.Count)
	{ 
		V1_Menu("EnDisLib", "UseErrorLevel")
		V1_Menu("EnDisLib", "Delete")	;try to delete: if it's not yet created, will return V1_ErrorLevel = 1
		if (V1_ErrorLevel)	;V1_ErrorLevel = 1 = impossible to delete = do not exists yet
		{
			for key, value in ini_LoadLib
			{
				V1_Menu("EnDisLib", "Add", key, "F_ToggleLibrary")
				if (value)
					V1_Menu("EnDisLib", "Check", key)
				else
					V1_Menu("EnDisLib", "UnCheck", key)
			}
			V1_Menu(TransA["No libraries have been found!"], "UseErrorLevel")
			if (!V1_ErrorLevel)
				V1_Menu("EnDisLib", "Delete", TransA["No libraries have been found!"])	;if exists, delete it
			V1_Menu("LibrariesSubmenu", "Add", TransA["Enable/disable libraries"], ":EnDisLib")
		}
		else	;recreate menu and shift it to correct position
		{
			for key, value in ini_LoadLib
			{
				V1_Menu("EnDisLib", "Add", key, "F_ToggleLibrary")
				if (value)
					V1_Menu("EnDisLib", "Check", key)
				else
					V1_Menu("EnDisLib", "UnCheck", key)
			}
			V1_Menu(TransA["No libraries have been found!"], "UseErrorLevel")
			if (!V1_ErrorLevel)
				V1_Menu("EnDisLib", "Delete", TransA["No libraries have been found!"])	;if exists, delete it
			V1_Menu("LibrariesSubmenu", "Insert", TransA["Enable/disable triggerstring tips"], TransA["Enable/disable libraries"], ":EnDisLib")
		}
	}
	else
	{
		V1_Menu("EnDisLib", "Add", TransA["No libraries have been found!"], "F_ToggleLibrary")
		V1_Menu("LibrariesSubmenu", "Add", TransA["Enable/disable libraries"], ":EnDisLib")
	}
	V1_Menu("EnDisLib", "UseErrorLevel", "OFF")	;This setting is global, meaning it affects all menus, not just MenuName.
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

	if (v_LibraryFlag)
	{
		F_LoadTriggTipsFromFile(V1_A_ThisMenuItem)	
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Triggerstring tips have been loaded from the following library file to memory:"] . "`n`n" . V1_A_ThisMenuItem)
	}
	else
	{
		F_UnloadTriggTipsFromMemory(V1_A_ThisMenuItem)
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Triggerstring tips related to the following library file have been unloaded from memory:"] . "`n`n" . V1_A_ThisMenuItem)
	}

	F_Sort_a_Triggers(&a_Combined, ini_TipsSortAlphabetically, ini_TipsSortByLength)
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
F_MenuTriggerRWin()
{
	global	;assume-global mode of operation

	if (V1_A_ThisMenuItem) ;if user selected menu, then toggle, so if this function is called from within script, this statement isn't true
	{
		ini_RWin_EndChar := !ini_RWin_EndChar
		V1_IniWrite(ini_RWin_EndChar, ini_HADConfig, "Configuration", "RWin_EndChar")
	}	
	if (ini_RWin_EndChar)
	{
		V1_Menu("Configuration", "Check", TransA["Key to trigger definition"] . "`t" . TransA["Right Windows Key"])
		V1_Hotkey("~RWin", "F_ProcessRWin", "On")
	}	
	else
	{
		V1_Menu("Configuration", "UnCheck", TransA["Key to trigger definition"] . "`t" . TransA["Right Windows Key"])
		V1_Hotkey("~RWin", "F_ProcessRWin", "Off")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
