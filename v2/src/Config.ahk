F_Read_IniParam(&IniParam, IniFilename, Section, Parameter)
{
	global	;assume-global mode
	local	temp := ""

	temp := V1_IniRead(IniFilename, Section, Parameter)
	if (temp != "ERROR") and (temp != "")
	{
		IniParam := temp
		return "correct"
	}	

	if (temp = "ERROR")
	{
		V1_MsgBox(c_MB_I_Exclamation, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Problem with reading parameter"] . A_Space . Parameter . A_Space . TransA["from the file"] . "`n" . IniFilename . "`n`n" . TransA["ERROR was read"] . "`n" . TransA["Parameter is missing within Config.ini or file is corrupted."])
		return "ERROR"
	}
	if (temp = "")
	{
		V1_MsgBox(c_MB_I_Exclamation, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Problem with reading parameter"] . A_Space . Parameter . A_Space . TransA["from the file"] . "`n" . IniFilename . "`n`n" . TransA["Parameter has no value."])
		return ""
	}	
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_DetermineMonitors()	; Multi monitor environment, initialization of monitor width and height parameters
{
	global	;assume-global mode
	local	NoOfMonitors := 0
		,	Temp := 0, TempLeft := 0, TempRight := 0, TempTop := 0, TempBottom := 0, TempWidth := 0, TempHeight := 0
		,	Left := 0, Right := 0, Top := 0, Bottom := 0, Width := 0, Height := 0
	
	MonitorCoordinates := Map() ;global variable
	
	NoOfMonitors := V1_SysGet("MonitorCount")
	Loop NoOfMonitors
	{
		V1_P := V1_Monitor(A_Index), TempLeft := V1_P.Left, TempRight := V1_P.Right, TempTop := V1_P.Top, TempBottom := V1_P.Bottom
		MonitorCoordinates[A_Index] 			:= {}
,		MonitorCoordinates[A_Index].Left 		:= TempLeft
,		MonitorCoordinates[A_Index].Right 		:= TempRight
,		MonitorCoordinates[A_Index].Top 		:= TempTop
,		MonitorCoordinates[A_Index].Bottom 	:= TempBottom
,		MonitorCoordinates[A_Index].Width 		:= TempRight - TempLeft
,		MonitorCoordinates[A_Index].Height	 	:= TempBottom - TempTop
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadGUIstatic()
{
	global	;assume-global mode
	local	ini_ReadTemp := 0
	ini_SWPos 	:= {X: 0, Y: 0, W: 0, H: 0} ;at the moment associative arrays are not supported in AutoHotkey as parameters of Commands
	ini_ReadTemp := V1_IniRead(ini_HADConfig, "StaticTriggerstringHotstring", "SWPosX", A_Space)
	if (ini_ReadTemp = "")	;thanks to this trick existing Config.ini do not have to be erased if new configuration parameters are added.
		V1_IniWrite(ini_ReadTemp, ini_HADConfig, "StaticTriggerstringHotstring", "SWPosX")
	ini_SWPos.X := ini_ReadTemp
	ini_ReadTemp := V1_IniRead(ini_HADConfig, "StaticTriggerstringHotstring", "SWPosY", A_Space)
	if (ini_ReadTemp = "")	;thanks to this trick existing Config.ini do not have to be erased if new configuration parameters are added.
		V1_IniWrite(ini_ReadTemp, ini_HADConfig, "StaticTriggerstringHotstring", "SWPosY")
	ini_SWPos.Y := ini_ReadTemp
	ini_ReadTemp := V1_IniRead(ini_HADConfig, "StaticTriggerstringHotstring", "SWPosW", A_Space)
	if (ini_ReadTemp = "")	;thanks to this trick existing Config.ini do not have to be erased if new configuration parameters are added.
		V1_IniWrite(ini_ReadTemp, ini_HADConfig, "StaticTriggerstringHotstring", "SWPosW")
	ini_SWPos.W := ini_ReadTemp
	ini_ReadTemp := V1_IniRead(ini_HADConfig, "StaticTriggerstringHotstring", "SWPosH", A_Space)
	if (ini_ReadTemp = "")	;thanks to this trick existing Config.ini do not have to be erased if new configuration parameters are added.
		V1_IniWrite(ini_ReadTemp, ini_HADConfig, "StaticTriggerstringHotstring", "SWPosH")
	ini_SWPos.H := ini_ReadTemp
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Load_ini_Language()
{
	global	;assume global-mode
	ini_Language := V1_IniRead(ini_HADConfig, "GraphicalUserInterface", "Language", A_Space)	; Load from Config.ini file specific parameter: language into variable ini_Language, e.g. ini_Language = English.txt
	if (ini_Language = "")	;thanks to this trick existing Config.ini do not have to be erased if new configuration parameters are added.
	{
		ini_Language := "English.txt"
		V1_IniWrite(ini_Language, ini_HADConfig, "GraphicalUserInterface", "Language")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadConfiguration()
{
	global ;assume-global mode

	ini_SendLevel				:= 1			;SendLevel by default
	ini_SendLevel := V1_IniRead(ini_HADConfig, "Configuration", "SendLevel", A_Space)	;To store a blank value (empty string), specify % A_Space.
	if (ini_SendLevel = "")	;thanks to this trick existing Config.ini do not have to be erased if new configuration parameters are added.
	{
		ini_SendLevel := 1
		V1_IniWrite(ini_SendLevel, ini_HADConfig, "Configuration", "SendLevel")
	}

	ini_MinSendLevel			:= 1			;MinSendLevel (InputHook) by default
	ini_MinSendLevel := V1_IniRead(ini_HADConfig, "Configuration", "MinSendLevel", A_Space)	;To store a blank value (empty string), specify % A_Space.
	if (ini_MinSendLevel = "")	;thanks to this trick existing Config.ini do not have to be erased if new configuration parameters are added.
	{
		ini_MinSendLevel := 1
		V1_IniWrite(ini_MinSendLevel, ini_HADConfig, "Configuration", "MinSendLevel")
	}

	ini_CPDelay 				:= 300		;1-1000 [ms], default: 300
	ini_CPDelay := V1_IniRead(ini_HADConfig, "Configuration", "ClipBoardPasteDelay", A_Space)	;To store a blank value (empty string), specify % A_Space.
	if (ini_CPDelay = "")	;thanks to this trick existing Config.ini do not have to be erased if new configuration parameters are added.
	{
		ini_CPDelay := 300
		V1_IniWrite(ini_CPDelay, ini_HADConfig, "Configuration", "ClipBoardPasteDelay")
	}

	ini_HotstringUndo			:= true
	ini_HotstringUndo := V1_IniRead(ini_HADConfig, "Configuration", "HotstringUndo", A_Space)	;To store a blank value (empty string), specify % A_Space.
	if (ini_HotstringUndo = "")	;thanks to this trick existing Config.ini do not have to be erased if new configuration parameters are added.
	{
		ini_HotstringUndo 		:= true
		V1_Iniwrite(ini_HotstringUndo, ini_HADConfig, "Configuration", "HotstringUndo")
	}
	F_LoadTriggerKey()
	ini_ShowIntro				:= true
	ini_ShowIntro := V1_IniRead(ini_HADConfig, "Configuration", "ShowIntro", A_Space)	;To store a blank value (empty string), specify % A_Space.
	if (ini_ShowIntro = "")	;thanks to this trick existing Config.ini do not have to be erased if new configuration parameters are added.
	{
		ini_ShowIntro 			:= true
		V1_Iniwrite(ini_ShowIntro, ini_HADConfig, "Configuration", "ShowIntro")
	}
	ini_HK_Main				:= c_dHK_CallGUI	;set default (d) hotkey (HK) for calling main application GUI 
	ini_HK_Main := V1_IniRead(ini_HADConfig, "Configuration", "HK_Main", A_Space)	;To store a blank value (empty string), specify % A_Space.
	if (ini_HK_Main = "")	;thanks to this trick existing Config.ini do not have to be erased if new configuration parameters are added.
	{
		ini_HK_Main 			:= c_dHK_CallGUI
		V1_IniWrite(ini_HK_Main, ini_HADConfig, "Configuration", "HK_Main")
	}
	if (ini_HK_Main != "none")
	{
		V1_HotkeyIf(V1_NotSilent)
		V1_Hotkey(ini_HK_Main, "F_GUIInit", "On")
		V1_HotkeyIf()	;To turn off context sensitivity (that is, to make subsequently-created hotkeys work in all windows)
	}
	
	ini_HK_IntoEdit			:= c_dHK_CopyClip	;set default (d) hotkey (HK) for copying content of future hotstring
	ini_HK_IntoEdit := V1_IniRead(ini_HADConfig, "Configuration", "HK_IntoEdit", A_Space)	;To store a blank value (empty string), specify % A_Space.
	if (ini_HK_IntoEdit = "")	;thanks to this trick existing Config.ini do not have to be erased if new configuration parameters are added.
	{
		ini_HK_IntoEdit := c_dHK_CopyClip
		V1_IniWrite(ini_HK_IntoEdit, ini_HADConfig, "Configuration", "HK_IntoEdit")
	}
	
	ini_HK_UndoLH				:= c_dHK_UndoLH	;set default (d) hotkey (HK) for F_Undo
	ini_HK_UndoLH := V1_IniRead(ini_HADConfig, "Configuration", "HK_UndoLH", A_Space)	;To store a blank value (empty string), specify % A_Space.
	if (ini_HK_UndoLH = "")		;thanks to this trick existing Config.ini do not have to be erased if new configuration parameters are added.
	{
		ini_HK_UndoLH 			:= c_dHK_UndoLH	;set default (d) hotkey (HK) for F_Undo
		V1_IniWrite(ini_HK_UndoLH, ini_HADConfig, "Configuration", "HK_UndoLH")
	}
	if (ini_HK_UndoLH != "none")
		V1_Hotkey(ini_HK_UndoLH, "F_Undo", "On")

	ini_HK_ToggleTt			:= c_dHK_ToggleTt	; c (constant), d (default), HK = HotKey, ToggleTt = Toggle Triggerstring tips
	ini_HK_ToggleTt := V1_IniRead(ini_HADConfig, "Configuration", "HK_ToggleTt", A_Space)	;To store a blank value (empty string), specify % A_Space.
	if (ini_HK_ToggleTt = "")	;thanks to this trick existing Config.ini do not have to be erased if new configuration parameters are added.
	{
		ini_HK_ToggleTt 		:= c_dHK_ToggleTt
		V1_IniWrite(ini_HK_ToggleTt, ini_HADConfig, "Configuration", "HK_ToggleTt")
	}
	if (ini_HK_ToggleTt != "none")
     {
		V1_Hotkey(ini_HK_ToggleTt, "F_ToggleTt", "On")
          F_UpdateStateOfLockKeys(ini_HK_ToggleTt, ini_TTTtEn)
     }
	ini_THLog					:= false
	ini_THLog := V1_IniRead(ini_HADConfig, "Configuration", "THLog", A_Space)	;To store a blank value (empty string), specify % A_Space.
	if (ini_THLog = "")			;thanks to this trick existing Config.ini do not have to be erased if new configuration parameters are added.
	{
		ini_THLog 			:= false
		V1_IniWrite(ini_THLog, ini_HADConfig, "Configuration", "THLog")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadATStyling()
{
	global ;assume-global mode
	ini_ATBgrCol		:= "green"
,	ini_ATTyFaceCol	:= "black"
,	ini_ATTyFaceFont	:= "Consolas"
,	ini_ATTySize		:= 10
	
	ini_ATBgrCol := V1_IniRead(ini_HADConfig, "EvStyle_AT", "ATBackgroundColor", "green")
	if (!ini_ATBgrCol)
		ini_ATBgrCol := "green"
	if (ini_ATBgrCol = "custom")
		ini_ATBgrColCus := V1_IniRead(ini_HADConfig, "EvStyle_AT", "ATBackgroundColorCustom")
	ini_ATTyFaceCol := V1_IniRead(ini_HADConfig, "EvStyle_AT", "ATTypefaceColor", "black")
	if (!ini_ATTyFaceCol)
		ini_ATTyFaceCol := "black"
	if (ini_ATTyFaceCol = "custom")
		ini_ATTyFaceColCus := V1_IniRead(ini_HADConfig, "EvStyle_AT", "ATTypefaceColorCustom")
	ini_ATTyFaceFont := V1_IniRead(ini_HADConfig, "EvStyle_AT", "ATTypefaceFont", "Consolas")
	if (!ini_ATTyFaceFont)
		ini_ATTyFaceFont := "Consolas"
	ini_ATTySize := V1_IniRead(ini_HADConfig, "EvStyle_AT", "ATTypefaceSize", "10")
	if (!ini_ATTySize)
		ini_ATTySize := 10
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadHTStyling()
{
	global ;assume-global mode of operation
	ini_HTBgrCol		:= "yellow"
,	ini_HTTyFaceCol	:= "black"
,	ini_HTTyFaceFont	:= "Courier"
,	ini_HTTySize		:= 10
	
	ini_HTBgrCol := V1_IniRead(ini_HADConfig, "EvStyle_HT", "HTBackgroundColor", "yellow")
	if (!ini_HTBgrCol)
		ini_HTBgrCol := "yellow"
	if (ini_HTBgrCol = "custom")
		ini_HTBgrColCus := V1_IniRead(ini_HADConfig, "EvStyle_HT", "HTBackgroundColorCustom")
	ini_HTTyFaceCol := V1_IniRead(ini_HADConfig, "EvStyle_HT", "HTTypefaceColor", "black")
	if (!ini_HTTyFaceCol)
		ini_HTTyFaceCol := "black"
	if (ini_HTTyFaceCol = "custom")
		ini_HTTyFaceColCus := V1_IniRead(ini_HADConfig, "EvStyle_HT", "HTTypefaceColorCustom")
	ini_HTTyFaceFont := V1_IniRead(ini_HADConfig, "EvStyle_HT", "HTTypefaceFont", "Courier")
	if (!ini_HTTyFaceFont)
		ini_HTTyFaceFont := "Courier"
	ini_HTTySize := V1_IniRead(ini_HADConfig, "EvStyle_HT", "HTTypefaceSize", "10")
	if (!ini_HTTySize)
		ini_HTTySize := 10
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadUHStyling()
{
	global ;assume-global mode
	ini_UHBgrCol		:= "yellow"
,	ini_UHTyFaceCol	:= "black"
,	ini_UHTyFaceFont	:= "Courier"
,	ini_UHTySize		:= 10
	
	ini_UHBgrCol := V1_IniRead(ini_HADConfig, "EvStyle_UH", "UHBackgroundColor", "yellow")
	if (!ini_UHBgrCol)
		ini_UHBgrCol := "yellow"
	if (ini_UHBgrCol = "custom")
		ini_UHBgrColCus := V1_IniRead(ini_HADConfig, "EvStyle_UH", "UHBackgroundColorCustom")
	ini_UHTyFaceCol := V1_IniRead(ini_HADConfig, "EvStyle_UH", "UHTypefaceColor", "black")
	if (!ini_UHTyFaceCol)
		ini_UHTyFaceCol := "black"
	if (ini_UHTyFaceCol = "custom")
		ini_UHTyFaceColCus := V1_IniRead(ini_HADConfig, "EvStyle_UH", "UHTypefaceColorCustom")
	ini_UHTyFaceFont := V1_IniRead(ini_HADConfig, "EvStyle_UH", "UHTypefaceFont", "Courier")
	if (!ini_UHTyFaceFont)
		ini_UHTyFaceFont := "Courier"
	ini_UHTySize := V1_IniRead(ini_HADConfig, "EvStyle_UH", "UHTypefaceSize", "10")
	if (!ini_UHTySize)
		ini_UHTySize := 10
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadHMStyling()
{
	global ;assume-global mode
	ini_HMBgrCol		:= "white"
,	ini_HMTyFaceCol	:= "black"
,	ini_HMTyFaceFont	:= "Consolas"
,	ini_HMTySize		:= 10
	
	ini_HMBgrCol := V1_IniRead(ini_HADConfig, "EvStyle_HM", "HMBackgroundColor", "white")
	if (!ini_HMBgrCol)
		ini_HMBgrCol := "white"
	if (ini_HMBgrCol = "custom")
		ini_HMBgrColCus := V1_IniRead(ini_HADConfig, "EvStyle_HM", "HMBackgroundColorCustom")
	ini_HMTyFaceCol := V1_IniRead(ini_HADConfig, "EvStyle_HM", "HMTypefaceColor", "black")
	if (!ini_HMTyFaceCol)
		ini_HMTyFaceCol := "black"
	if (ini_HMTyFaceCol = "custom")
		ini_HMTyFaceColCus := V1_IniRead(ini_HADConfig, "EvStyle_HM", "HMTypefaceColorCustom")
	ini_HMTyFaceFont := V1_IniRead(ini_HADConfig, "EvStyle_HM", "HMTypefaceFont", "Consolas")
	if (!ini_HMTyFaceFont)
		ini_HMTyFaceFont := "Consolas"
	ini_HMTySize := V1_IniRead(ini_HADConfig, "EvStyle_HM", "HMTypefaceSize", "10")
	if (!ini_HMTySize)
		ini_HMTySize := 10
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadTTStyling()
{
	global ;assume-global mode of operation
	ini_TTBgrCol		:= "white"
,	ini_TTTyFaceCol	:= "black"
,	ini_TTTyFaceFont	:= "Consolas"
,	ini_TTTySize		:= 10
	
	ini_TTBgrCol := V1_IniRead(ini_HADConfig, "EvStyle_TT", "TTBackgroundColor", "white")
	if (!ini_TTBgrCol)
		ini_TTBgrCol := "white"
	if (ini_TTBgrCol = "custom")
		ini_TTBgrColCus := V1_IniRead(ini_HADConfig, "EvStyle_TT", "TTBackgroundColorCustom")
	ini_TTTyFaceCol := V1_IniRead(ini_HADConfig, "EvStyle_TT", "TTTypefaceColor", "black")
	if (!ini_TTTyFaceCol)
		ini_TTTyFaceCol := "black"
	if (ini_TTTyFaceCol = "custom")
		ini_TTTyFaceColCus := V1_IniRead(ini_HADConfig, "EvStyle_TT", "TTTypefaceColorCustom")
	ini_TTTyFaceFont := V1_IniRead(ini_HADConfig, "EvStyle_TT", "TTTypefaceFont", "Consolas")
	if (!ini_TTTyFaceFont)
		ini_TTTyFaceFont := "Consolas"
	ini_TTTySize := V1_IniRead(ini_HADConfig, "EvStyle_TT", "TTTypefaceSize", "10")
	if (!ini_TTTySize)
		ini_TTTySize := 10
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_DwnlUpdOnStart()	
{
	global	;assume-global mode
	ini_DownloadRepo := !ini_DownloadRepo
	V1_IniWrite(ini_DownloadRepo, ini_HADConfig, "Configuration", "DownloadRepo")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CheckUpdOnStart() 
{
	global	;assume-global mode
	ini_CheckRepo := !ini_CheckRepo
	V1_Iniwrite(ini_CheckRepo, ini_HADConfig, "Configuration", "CheckRepo")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_VerUpdDownload()	;button "Update now"; also at startup, if this option is switched on. The work itself: lib\Updater.ahk
{
	global	;assume-global mode
	static	IsRunning := false
	local	ServerVer := "", Problem := ""

	if (IsRunning)
		return
	if (A_IsCompiled)
		return F_TellAboutUpdate(F_Text("An executable file cannot be updated automatically. Update the script and convert it again: menu Application → Convert to executable (.exe)."), 48)
	if (T_Updater.IsGit(A_ScriptDir))
		return F_TellAboutUpdate(F_Text("This copy was made with Git. Please update it with Git, otherwise your changes could be lost:") . "`n`n" . A_ScriptDir, 48)
	ServerVer := F_ServerVersion()
	if (ServerVer = "")
		return F_TellAboutUpdate(F_Text("The last version could not be checked. Is there a connection to the Internet?"), 48)
	if (VerCompare(ServerVer, AppVersion) <= 0)
		return F_TellAboutUpdate(F_Text("You have the newest version.") . "`n`n" . TransA["Local version"] . ": " . AppVersion . "`n" . TransA["Repository version"] . ": " . ServerVer, 64)
	V1_MsgBox(c_MB_I_Question + c_MB_B_YesNo, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["question"], TransA["Local version"] . ": " . AppVersion . "`n" . TransA["Repository version"] . ": " . ServerVer . "`n`n" . F_Text("Do you want to update the application now? It takes several seconds, then the application starts again.") . "`n`n" . F_Text("Your settings, libraries and database stay unchanged.") . A_Space . F_Text("The present version is kept in the folder:") . "`n" . A_ScriptDir . "\" . T_Updater.Old)
	if (V1_MsgResult != "Yes")
		return
	IsRunning := true, V1_TrayTip(SubStr(A_ScriptName, 1, -4), F_Text("The new version is being downloaded and checked…"), "", "1")
	Problem := T_Updater.Update(ServerVer, A_ScriptDir, A_ScriptName), IsRunning := false
	if (Problem != "")
		return F_TellAboutUpdate(F_Text("The application was not updated.") . "`n`n" . Problem, 48)
	V1_IniWrite(AppVersion, ini_HADConfig, "Configuration", "UpdatedFrom")	;see F_TellAfterUpdate
	V1_IniWrite(true, ini_HADConfig, "GraphicalUserInterface", "GuiReload")
	Reload()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_TellAboutUpdate(Text, Icon)
{
	global	TransA
	V1_MsgBox(Icon, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA[Icon = 48 ? "warning" : "information"], Text)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_TellAfterUpdate()	;the first start of the new version
{
	global	ini_HADConfig, AppVersion
	local	Before := V1_IniRead(ini_HADConfig, "Configuration", "UpdatedFrom", A_Space)
	if (Before = "")
		return
	V1_IniDelete(ini_HADConfig, "Configuration", "UpdatedFrom")
	F_TellAboutUpdate(Format(F_Text("The application was updated from version {1} to {2}."), Before, AppVersion) . "`n`n" . F_Text("If something does not work, exit it and move the files of the previous version back from the folder:") . "`n" . A_ScriptDir . "\" . T_Updater.Old, 64)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_WebText(Address)	;text from the Internet, "" if it is not available
{
	local	whr := ComObject("WinHttp.WinHttpRequest.5.1")

	try
	{
		whr.Open("GET", Address, true)	;Using 'true' allows the script to remain responsive.
		whr.SetRequestHeader("User-Agent", "Hotstrings")	;required by GitHub
		whr.Send()
		whr.WaitForResponse(20)
		if (whr.Status = 200)
			return whr.ResponseText
	}
	return ""
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ServerVersion()	;the last published release, "" if it is not available. The main branch may contain a version which is still being tested
{
	return T_Updater.Latest(F_WebText(T_Updater.LatestAddress))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_VerUpdCheckServ(param*)	;param[1] := {"OnStartUp", "ReturnResult" or by default just show server version}
{
	global	;assume-global mode
	local	ServerVer := F_ServerVersion()

	Switch param[1], false
	{
		Case "OnStartUp":
			if (ServerVer != "") and (VerCompare(ServerVer, AppVersion) > 0)
				V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["On start-up the local version of application was compared with repository version and difference was discovered:"] . "`n`n" . TransA["Local version"] . ":"	 . A_Tab . A_Tab . AppVersion . "`n" .   TransA["Repository version"] . ":" . A_Tab . A_Tab . ServerVer)
		Case "ReturnResult":
			return ServerVer != "" and VerCompare(ServerVer, AppVersion) > 0
		Default:
			V1_GuiControl("", IdVerUpd4, ServerVer = "" ? "?" : ServerVer)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ParseHotkey(WhichItem, space*)
{
	local Mini := false, ShortcutLong := "", HotkeyVar := ""
	
	if (WhichItem != "none")
	{
		Loop Parse, WhichItem
		{
			Mini := false
			Switch A_LoopField, false
			{
				Case "~":	;the shortcut works also in other programs; it is not displayed
					Continue
				Case "<":	;only the left Windows key
					ShortcutLong .= "Left "
				Case ">":
					ShortcutLong .= "Right "
				Case "^":	
					Mini := true
,					ShortcutLong .= "Ctrl"
				Case "!":	
					Mini := true
,					ShortcutLong .= "Alt"	
				Case "+":	
					Mini := true
,					ShortcutLong .= "Shift"
				Case "#":
					Mini := true
,					ShortcutLong .= "Win"
				Default:
					HotkeyVar := StrUpper(A_LoopField)
					ShortcutLong .= HotkeyVar
			}
			if (Mini)
			{
				ShortcutLong .= "+"
			}
		}
		A_StringCaseSense := true
		ShortcutLong := StrReplace(ShortcutLong, "SCROLLLOCK", "ScrollLock", A_StringCaseSense)
		ShortcutLong := StrReplace(ShortcutLong, "CAPSLOCK", "CapsLock", A_StringCaseSense)
		ShortcutLong := StrReplace(ShortcutLong, "NUMLOCK", "NumLock", A_StringCaseSense)
		ShortcutLong := StrReplace(ShortcutLong, "RWIN", TransA["Right Windows Key"], A_StringCaseSense)
		ShortcutLong := StrReplace(ShortcutLong, "LWIN", F_Text("Left Windows Key"), A_StringCaseSense)
		A_StringCaseSense := false
	}
	else
		ShortcutLong := "None"
	return ShortcutLong
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_UpdateStateOfLockKeys(ini_HK_ToggleTt, ini_TTTtEn)
{
	Switch ini_HK_ToggleTt, false
	{
		Case "~ScrollLock":
			if (ini_TTTtEn)
				SetScrollLockState("On")
			else 
				SetScrollLockState("Off")

		Case "~CapsLock":
			if (ini_TTTtEn)
				SetCapsLockState("On")
			else 
				SetCapsLockState("Off")

		Case "~NumLock":
			if (ini_TTTtEn)
				SetNumLockState("On")
			else 
				SetNumLockState("Off")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadSounds()	;after F_LoadSignalingParams
{
	global	;assume-global mode of operation
	local	Name := "", Section := "", Key := 0, Folder := ""

	SplitPath(ini_HADConfig, , &Folder)
	o_Sounds := T_Sounds(Folder . "\Sounds")
	for Name, Section in Map("OH", "Event_BasicHotstring", "MH", "Event_MenuHotstring", "UH", "Event_UndoHotstring")
	{
		Key := F_KeyNearest(ini_%Name%SF)
		if (Key and F_KeyByFreq(ini_%Name%SF) = Key)
			continue
		ini_%Name%SF := T_Sounds.Frequency(Key ? Key : 49)	;up to version 4.1.0 any frequency was possible: the nearest note
		V1_IniWrite(ini_%Name%SF, ini_HADConfig, Section, Name . "SF")
	}
	F_PrepareSounds()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_PrepareSounds()	;sounds which are switched on are ready in memory and saved as .wav files
{
	global	;assume-global mode of operation
	local	Name := ""
	for Name in ["OH", "MH", "UH"]
		if (ini_%Name%SEn)
			o_Sounds.Tone(ini_%Name%SF, ini_%Name%SD, true)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_PlayTone(Frequency, Duration)	;in the background
{
	global	o_Sounds
	o_Sounds.Play(Frequency, Duration)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadSignalingParams()
{
	global	;assume-global mode
	ini_OHTtEn := 1, 	ini_OHTD := 0, 	ini_OHTP := 1, 	ini_OHSEn := 1, 	ini_OHSF := "493.8833", 	ini_OHSD := 250, 	ini_MHMP := 1, 	ini_MHSEn := 1
	,ini_MHSF := "391.9954", 	ini_MHSD := 250, 	ini_UHTtEn := 1, 	ini_UHTD := 0, 	ini_UHTP := 1, 	ini_UHSEn := 1, 	ini_UHSF := "587.3295", 	ini_UHSD := 250
	,ini_TTTP := 1, 	ini_TTTtEn := 1, 	ini_TTTD := 0, 	ini_TipsSortAlphabetically := 1, 	ini_TipsSortByLength := 1, 	ini_TASAC := 1,	ini_MNTT := 5
	,ini_ATEn := 0
	
	ini_OHTtEn := V1_IniRead(ini_HADConfig, "Event_BasicHotstring", "OHTtEn", A_Space)
	if (ini_OHTtEn = "")
	{
		ini_OHTtEn := 1
		V1_IniWrite(ini_OHTtEn, ini_HADConfig, "Event_BasicHotstring", "OHTtEn")
	}
	ini_OHTD := V1_IniRead(ini_HADConfig, "Event_BasicHotstring", "OHTD", A_Space)
	if (ini_OHTD = "")
	{
		ini_OHTD := 0
		V1_IniWrite(ini_OHTD, ini_HADConfig, "Event_BasicHotstring", "OHTD")
	}
	ini_OHTP := V1_IniRead(ini_HADConfig, "Event_BasicHotstring", "OHTP", A_Space)
	if (ini_OHTP = "")
	{
		ini_OHTP := 1
		V1_IniWrite(ini_OHTP, ini_HADConfig, "Event_BasicHotstring", "OHTP")
	}
	ini_OHSEn := V1_IniRead(ini_HADConfig, "Event_BasicHotstring", "OHSEn", A_Space)
	if (ini_OHSEn = "")
	{
		ini_OHSEn := 1
		V1_IniWrite(ini_OHSEn, ini_HADConfig, "Event_BasicHotstring", "OHSEn")
	}
	ini_OHSF := V1_IniRead(ini_HADConfig, "Event_BasicHotstring", "OHSF", A_Space)
	if (ini_OHSF = "")
	{
		ini_OHSF := "493.8833"	;B4
		V1_IniWrite(ini_OHSF, ini_HADConfig, "Event_BasicHotstring", "OHSF")
	}
	ini_OHSD := V1_IniRead(ini_HADConfig, "Event_BasicHotstring", "OHSD", A_Space)
	if (ini_OHSD = "")
	{
		ini_OHSD := 250
		V1_IniWrite(ini_OHSD, ini_HADConfig, "Event_BasicHotstring", "OHSD")
	}
	ini_MHMP := V1_IniRead(ini_HADConfig, "Event_MenuHotstring", "MHMP", A_Space)
	if (ini_MHMP = "")
	{
		ini_MHMP := 1
		V1_IniWrite(ini_MHMP, ini_HADConfig, "Event_MenuHotstring", "MHMP")
	}
	ini_MHSEn := V1_IniRead(ini_HADConfig, "Event_MenuHotstring", "MHSEn", A_Space)
	if (ini_MHSEn = "")
	{
		ini_MHSEn := 1
		V1_IniWrite(ini_MHSEn, ini_HADConfig, "Event_MenuHotstring", "MHSEn")
	}
	ini_MHSF := V1_IniRead(ini_HADConfig, "Event_MenuHotstring", "MHSF", A_Space)
	if (ini_MHSF = "")
	{
		ini_MHSF := "391.9954"	;G4
		V1_IniWrite(ini_MHSF, ini_HADConfig, "Event_MenuHotstring", "MHSF")
	}
	ini_MHSD := V1_IniRead(ini_HADConfig, "Event_MenuHotstring", "MHSD", A_Space)
	if (ini_MHSD = "")
	{
		ini_MHSD := 250
		V1_IniWrite(ini_MHSD, ini_HADConfig, "Event_MenuHotstring", "MHSD")
	}
	ini_UHTtEn := V1_IniRead(ini_HADConfig, "Event_UndoHotstring", "UHTtEn", A_Space)
	if (ini_UHTtEn = "")
	{
		ini_UHTtEn := 1
		V1_IniWrite(ini_UHTtEn, ini_HADConfig, "Event_UndoHotstring", "UHTtEn")
	}
	ini_UHTD := V1_IniRead(ini_HADConfig, "Event_UndoHotstring", "UHTD", A_Space)
	if (ini_UHTD = "")
	{
		ini_UHTD := 0
		V1_IniWrite(ini_UHTD, ini_HADConfig, "Event_UndoHotstring", "UHTD")
	}
	ini_UHTP := V1_IniRead(ini_HADConfig, "Event_UndoHotstring", "UHTP", A_Space)
	if (ini_UHTP = "")
	{
		ini_UHTP := 1
		V1_IniWrite(ini_UHTP, ini_HADConfig, "Event_UndoHotstring", "UHTP")
	}
	ini_UHSEn := V1_IniRead(ini_HADConfig, "Event_UndoHotstring", "UHSEn", A_Space)
	if (ini_UHSEn = "")
	{
		ini_UHSEn := 1
		V1_IniWrite(ini_UHSEn, ini_HADConfig, "Event_UndoHotstring", "UHSEn")
	}
	ini_UHSF := V1_IniRead(ini_HADConfig, "Event_UndoHotstring", "UHSF", A_Space)
	if (ini_UHSF = "")
	{
		ini_UHSF := "587.3295"	;D5
		V1_IniWrite(ini_UHSF, ini_HADConfig, "Event_UndoHotstring", "UHSF")
	}
	ini_UHSD := V1_IniRead(ini_HADConfig, "Event_UndoHotstring", "UHSD", A_Space)
	if (ini_UHSD = "")
	{
		ini_UHSD := 250
		V1_IniWrite(ini_UHSD, ini_HADConfig, "Event_UndoHotstring", "UHSD")
	}
	ini_TTTP := V1_IniRead(ini_HADConfig, "Event_TriggerstringTips", "TTTP", A_Space)
	if (ini_TTTP = "")
	{
		ini_TTTP := 1
		V1_IniWrite(ini_TTTP, ini_HADConfig, "Event_TriggerstringTips", "TTTP")
	}
	ini_TTTtEn := V1_IniRead(ini_HADConfig, "Event_TriggerstringTips", "TTTtEn", A_Space)
	if (ini_TTTtEn = "")
	{
		ini_TTTtEn := 1
		V1_IniWrite(ini_TTTtEn, ini_HADConfig, "Event_TriggerstringTips", "TTTtEn")
	}
	ini_TTTD := V1_IniRead(ini_HADConfig, "Event_TriggerstringTips", "TTTD", A_Space)
	if (ini_TTTD = "")
	{
		ini_TTTD := 0
		V1_IniWrite(ini_TTTD, ini_HADConfig, "Event_TriggerstringTips", "TTTD")
	}
	ini_TipsSortAlphabetically := V1_IniRead(ini_HADConfig, "Event_TriggerstringTips", "TipsSortAlphabetically", A_Space)
	if (ini_TipsSortAlphabetically = "")
	{
		ini_TipsSortAlphabetically := 1
		V1_IniWrite(ini_TipsSortAlphabetically, ini_HADConfig, "Event_TriggerstringTips", "TipsSortAlphabetically")
	}
	ini_TipsSortByLength := V1_IniRead(ini_HADConfig, "Event_TriggerstringTips", "TipsSortByLength", A_Space)
	if (ini_TipsSortByLength = "")
	{
		ini_TipsSortByLength := 1
		V1_IniWrite(ini_TipsSortByLength, ini_HADConfig, "Event_TriggerstringTips", "TipsSortByLength")
	}
	ini_TASAC := V1_IniRead(ini_HADConfig, "Event_TriggerstringTips", "TipsAreShownAfterNoOfCharacters", A_Space)
	if (ini_TASAC = "")
	{
		ini_TASAC := 1
		V1_Iniwrite(ini_TASAC, ini_HADConfig, "Event_TriggerstringTips", "TipsAreShownAfterNoOfCharacters")
	}
	ini_MNTT := V1_IniRead(ini_HADConfig, "Event_TriggerstringTips", "MNTT", A_Space)
	if (ini_MNTT = "")
	{
		ini_MNTT := 5
		V1_IniWrite(ini_MNTT, ini_HADConfig, "Event_TriggerstringTips", "MNTT")
	}
	ini_TTCn := V1_IniRead(ini_HADConfig, "Event_TriggerstringTips", "TTCn", A_Space)
	if (ini_TTCn = "")
	{
		ini_TTCn := 2
		V1_IniWrite(ini_TTCn, ini_HADConfig, "Event_TriggerstringTips", "TTCn")
	}
	ini_ATEn := V1_IniRead(ini_HADConfig, "Event_ActiveTriggerstringTips", "ATEn", A_Space)
	if (ini_ATEn = "")
	{
		ini_ATEn := 0
		V1_IniWrite(ini_ATEn, ini_HADConfig, "Event_ActiveTriggerstringTips", "ATEn")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_RestoreDefaultConfig()
{
	global	;assume-global mode

	V1_MsgBox("308", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], TransA["In order to restore default configuration, the current Config.ini file will be deleted. This action cannot be undone. Next application will be reloaded and upon start the Config.ini with default settings will be created."] . "`n`n" .  TransA["Are you sure?"])
	if (V1_MsgResult = "Yes")
	{
		V1_FileDelete(ini_HADConfig)
		F_CheckCreateConfigIni()
		Reload()
	}
	if (V1_MsgResult = "No")
		return
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadFontType()
{
	global	;assume-global mode
	
	c_FontType := V1_IniRead(ini_HADConfig, "GraphicalUserInterface", "GuiFontType", "Consolas")
	if (!c_FontType)
		c_FontType := "Consolas"
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SaveFontType()
{
	global	;assume-global mode
	V1_IniWrite(c_FontType, ini_HADConfig, "GraphicalUserInterface", "GuiFontType")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SaveSizeOfMargin()
{
	global	;assume-global mode
	V1_IniWrite(c_xmarg, ini_HADConfig, "GraphicalUserInterface", "GuiSizeOfMarginX")
	V1_IniWrite(c_ymarg, ini_HADConfig, "GraphicalUserInterface", "GuiSizeOfMarginY")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_LoadSizeOfMargin()
{
	global	;assume-global mode
	SizeOfMargin				:= [0, 5, 10, 15, 20] ;pixels
	
	c_xmarg := V1_IniRead(ini_HADConfig, "GraphicalUserInterface", "GuiSizeOfMarginX", "10")	;10 = default value
	c_ymarg := V1_IniRead(ini_HADConfig, "GraphicalUserInterface", "GuiSizeOfMarginY", "10")	;10 = default value
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -  
F_SaveFontSize()
{
	global ;assume-global mode
	V1_IniWrite(c_FontSize, ini_HADConfig, "GraphicalUserInterface", "GuiFontSize")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_LoadFontSize()
{
	global ;assume-global mode
		
	c_FontSize := V1_IniRead(ini_HADConfig, "GraphicalUserInterface", "GuiFontSize", "10")	;10 points, default value
	if (!c_FontSize)
		c_FontSize := 10
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -  
F_SaveGUIstyle()
{
	global ;assume-global mode
	
	V1_IniWrite(c_FontColor, ini_HADConfig, "GraphicalUserInterface", "GuiFontColor")
	V1_IniWrite(c_FontColorHighlighted, ini_HADConfig, "GraphicalUserInterface", "GuiFontColorHighlighted")
	V1_IniWrite(c_WindowColor, ini_HADConfig, "GraphicalUserInterface", "GuiWindowColor")
	V1_Iniwrite(c_ControlColor, ini_HADConfig, "GraphicalUserInterface", "GuiControlColor")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadGUIstyle()
{
	global ;assume-global mode
	
	c_FontColor := V1_IniRead(ini_HADConfig, "GraphicalUserInterface", "GuiFontColor", "Black")
	c_FontColorHighlighted := V1_IniRead(ini_HADConfig, "GraphicalUserInterface", "GuiFontColorHighlighted", "Blue")
	c_WindowColor := V1_IniRead(ini_HADConfig, "GraphicalUserInterface", "GuiWindowColor", "Default")
	c_ControlColor := V1_IniRead(ini_HADConfig, "GraphicalUserInterface", "GuiControlColor", "Default")
	
	if (!c_FontColor)
		c_FontColor := "Black"
	if (!c_FontColorHighlighted)
		c_FontColorHighlighted := "Blue"
	if (!c_WindowColor)
		c_WindowColor := "Default"
	if (!c_ControlColor)
		c_ControlColor := "Default"
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadGUIPos()
{
	global ;assume-global mode
	local ini_ReadTemp := 0
	
	ini_HS3WindoPos 	:= {X: 0, Y: 0, W: 0, H: 0} ;at the moment associative arrays are not supported in AutoHotkey as parameters of Commands
,	ini_ListViewPos 	:= {X: 0, Y: 0, W: 0, H: 0} ;at the moment associative arrays are not supported in AutoHotkey as parameters of Commands
,	ini_WhichGui 		:= ""
,	ini_Sandbox 		:= true
	;after loading values (empty by default) those parameters are further used in F_GUIInit()
	ini_ReadTemp := V1_IniRead(ini_HADConfig, "GraphicalUserInterface", "MainWindowPosX", A_Space)	;empty by default
	ini_HS3WindoPos.X := ini_ReadTemp
	ini_ReadTemp := V1_IniRead(ini_HADConfig, "GraphicalUserInterface", "MainWindowPosY", A_Space)	;empty by default
	ini_HS3WindoPos.Y := ini_ReadTemp
	ini_ReadTemp := V1_IniRead(ini_HADConfig, "GraphicalUserInterface", "MainWindowPosW", A_Space)	;empty by default
	ini_HS3WindoPos.W := ini_ReadTemp
	ini_ReadTemp := V1_IniRead(ini_HADConfig, "GraphicalUserInterface", "MainWindowPosH", A_Space)	;empty by default
	ini_HS3WindoPos.H := ini_ReadTemp
	
	ini_Sandbox := V1_IniRead(ini_HADConfig, "GraphicalUserInterface", "Sandbox", "1")
	ini_WhichGui := V1_IniRead(ini_HADConfig, "GraphicalUserInterface", "WhichGui", A_Space)
	if (ini_WhichGui = "")
		ini_WhichGui := "HS3"
	ini_HS3GuiMaximized := V1_IniRead(ini_HADConfig, "GraphicalUserInterface", "GuiMaximized", "0")
	; OutputDebug, % A_ThisFunc . A_Space . "ini_HS3WindoPos.X:" . A_Space . ini_HS3WindoPos.X . A_Space . "ini_HS3WindoPos.Y:" . A_Space . ini_HS3WindoPos.Y . "`n"
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CheckCreateConfigIni()
{
	global ;assume-global mode

	local 	ExitValue := 0
	local 	ConfigIni := "
	( LTrim
	[Configuration]
	ClipBoardPasteDelay=300
	HotstringUndo=1
	ShowIntro=1
	CheckRepo=0
	DownloadRepo=0
	HK_Main=#^h
	HK_IntoEdit=~^#c
	HK_UndoLH=~#z
	HK_ToggleTt=none
	THLog=0
	HADConfig=
	HADL=
	RWin_EndChar=0
	HK_TriggerDef=none
	SendLevel=1
	MinSendLevel=1
	RestartShiftFunctions=0
	MenuSortByUsage=0
	[Layers]
	UseInputHookManager=1
	[OneDayOnly]
	Mode=Off
	[EvStyle_TT]
	TTBackgroundColor=white
	TTBackgroundColorCustom=
	TTTypefaceColor=black
	TTTypefaceColorCustom=
	TTTypefaceFont=Consolas
	TTTypefaceSize=10
	[EvStyle_HM]
	HMBackgroundColor=white
	HMBackgroundColorCustom=
	HMTypefaceColorCustom=
	HMTypefaceColor=black
	HMTypefaceFont=Consolas
	HMTypefaceSize=10
	[EvStyle_AT]
	ATBackgroundColor=green
	ATBackgroundColorCustom=
	ATTypefaceColorCustom=
	ATTypefaceColor=black
	ATTypefaceFont=Consolas
	ATTypefaceSize=10
	[EvStyle_HT]
	HTBackgroundColor=green
	HTBackgroundColorCustom=
	HTTypefaceColorCustom=
	HTTypefaceColor=black
	HTTypefaceFont=Consolas
	HTTypefaceSize=11
	[EvStyle_UH]
	UHBackgroundColor=green
	UHBackgroundColorCustom=
	UHTypefaceColorCustom=
	UHTypefaceColor=black
	UHTypefaceFont=Consolas
	UHTypefaceSize=11
	[Event_ActiveTriggerstringTips]
	ATEn=0
	[Event_BasicHotstring]
	OHTtEn=1
	OHTD=2000
	OHTP=1
	OHSEn=0
	OHSF=493.8833
	OHSD=250
	[Event_MenuHotstring]
	MHMP=1
	MHSEn=1
	MHSF=391.9954
	MHSD=250
	[Event_UndoHotstring]
	UHTtEn=1
	UHTD=2000
	UHTP=1
	UHSEn=0
	UHSF=587.3295
	UHSD=250
	[Event_TriggerstringTips]
	TTTtEn=1
	TTTD=2000
	TTTP=1
	TipsSortAlphabetically=1
	TipsSortByLength=1
	TipsAreShownAfterNoOfCharacters=1
	MNTT=20
	TTCn=2
	[StaticTriggerstringHotstring]
	SWPosX=
	SWPosY=
	SWPosW=
	SWPosH=
	[GraphicalUserInterface]
	Language=English.txt
	MainWindowPosX=
	MainWindowPosY=
	MainWindowPosW=
	MainWindowPosH=
	Sandbox=1
	WhichGui=HS3
	GuiFontColor=Black
	GuiFontColorHighlighted=Blue
	GuiWindowColor=Default
	GuiControlColor=Default
	GuiSizeOfMarginX=10
	GuiSizeOfMarginY=10
	GuiFontType=Calibri
	GuiFontSize=10
	GuiReload=0
	GuiMaximized=0
	[EndChars]
	Apostrophe '=1
	Backslash \=1
	Closing Curly Bracket }=1
	Closing Round Bracket )=1
	Closing Square Bracket ]=1
	Colon :=1
	Comma ,=1
	Dot .=1
	Enter=1
	Exclamation Mark !=1
	Minus -=1
	Opening Curly Bracket {=1
	Opening Round Bracket (=1
	Opening Square Bracket [=1
	Question Mark ?=1
	Quote "=1
	Semicolon ;=1
	Slash /=0
	Space=1
	Tab=1
	Underscore _=1
	[LoadLibraries]
	[ShowTipsLibraries]
	)"

	if (FileExist(ini_HADConfig)) ;if Config.ini exists in default location, just return
		return
	if (FileExist(A_ScriptDir . "\" . "Config.ini"))	;if Config.ini exists in second location, change variable value to that location and return 
	{
		v_ScriptDir 	:= A_ScriptDir
	,	ini_HADConfig 	:= v_ScriptDir . "\" . "Config.ini"
	,	ini_HADL 		:= v_ScriptDir . "\" . "Libraries"
		return
	}	

	F_AskForFolder()
	if (!InStr(FileExist(v_ScriptDir), "D"))
		F_CreateFolder(v_ScriptDir)
	V1_FileAppend(StrReplace(ConfigIni, "HADL=`n", "HADL=" . ini_HADL . "`n"), ini_HADConfig)
	if (V1_ErrorLevel)
	{
		V1_MsgBox(c_MB_I_Error, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["error"], "Config.ini" . A_Space . TransA["file couldn't be created for some reason."] . A_Space . TransA["Exiting."] . "`n`n" . ini_HADConfig . "`n`n" . TransA["Error no."] . A_Space . 14 . ".")
		ExitApp(14)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_AskForFolder()	;the first start: one question about all files
{
	global	;assume-global mode of operation
	SetTimer(F_ChangeButtonNames, 50)	;1 and 2 instead of Yes and No
	V1_MsgBox(c_MB_B_YesNo + c_MB_I_Question, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["question"] . A_Space . TransA["1 or 2"], F_Text("This is the first start of the application. Where would you like to keep its files: settings, definitions, languages and log?") . "`n`n" . "1." . A_Space . TransA["Default location"] . ":" . "`n" . v_ScriptDir . "`n`n" . "2." . A_Space . TransA["Current script / application location"] . ":" . "`n" . A_ScriptDir)
	if (V1_MsgResult = "No")	;2 = e.g. from USB pendrive
		v_ScriptDir := A_ScriptDir, ini_HADConfig := A_ScriptDir . "\Config.ini", ini_HADL := A_ScriptDir . "\Libraries"
	f_IsFirstStart := true
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_TellAboutFolder()	;the first start: everything is created
{
	global	;assume-global mode of operation
	if (f_IsFirstStart)
		V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["information"], F_Text("The files of the application have been created in this folder:") . "`n`n" . v_ScriptDir . "`n`n" . F_Text("You can download free libraries later: menu Libraries → Download public libraries."))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
F_SaveGUIPos(param*) ;Save to Config.ini
{
	global 	;assume-global mode
	local 	WinX := 0, WinY := 0
	
	V1_P := V1_WinGetPos("A"), WinX := V1_P.X, WinY := V1_P.Y
	if (param[1] = "reset") ;if AutoSize option will be used for Gui after reload
	{
		V1_IniWrite(WinX, ini_HADConfig, "GraphicalUserInterface", "MainWindowPosX")
		V1_IniWrite(WinY, ini_HADConfig, "GraphicalUserInterface", "MainWindowPosY")
		V1_IniWrite("", ini_HADConfig, "GraphicalUserInterface", "MainWindowPosW")
		V1_IniWrite("", ini_HADConfig, "GraphicalUserInterface", "MainWindowPosH")
		return
	}
	Switch F_WhichGui(), false		;This line is necessary in case when last Gui is not equal to HS3 or HS4. This is a case e.g. if Gui_VersionUpdate is active
	{
		Case "HS3":
			V1_IniWrite("HS3", ini_HADConfig, "GraphicalUserInterface", "WhichGui")
			V1_IniWrite(HS3_GuiWidth, ini_HADConfig, "GraphicalUserInterface", "MainWindowPosW")
			V1_IniWrite(HS3_GuiHeight, ini_HADConfig, "GraphicalUserInterface", "MainWindowPosH")
			V1_IniWrite(ini_HS3GuiMaximized, ini_HADConfig, "GraphicalUserInterface", "GuiMaximized")
		Case "HS4":
			V1_IniWrite("HS4", ini_HADConfig, "GraphicalUserInterface", "WhichGui")
			V1_IniWrite(HS4_GuiWidth, ini_HADConfig, "GraphicalUserInterface", "MainWindowPosW")
			V1_IniWrite(HS4_GuiHeight, ini_HADConfig, "GraphicalUserInterface", "MainWindowPosH")
	}
	V1_IniWrite(WinX, ini_HADConfig, "GraphicalUserInterface", "MainWindowPosX")
	V1_IniWrite(WinY, ini_HADConfig, "GraphicalUserInterface", "MainWindowPosY")
	V1_IniWrite(ini_Sandbox, ini_HADConfig, "GraphicalUserInterface", "Sandbox")
	V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Position of this window is saved in Config.ini."])
	; OutputDebug, % A_ThisFunc . A_Space . "WinX:" . A_Space . WinX . A_Space . "WinY:" . A_Space . WinY . A_Space . "HS3_GuiWidth:" . A_Space . HS3_GuiWidth . A_Space . "HS3_GuiHeight:" . A_Space . HS3_GuiHeight . "`n"
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadCreateTranslationTxt(decision*)	;decision[1] := {"create", "load"}, decision[1] := folder from where read definitions
{
	global ;assume-global mode
	local 	TransConst := "" ; variable which is used as default content of Languages/English.ini. Join lines with `n separator and escape all ` occurrences. Thanks to that string lines where 'n is present 'aren't separated.
		,	v_TheWholeFile := "", key := "", val := "", tick := false
		,	ExitValue := 0
	
;Warning. If right side contains `n chars it's necessary to replace them with StrReplace, e.g. TransA["Enables Convenient Definition"] := StrReplace(TransA["Enables Convenient Definition"], "``n", "`n")
	TransConst := "
(Join`n `
; Texts of the user interface of Hotstrings. Each line: name of the text, equal sign, displayed text.
; To translate the application, copy this file under another name, e.g. Polski.txt, and translate the texts on the right side of the equal signs.
; Then choose the new file in the menu Configuration → Graphical User Interface → Change language.
; Do not change the left side. It is only the name of the text, so it can differ from the displayed text.
; Do not change English.txt: the application writes this file again after each change of its texts, and the previous file is kept as English.old.
; `n means a new line, {1} and {2} are replaced with names of programs. Lines which begin with a semicolon are ignored.
)"

	TransConst .= "`n`n
(Join`n `
1 or 2													= (1 or 2)
About / Help 											= &About / Help
(not used: InputHookManager is switched off)	= (not used: InputHookManager is switched off)
(not used: InputHookManager is switched off)	= (not used: InputHookManager is switched off)
(not used: InputHookManager is switched off)	= (not used: InputHookManager is switched off)
About this application...								= About this application...
Active triggerstring tips								= Active triggerstring tips
Active triggerstring tips styling							= Active triggerstring tips styling
Add comment (optional) 									= Add comment (optional)
Add / Edit hotstring (F9) 								= Add / Edit hotstring (F9)
Add new library file									= Add new library file
Add to Autostart										= Add to Autostart
Add…	= Add…
After downloading libraries aren't automaticlly loaded into memory. Would you like to upload content of libraries folder into memory?	= Downloaded libraries are not loaded into memory automatically. Would you like to load them now?
A library with that name already exists!				= A library with this name already exists.
A Windows key alone cannot be used here. Enter also another key in the field.	= A Windows key alone cannot be used here. Enter also another key in the field.
All definitions in the library {1} will be deleted at each start of the application. Reloading does not count.	= All definitions in the library {1} will be deleted at each start of the application. Reloading does not count.
All definitions in the library {1} will be deleted each day, after midnight or at the first start of the day.	= All definitions in the library {1} will be deleted each day, after midnight or at the first start of the day.
All definitions in the library {1} will be deleted now. Their number: {2}. Do you want to continue?	= All definitions in the library {1} will be deleted now. Their number: {2}. Do you want to continue?
All library files are up-to-date.						= All library files are up-to-date.
All of them are "immediate execute" (*)					= All of them are executed immediately, without an EndChar,
All tips (e.g. triggerstring tips, tips displayed after definition is completed, udno) are now ACTIVE.	= All tips (triggerstring tips and tooltips displayed after a hotstring is triggered or undone) are now ACTIVE.
All tips (e.g. triggerstring tips, tips displayed after definition is completed, udno) are now SUSPENDED.	= All tips (triggerstring tips and tooltips displayed after a hotstring is triggered or undone) are now SUSPENDED.
Alphabetically 										= Alphabetically
An executable file cannot be updated automatically. Update the script and convert it again: menu Application → Convert to executable (.exe).	= An executable file cannot be updated automatically. Update the script and convert it again: menu Application → Convert to executable (.exe).
An executable file will be created (64-bit). It works also on computers without AutoHotkey.	= An executable file will be created (64-bit). It works also on computers without AutoHotkey.
already exists in another library							= already exists in another library
and active in whole operating system (any window)		= and they work in any window, except in excluded programs
Apostrophe ' 											= Apostrophe '
and														= and
Another instance of this application is already running	= Another instance of this application is already running
Application											= A&pplication
Application has been running for						= Application has been running for
Application hotkeys										= Application hotkeys
Application hotstrings									= Application hotstrings
Application hotstrings and hotkeys were saved to the file:		= Application hotstrings and hotkeys were saved to the file:
Function		= Function
Hotkey		= Hotkey
Number of hotstrings		= Number of hotstrings
Number of triggerstrings		= Number of triggerstrings
The file could not be saved:		= The file could not be saved:
The files of the application have been created in this folder:	= The files of the application have been created in this folder:
Where it works		= Where it works
add or change a definition		= add or change a definition
any window		= any window
choose a position		= choose a position
clear all fields		= clear all fields
clipboard delay		= clipboard delay
close the menu and leave the triggerstring		= close the menu and leave the triggerstring
close the window		= close the window
copy the clipboard into the field Enter hotstring, if the main window is open		= copy the clipboard into the field Enter hotstring, if the main window is open
delete the selected definition, if the table is active		= delete the selected definition, if the table is active
erase the next word		= erase the next word
erase the previous word		= erase the previous word
fields for text		= fields for text
go to the sandbox		= go to the sandbox
go to the table with definitions		= go to the table with definitions
help: hotstrings of AutoHotkey		= help: hotstrings of AutoHotkey
help: this application		= help: this application
hide triggerstring tips		= hide triggerstring tips
hotstring menu		= hotstring menu
large or small window		= large or small window
left or middle mouse button		= left or middle mouse button
list of these keys		= list of these keys
main window		= main window
move the definition		= move the definition
move to another position or field		= move to another position or field
next or previous hotstring		= next or previous hotstring
next or previous triggerstring		= next or previous triggerstring
next position		= next position
none		= none
nothing works	= nothing works
open the main window		= open the main window
open the selected definition in the main window		= open the selected definition in the main window
previous position		= previous position
restart the application		= restart the application
save and close		= save and close
save position and size of the window		= save position and size of the window
search		= search
search window		= search window
show or hide the sandbox		= show or hide the sandbox
static window with tips		= static window with tips
suspend or activate all hotstrings		= suspend or activate all hotstrings
suspend or activate tips		= suspend or activate tips
switch triggerstring tips on or off		= switch triggerstring tips on or off
trigger a definition without a trigger character		= trigger a definition without a trigger character
undo the last triggered hotstring		= undo the last triggered hotstring
wheel		= wheel
window Clipboard delay		= window Clipboard delay
window Move definition		= window Move definition
write the selected position		= write the selected position
Application language changed to:						= The language of the application has been changed to:
Application mode										= Application mode
Application statistics									= Application statistics
Application will exit with error no. 3 (not-recognized bom).	= The application will exit with error no. 3 (BOM not recognized).
Apply												= Apply
Apply new hotkey										= Apply new hotkey
aqua													= aqua
Are you sure?											= Are you sure?
Are you sure you want to exit this application now?		= Are you sure you want to exit the application now?
Are you sure you want to reload this application now?	= Are you sure you want to reload the application now?
AutoHotkey version										= AutoHotkey version
Background color										= Background color
Backslash \ 											= Backslash \
Basic hotstring is triggered								= Basic hotstring is triggered
black												= black
blue													= blue
Before that a copy of the library goes to the Recycle Bin.	= Before that a copy of the library goes to the Recycle Bin.
By length 											= By length
Call Graphical User Interface								= Call Graphical User Interface
Cancel												= Cancel
Capitalize each word (C2)								= Capitalize each word (C2)
caret												= caret
change the rule	= change the rule
Case Sensitive (C) 										= Case Sensitive (C)
Case-Conforming										= Case-Conforming
Change language 										= Change language
Change…	= Change…
Check if update is available on startup?				= Check for a new version at startup
Check repository version									= Check for a new version
Choose existing hotstring library file before saving new (triggerstring, hotstring) definition!	= Select an existing library file before you save a new definition.
Choose (.ahk) file containing (triggerstring, hotstring) definitions for import	= Choose an .ahk file with definitions to import
Choose at least one library.	= Choose at least one library.
Choose library file (.csv) for export					= Choose a library file (.csv) to export
Choose new library file name:							= Enter a new name for the library file:
Clear (F5) 											= Clear (F5)
Clipboard Delay (F7)									= Clipboard &Delay (F7)
Clipboard paste delay in [ms]:  							= Clipboard paste delay in [ms]:
Close												= Cl&ose
Close and interrupt										= close the menu
Closing Curly Bracket } 									= Closing Curly Bracket }
Closing Round Bracket ) 									= Closing Round Bracket )
Closing Square Bracket ] 								= Closing Square Bracket ]
Colon : 												= Colon :
Comma , 												= Comma ,
Comment												= Comment
Composition of triggerstring tips							= Composition of triggerstring tips
Configuration 											= &Configuration
Content of current log file (read only)					= Content of the current log file (read-only)
Convert to executable (.exe)								= Convert to executable (.exe)
Content of clipboard contain new line characters. Do you want to remove them?	= The content of the clipboard contains line breaks. Do you want to remove them?
Content of this text field is not file path or file wasn't found. For ouput function "Picture (P)" it is required to enter correct filepath.	= The content of this field is not a path to a file, or the file was not found. The output function "Picture (P)" requires a correct path.
Content of this text field is not recognized as file path or file wasn't found.	= The content of this field is not a path to a file, or the file was not found.
Conversion of .csv library file into new .ahk file containing static (triggerstring, hotstring) definitions	= Converting a .csv library file into a new .ahk file with static definitions
Conversion of .csv library file into new .ahk file containing dynamic (triggerstring, hotstring) definitions	= Converting a .csv library file into a new .ahk file with dynamic definitions
Copy clipboard content into "Enter hotstring"			= Copy the content of the clipboard into "Enter hotstring"
Copy Config.ini folder path to Clipboard					= Copy Config.ini folder path to Clipboard
Copy from the last day									= Latest backup copy
Copy Libraries folder path to Clipboard						= Copy Libraries folder path to Clipboard
Copy Log folder path to Clipboard							= Copy Log folder path to Clipboard
Open picture in MSPaint and copy to Clipboard			= Open the picture in Paint and copy it to the clipboard
Copy picture to Clipboard								= Copy the picture to the clipboard
Copy picture path to Clipboard							= Copy the path of the picture to the clipboard
could not be read. English texts will be used.			= could not be read. English texts will be used.
Cumulative gain [characters]								= Cumulative gain [characters]
(Current configuration will be saved befor reload takes place).	= (The current configuration will be saved before the reload.)
Current script / application location					= Folder of the application
Current shortcut (hotkey):								= Current shortcut (hotkey):
Current time											= Current time
cursor												= cursor
custom												= custom
Dark													= Dark
default 												= default
Default shortcut (hotkey):								= Default shortcut (hotkey):
Default mode											= Default mode
Default value of										= The default value of
Definitions in the library {1} will be deleted only if you choose: menu Configuration → Library OneDayOnly → Empty it now.	= Definitions in the library {1} will be deleted only if you choose: menu Configuration → Library OneDayOnly → Empty it now.
Definitions which are in this library now: {1}	= Definitions which are in this library now: {1}
Delete	= Delete
Default location										= Default location
Delete selected library file							= Delete the selected library file
Delete selected definition								= Delete the selected definition
disable												= disable
disable triggerstring tips and hotstrings				= suspend hotstrings and triggerstring tips
DISABLED												= DISABLED
Do you want to load them? Definitions of these libraries will be replaced by content of the files.	= Do you want to load them? The definitions in these libraries will be replaced with the content of the files.
Do you want to overwrite them with definitions from Hotstrings?	= Do you want to overwrite them with the definitions from Hotstrings?
Do you want to restart {1} now?							= Do you want to restart {1} now?
Download if update is available on startup?				= Offer the update at startup
Download public libraries								= Download public libraries
Do you want to save the changed values?					= Do you want to save the changed values?
Do you want to update the application now? It takes several seconds, then the application starts again.	= Do you want to update the application now? It takes several seconds, then the application starts again.
Do you want to overwrite it?								= Do you want to overwrite it?
Do you want to proceed? 									= Do you want to proceed?
Dot . 												= Dot .
Do you want to reload application now?					= Do you want to reload the application now?
Do you want to continue?									= Do you want to continue?
down													= down
Download repository version								= Update now
Downloading public library files						= Downloading public libraries
Dynamic hotstrings 										= &Dynamic hotstrings
Edit library header										= Edit library header
Edit Hotstrings 										= Edit Hotstrings
Editing of library header is possible only if library is enabled (not DISABLED).	= The header can be edited only if the library is enabled (not DISABLED).
En/Dis|Triggerstring|Trigg Opt|Out Fun|Hotstring|Comment 		= En/Dis|Triggerstring|Trigg Opt|Out Fun|Hotstring|Comment
enable												= enable
ENABLED												= ENABLED
En/Dis												= En/Dis
En. / Dis.											= En. / Dis.
Enable/disable libraries									= Enable/disable &libraries
Enable/disable selected definition						= Enable/disable the selected definition
Enable/disable triggerstring tips 							= Enable/disable triggerstring tips	
Enables Convenient Definition							= Lets you define and use hotstrings: long texts triggered by short abbreviations. `nCopyright 2022 Maciej Słojewski (🐘).
enable triggerstring tips and hotstrings				= activate hotstrings and triggerstring tips
Enter 												= Enter 
Enter a name for the new library						= Enter a name for the new library.
Enter hotstring 										= Enter hotstring
Enter the name of the program file, e.g. game.exe (without a folder).	= Enter the name of the program file, e.g. game.exe (without a folder).
enter selected hotstring								= enter the selected hotstring
Enter triggerstring										= Enter triggerstring
Error												= Error
Error no.												= Error no.
ERROR was read											= The value "ERROR" was read.
Events: styling										= Events: styling
Exclamation Mark ! 										= Exclamation Mark !
(not used: InputHookManager is switched off)	= (not used: InputHookManager is switched off)
Empty it at each start	= Empty it at each start
Empty it each day	= Empty it each day
Empty it now	= Empty it now
Empty it only on request	= Empty it only on request
Excluded programs	= Excluded programs
exists in the currently selected library					= exists in the currently selected library
Exit													= Exit
Exit application										= Exit application
exit Hotstrings application								= exit the application
Exiting													= The application will be closed
Exiting.												= The application will be closed.
Export from .csv to .ahk 								= &Export from .csv to .ahk
Export to .ahk with static definitions of hotstrings			= Export to .ahk with static definitions of hotstrings
Export to .ahk with dynamic definitions of hotstrings			= Export to .ahk with dynamic definitions of hotstrings
Exported												= Exported
Facilitate working with AutoHotkey triggerstring and hotstring concept, with GUI and libraries	= Text expander based on AutoHotkey hotstrings, with a graphical user interface and libraries
Found another definition which will be enabled			= Another definition with the same triggerstring will be enabled
F3 or Esc: Close Search hotstrings | ↓ ↑ → ←: to change position | Enter: Select definition and close	= F3 or Esc: close this window | ↓ ↑ → ←: change the position | Enter: select the definition and close
Filecopy was not susscessful.							= The file could not be copied.
Filedelete was not susscessful.							= The file could not be deleted.
File couldn't be created for some reason.				= could not be created.
file couldn't be deleted for some reason.				= could not be deleted.
Finite timeout?										= Finite timeout?
folder was created										= This folder has been created
Font type												= Font type
free													= free
from the file											= from the file
fuchsia												= fuchsia
Graphical User Interface									= Graphical User Interface
gray													= gray
green												= green
)"	;A continuation section cannot produce a line whose total length is greater than 16,383 characters. See documentation for workaround.
	TransConst .= "`n
(Join`n `
has been created. 										= has been created.
has been downloaded to the location						= Location:
has been renamed to										= has been renamed to
have to be escaped in the following form:					= have to be escaped in the following form:
Header of library										= Header of the library
Help: AutoHotkey Hotstrings reference guide					= Help: AutoHotkey Hotstrings reference guide
Help: Hotstrings application								= Help: Hotstrings application
Hotstrings active										= Hotstrings active
Hotstring 											= Hotstring
Hotstring definitions are now ACTIVE.					= Hotstrings are now ACTIVE.
Hotstring definitions are now SUSPENDED.				= Hotstrings are now SUSPENDED.
Hotstring definitions are still active.					= Hotstrings are still active.
Hotstring menu styling									= Hotstring menu styling
Hotstring was triggered! 								= Hotstring was triggered!
Hotstrings											= Hotstrings
Hotstrings have been loaded 								= Hotstrings have been loaded
HTML color RGB value, e.g. 00FF00							= HTML color RGB value, e.g. 00FF00
HTML RGB hex values										= HTML RGB hex values
I wish you good work with Hotstrings and DFTBA (Don't Forget to be Awsome)!	= Enjoy working with Hotstrings, and DFTBA (Don't Forget To Be Awesome)!
If no other key is entered, only one of both Windows keys can be used. Leave only one of them ticked.	= If no other key is entered, only one of both Windows keys can be used. Leave only one of them ticked.
If not finite, define tooltip timeout					= If yes, set the tooltip timeout
If something does not work, exit it and move the files of the previous version back from the folder:	= If something does not work, exit it and move the files of the previous version back from the folder:
If sound is enabled, define it							= If the sound is enabled, set it up
If you answer "Yes" definition existing in another library will not be changed.	= If you answer "Yes", the definition in the other library will not be changed.
If you answer "Yes" it will be overwritten with chosen settings.	= If you answer "Yes", it will be overwritten with the chosen settings.
If you answer "Yes", it will also be done automatically in the future.	= If you answer "Yes", it will also be done automatically in the future.
If you answer "Yes", new definition will be added just as you've entered it.	= If you answer "Yes", the new definition will be added exactly as you entered it.
If you answer "Yes", new definition will be added with no triggerstring option selected.	= If you answer "Yes", the new definition will be added without any triggerstring option.
If you answer "Yes", the existing file will be deleted. If you answer "No", the current task will be continued and new content will be added to existing file.	= If you answer "Yes", the existing file will be deleted. If you answer "No", the new content will be added to the existing file.
If you answer "Yes", the icon file will be downloaded. If you answer "No", the default AutoHotkey icon will be used. = If you answer "Yes", the icon file will be downloaded. If you answer "No", the default AutoHotkey icon will be used.
If you answer "Yes", the old file will be saved with extension changed from .csv to .old and new file with the filename and BOM will be saved.	= If you answer "Yes", the old file will be kept with the extension .old, and a new file with the BOM will be saved under the original name.
If you answer "Yes", then new definition will be created, but seleced special character will not be visible.	= If you answer "Yes", the new definition will be created, but the special character will not be visible.
If you answer "No", the application will exit with error no. 3 (not-recognized bom).	= If you answer "No", the application will exit with error no. 3 (BOM not recognized).
If you answer "No" edition of the current definition will be interrupted.	= If you answer "No", the new definition will not be added.
If you answer "No", you'll get a chance to try again.	= If you answer "No", you can correct it and try again.
If you answer "No", then you will get a chance to fix your new created definition.	= If you answer "No", you can correct the new definition.
If you apply "SI" or "MSI" or "SE" output function then some characters like	= If you use the output function "SI", "MSI" or "SE", characters such as
Immediate Execute (*) 									= Immediate Execute (*)
Import from .ahk to .csv 								= &Import from .ahk to .csv
Incorrect value. Select custom RGB hex value. Please try again.	= Incorrect value. Enter the custom color as an RGB value in hexadecimal form, e.g. 00FF00, and try again.
In order to display library content please at first select hotstring library	= To display the content of a library, select the library first
In order to restore default configuration, the current Config.ini file will be deleted. This action cannot be undone. Next application will be reloaded and upon start the Config.ini with default settings will be created.	= To restore the default configuration, the current Config.ini file will be deleted. This action cannot be undone. Then the application will be reloaded, and a new Config.ini with default settings will be created.
In these programs nothing is replaced, or only chosen libraries work. Only rules with a tick are used.	= In these programs nothing is replaced, or only chosen libraries work. Only rules with a tick are used.
information												= Information
Inside Word (?) 										= Inside Word (?)
In order to add similar definition to existing one use C option for both definitions (old and new) and change the case of triggerstrings.	= A definition with the same triggerstring, but in a different case of letters, already exists in this library. To keep both of them, use the option "Case Sensitive (C)" in both definitions.
In order to aplly new font style it's necesssary to reload the application.	= The application has to be reloaded to apply the new font size.
In order to aplly new font type it's necesssary to reload the application.	= The application has to be reloaded to apply the new font type.
In order to aplly new size of margin it's necesssary to reload the application.	= The application has to be reloaded to apply the new margin size.
In order to aplly new style it's necesssary to reload the application.	= The application has to be reloaded to apply the new style.
In order to change existing library filename at first select one from drop down list.	= To rename a library file, first select it from the drop-down list.
In order to edit library header please at first select library name from drop down list.	= To edit the header of a library, first select the library from the drop-down list.
In order to display library header please at first select library name from drop down list.	= To display the header of a library, first select the library from the drop-down list.
InputHookManager will read the keyboard, and triggerstrings will be recognized in layers. It can be switched off here at any time. Before you use it, exit version 1 of Hotstrings, Hotstrings2 and Hotstrings3.	= InputHookManager will read the keyboard, and triggerstrings will be recognized in layers. It can be switched off here at any time. Before you use it, exit version 1 of Hotstrings, Hotstrings2 and Hotstrings3.
is empty at the moment.									= is empty at the moment.
Introduction											= Introduction
It means other script threads are still running. Triggerstring tips are off for your convenience.	= The application keeps running. Triggerstring tips are switched off as well.
It means triggerstring tips state is restored and hotstring definitions will be triggered as usual.	= They are triggered as usual, and triggerstring tips are restored to their previous state.
It takes several seconds. Antivirus programs sometimes take such files for a virus by mistake.	= It takes several seconds. Antivirus programs sometimes take such files for a virus by mistake.
Ctrl cannot be used here, because the typed text is forgotten when Ctrl is pressed.		= Ctrl cannot be used here, because the typed text is forgotten when Ctrl is pressed.
Key to trigger definition								= Key to trigger definition
This shortcut is already used:		= This shortcut is already used:
Layer	= Layer
Layer {1}	= Layer {1}
Layer is active	= Layer is active
Layers configuration	= Layers configuration
Left Windows Key										= Left Win key
Left Windows key modifier								= Left Win key modifier
Libraries which are not selected in Layer 2 or Layer 3 belong to Layer 1. You can switch them and their triggerstring tips on and off in the menu Libraries.	= Libraries which are not selected in Layer 2 or Layer 3 belong to Layer 1. You can switch them and their triggerstring tips on and off in the menu Libraries.
Keyboard or mouse scrolling								= Keyboard or mouse scrolling
Keyboard or mouse selection								= Keyboard or mouse selection
Last hotstring undo function is currently unsuported for those characters, sorry.	= Sorry, hotstrings with these keys cannot be undone yet.
Leave this field empty and then press "Add/Edit hotstring (F9)" again to get GUI enabling file selection.	= To select the file in a window, leave this field empty and press "Add / Edit hotstring (F9)" again.
Let's make your PC personal again... 						= Let's make your PC personal again...
Libraries 											= &Libraries
Library content (F2, context menu)							= Library content (F2, context menu)
Library 												= Library
Library name:											= Library name:
Library has been exported								= The library has been exported
Library has been imported.								= The library has been imported.
Library OneDayOnly	= Library OneDayOnly
Library {1} has been emptied. Deleted definitions: {2}. A copy is in the Recycle Bin.	= Library {1} has been emptied. Deleted definitions: {2}. A copy is in the Recycle Bin.
Library {1} has not been emptied, because its copy could not be moved to the Recycle Bin.	= Library {1} has not been emptied, because its copy could not be moved to the Recycle Bin.
Library {1} is already empty.	= Library {1} is already empty.
Library {1} stays, but its definitions are not deleted any more.	= Library {1} stays, but its definitions are not deleted any more.
License												= License
License type											= License type
Light (default)										= Light (default)
lime													= lime
Link file (.lnk) was created in AutoStart folder		= A shortcut has been created in the Autostart folder
List of public libraries could not be downloaded. Check your Internet connection or download the files manually:	= The list of public libraries could not be downloaded. Check your Internet connection or download the files manually:
Load new and changed .csv files							= Load new and changed .csv files
Loading hotstrings from libraries... 						= Loading hotstrings from libraries...
Local version											= Your version
Logging of d(t, o, h)									= Log of triggered hotstrings
Log triggered hotstrings									= Log triggered hotstrings
maroon												= maroon
Max. no. of shown tips									= Max. number of displayed tips
Menu hotstring is triggered								= Menu hotstring is triggered
Menu position											= Menu position
Input (MinSendLevel) value								= Input (MinSendLevel) value
Minus - 												= Minus -
MIT license											= MIT license
Mode of operation										= Mode of operation
Move definition to another library							= Move definition to another library
Move (F8)												= Move (F8)
MSPaint.exe (Paint application) wasn't found or couldn't be run.	= Microsoft Paint (mspaint.exe) was not found or could not be run.
Name of the library cannot contain any of the following characters	= The name of a library cannot contain any of the following characters
navy													= navy
new rule	= new rule
New definition is identical with existing one. Please try again.	= The new definition is identical to the existing one, so nothing was changed.
New definition was added.								= The new definition has been added.
New settings are now applied.							= The new settings have been applied.
New shortcut (hotkey)									= New shortcut (hotkey)
no														= No
No Backspace (B0) 										= No Backspace (B0)
No EndChar (O) 										= No EndChar (O)
No libraries have been found!								= No libraries have been found!
Non-existing or corrupted file.							= The file does not exist or is corrupted.
Not Case-Conforming (C1)									= Not Case-Conforming (C1)
Number of fired hotstrings								= Number of triggered hotstrings
of													= of
OK													= &OK
olive												= olive
On start-up the local version of application was compared with repository version and difference was discovered:	= A new version is available. To install it: menu Application → Version / Update → Update now.
Open AutoHotkey Dash from the Start menu, choose Compile and agree to download it. Then try again.	= Open AutoHotkey Dash from the Start menu, choose Compile and agree to download it. Then try again.
Open current log (view only)								= Open current log (view only)
Open Config.ini in your default editor						= Open Config.ini in your default editor
Open Config.ini folder in Windows Explorer					= Open Config.ini folder in Windows Explorer
Open log folder in Windows Explorer						= Open log folder in Windows Explorer
Open libraries folder in Windows Explorer					= Open libraries folder in Windows Explorer
Opening Curly Bracket { 									= Opening Curly Bracket {
Opening Round Bracket ( 									= Opening Round Bracket (
Opening Square Bracket [ 								= Opening Square Bracket [
options													= Options
or													= or
Out. Fun.												= Out. Fun.
output function											= Output function
paused in {1}	= paused in {1}
pro														= pro
Question Mark ? 										= Question Mark ?
Quote " 												= Quote "
)"
	TransConst .= "`n
(Join`n `
Parameter has no value.									= The parameter has no value.
Parameter is missing within Config.ini or file is corrupted.	= The parameter is missing from Config.ini, or the file is corrupted.
Path to executable file is blank. Do you want to select it now from inteactive GUI?	= The path to the executable file is empty. Do you want to select the file now?
Path to picture file is blank. Do you want to select it now from inteactive GUI?	= The path to the picture file is empty. Do you want to select the file now?
Phrase to search for:									= Phrase to search for:
Picture (P)											= Picture (P)
pixels												= pixels
Please try again.										= Please try again.
Position of this window is saved in Config.ini.			= The position of this window has been saved in Config.ini.
Preview												= &Preview
Problem with reading parameter							= There was a problem with reading the parameter
Problem with writing parameter							= There was a problem with writing the parameter
Program	= Program
Program: choose it from the list of running ones, or type the name of its file, e.g. game.exe	= Program: choose it from the list of running ones, or type the name of its file, e.g. game.exe
Public library:											= Downloaded public libraries:
purple												= purple
question												= Question
Recognized encoding of the file:						= Detected encoding of the file:
red													= red
Reload												= Reload
reload Hotstrings application							= reload the application
Reload in default mode									= Reload in default mode
Reload in silent mode									= Reload in silent mode
Rename selected library filename						= Rename the selected library file
Right Windows Key										= Right Win key
Right Windows key modifier								= Right Win key modifier
Hotstring text is blank. Do you want to proceed?		= The hotstring is empty. Do you want to proceed?
Repository version										= Last released version
Required content is copied to the Clipboard				= The path has been copied to the clipboard.
Required encoding: UTF-8 with BOM.	= Required encoding: UTF-8 with BOM.
Reset Recognizer (Z)									= Reset Recognizer (Z)
Restore default										= Restore default
Restore default configuration								= Restore default configuration
Restore default hotkey									= Restore default hotkey
Row													= Row
Run (R)												= Run (R)
run web browser, enter Hotstrings webpage				= open the web page of Hotstrings
Sandbox												= Sandbox
Save && Close											= Save && Close
Save changed libraries to .csv files					= Save changed libraries to .csv files
Save hotstrings and hotkeys to .txt	= Save hotstrings and hotkeys to .txt
Save position of application window						= &Save the position of the window
Save window position									= Save window position
Search by: 											= Search by:
Search Hotstrings 										= Search Hotstrings
Search (F3)											= &Search (F3)
Select a row in the list-view, please!					= First select a row in the table.
Select executable file									= Select an executable file
Select hotstring library									= Select hotstring library
Selected definition d(t, o, h) will be deleted. Do you want to proceed?	= The selected definition will be deleted. Do you want to proceed?
Select hotstring output function 							= Select hotstring output function
Select libraries which belong to this layer. Each library belongs to one layer only.	= Select libraries which belong to this layer. Each library belongs to one layer only.
Select picture filename									= Select a picture file
Select the target library: 								= Select the target library:
Select triggerstring option(s)							= Select triggerstring option(s)
selection												= selection
Semicolon ; 											= Semicolon ;
Output (SendLevel) value									= Output (SendLevel) value
Set Clipboard Delay										= Set Clipboard Delay
Shortcut (hotkey) definition								= Shortcut (hotkey) definition
Shortcut (hotkey) definitions								= Shortcut (hotkey) definitions
Shortcuts available for active triggerstring tips:		= Keys which work in active triggerstring tips:
Shortcuts available for hotstring menu:					= Keys which work in the hotstring menu:
show application statistics								= show the statistics
Show intro											= Show intro
Show Introduction window after application is restarted?	= Show the Introduction window at startup
Show library header										= Show library header
Show Sandbox											= Show Sandbox
Events: signalling										= Events: signaling
silent													= silent
Silent mode											= Silent mode
Single libraries can be chosen only with InputHookManager: menu Configuration → Use InputHookManager and layers → enable.	= Single libraries can be chosen only with InputHookManager: menu Configuration → Use InputHookManager and layers → enable.
silver												= silver
Size of font											= Size of font
Size of margin:										= Size of margin:
Slash / 												= Slash /
Something went wrong on time of file removal.			= The file could not be deleted.
Something went wrong on time of file rename. Perhaps file was occupied by any process?	= The file could not be renamed. It may be in use by another program.
Something went wrong on time of processint d(t, o, h)	= The definition could not be processed.
Something went wrong with hotstring EndChars			= The EndChars could not be set.
Something went wrong with link file (.lnk) creation		= The shortcut (.lnk) could not be created.
Sort menu hotstrings by usage	= Sort menu hotstrings by usage
Sound duration [ms]										= Sound duration [ms]
Sound enable											= Enable sound
Sound frequency										= Sound frequency
Sound test											= Sound test
Sorting order											= Sorting order
Sorry, it's not allowed to use combination of Caps Lock, Scroll Lock and Num Lock for the same purpose.	= Sorry, only one of the keys Caps Lock, Scroll Lock and Num Lock can be selected.
Sorry, it's not allowed to use ordinary hotkey combined with Caps Lock or Scroll Lock or Num Lock.	= Sorry, a shortcut cannot be combined with Caps Lock, Scroll Lock or Num Lock.
"SP" or SendPlay may have no effect at all if UAC is enabled, even if the script is running as an administrator. For more information, refer to the AutoHotkey FAQ (help).	= The output function "SendPlay (SP)" may have no effect at all if UAC is enabled, even if the application runs as administrator. For more information, see the AutoHotkey FAQ.
Space												= Space
Special function 1 (S1)									= Special function 1 (S1)
Special function 2 (S2)									= Special function 2 (S2)
started												= started
Start-up time											= Start-up time
Static hotstrings 										= &Static hotstrings
Static triggerstring / hotstring menus						= Static triggerstring / hotstring menus
Style of GUI											= Style of GUI
Such file already exists								= This file already exists
suspend triggerstrings tips and hotstrings				= suspend or activate hotstrings and triggerstring tips
)"

TransConst .= "`n
(Join`n `
switched off											= switched off
Tab 													= Tab 
teal													= teal
these libraries do not work: {1}	= these libraries do not work: {1}
these libraries work only there: {1}	= these libraries work only there: {1}
Test styling											= Test styling
Test styling preview										= Test styling preview
The application will be reloaded with the new language file. 	= The application will be reloaded with the new language file.
The clipboard is used by another program. Please try again.	= The clipboard is used by another program. Please try again.
The compiler Ahk2Exe is not installed.	= The compiler Ahk2Exe is not installed.
The application has to be reloaded to apply the change.	= The application has to be reloaded to apply the change.
The application was not updated.	= The application was not updated.
The application was updated from version {1} to {2}.	= The application was updated from version {1} to {2}.
The current log file									= The current log file
The database with definitions cannot be opened.			= The database with definitions cannot be opened.
The definition was moved to another library.			= The definition has been moved to another library.
The executable file could not be created.	= The executable file could not be created.
The executable file has been created:	= The executable file has been created:
The executable file is being created…	= The executable file is being created…
The following folder wasn't created for some reason		= The following folder could not be created
The library  											= The library 
The following application was not found or could not be run	= The following application was not found or could not be run
The following default value								= The following default value
The following file(s) haven't been downloaded as they are already present in the location	= The following files were not downloaded, because they already exist in this location
The library has been deleted, its content have been removed from memory.	= The library has been deleted, and its definitions have been removed from memory.
The new version is being downloaded and checked…	= The new version is being downloaded and checked…
The picture file was not found:	= The picture file was not found:
The present file will be replaced.	= The present file will be replaced.
The present version is kept in the folder:	= The present version is kept in the folder:
The following definition has been deleted				= The following definition has been deleted
The following files could not be downloaded				= The following files could not be downloaded
The following hotstrings were not imported, because they run code or contain characters reserved by Hotstrings	= The following hotstrings were not imported, because they run code or contain characters reserved by Hotstrings
The following icon file does not exist in the application folder	= The following icon file does not exist in the application folder
The following libraries were loaded						= The following libraries were loaded
The following library files could not be saved			= The following library files could not be saved
The following library files were changed outside of Hotstrings	= The following library files were changed outside of Hotstrings
The following library files were not loaded, because they contain errors	= The following library files were not loaded, because they contain errors
The following library files were saved					= The following library files were saved
The last version could not be checked. Is there a connection to the Internet?	= The last version could not be checked. Is there a connection to the Internet?
There is the only one library, so you can't move definition to another library.	= There is only one library, so the definition cannot be moved to another one.
This copy was made with Git. Please update it with Git, otherwise your changes could be lost:	= This copy was made with Git. Please update it with Git, otherwise your changes could be lost:
This is the first start of the application. Where would you like to keep its files: settings, definitions, languages and log?	= This is the first start of the application. Where would you like to keep its files: settings, definitions, languages and log?
This file is not a picture which can be copied:	= This file is not a picture which can be copied:
This language file does not exist. English will be used.	= This language file does not exist. English will be used.
The same triggerstring exists also in the following libraries	= The same triggerstring also exists in the following libraries
The selected file is empty. Process of import will be interrupted.	= The selected file does not contain any definitions, so nothing was imported.
At first select library name which you intend to delete.	= First select the library you want to delete.
The selected triggerstring already exists in destination library file:	= The selected triggerstring already exists in the destination library:
The triggerstring										= The triggerstring
The (triggerstring, hotstring) definitions have been uploaded from library file	= The definitions from the following library file have been loaded into memory
The (triggerstring, hotstring) definitions stored in the following library file have been unloaded from memory	= The definitions from the following library file have been removed from memory
The selected file is empty. Process of export will be interrupted.	= The selected library is empty, so nothing was exported.
The selected library file will be permanently deleted.	= The selected library file will be permanently deleted.
There are no new or changed library files.				= There are no new or changed library files.
There is no Libraries subfolder and no library (*.csv) file exists!	= There is no Libraries folder and no library file (*.csv).
This library was changed also in Hotstrings. These changes would be lost.	= This library was also changed in Hotstrings. These changes would be lost.
This option is valid									= If some hotstrings are not pasted from the clipboard, increase this value. `nThis option applies to the output functions CL and MCL.
Timeout value [ms]										= Timeout value [ms]
Tilde (~) key modifier									= Tilde (~) key modifier
Tip: If you copy text from PDF file it's adviced to remove them.	= Tip: If you have copied the text from a PDF file, it is best to remove them.
Tips are shown after no. of characters					= Number of characters after which tips are displayed
Title of the window contains	= Title of the window contains
Title of the window contains (optional; useful for pages in a web browser)	= Title of the window contains (optional; useful for pages in a web browser)
to activate											= to activate
to toggle												= to toggle
to the file											= to the file
toggle triggerstrings tips and hotstrings				= switch triggerstring tips on or off
Toggle main GUI										= Toggle main GUI
Toggle trigger characters (↓ or EndChars)					= &Toggle trigger characters (↓ or EndChars)
Tooltip: "Hotstring was triggered"						= Tooltip: "Hotstring was triggered"
Tooltip: "Undid the last hotstring"						= Tooltip: "Undid the last hotstring"
Tooltip enable											= Enable tooltip
Tooltip position										= Tooltip position
Tooltip test											= Tooltip test
Tooltip timeout										= Tooltip timeout
to undo.												= to undo.
(triggerstring, hotstring) definitions					= definitions
Trigger Opt.											= Trigger Opt.
Triggers												= Triggers
Triggerstring 											= Triggerstring
Triggerstring cannot be empty if you wish to add new hotstring	= The triggerstring cannot be empty if you want to add a new hotstring
Triggerstring contains only white characters. Are you sure to continue?	= The triggerstring contains only spaces or tabs. Are you sure you want to continue?
Triggerstring tips 										= Triggerstring tips
Triggerstring tips  are now								= Triggerstring tips are now
Triggerstring tips have been loaded from the following library file to memory:	= Triggerstring tips from the following library are now displayed:
Triggerstring tips related to the following library file have been unloaded from memory:	= Triggerstring tips from the following library are no longer displayed:
Triggerstring tips active								= Triggerstring tips active
Triggerstring tips styling								= Triggerstring tips styling
Triggerstrings will be recognized by AutoHotkey, as before. Layers will not be used.	= Triggerstrings will be recognized by AutoHotkey, as before. Layers will not be used.
Typeface color											= Typeface color
Typeface font											= Typeface font
Typeface size											= Typeface size
)"

TransConst .= "`n
(Join`n `
Underscore _											= Underscore _
Undo the last hotstring									= Undo the last hotstring
up													= up
Undid the last hotstring 								= Undid the last hotstring
Use InputHookManager and layers	= Use InputHookManager and layers
Version / Update										= Version / Update
Version												= Version
Visit public libraries webpage							= Visit the web page of public libraries
warning													= Warning
Warning, code generated automatically for definitions based on menu, see documentation of Hotstrings application for further details.	= Warning: this code was generated automatically from a hotstring menu. For details, see the documentation of Hotstrings.
was written to the file									= was written to the file
Welcome to Hotstrings application!						= Welcome to Hotstrings!
What happens there	= What happens there
white												= white
will be used.											= will be used.
Would you like now to add BOM to this file?				= Would you like to add the BOM to this file now?
Would you like to download it?							= Would you like to download it?
yellow												= yellow
yes														= Yes
You can switch it off: menu Configuration, Use InputHookManager and layers.	= You can switch it off: menu Configuration, Use InputHookManager and layers.
You can download free libraries later: menu Libraries → Download public libraries.	= You can download free libraries later: menu Libraries → Download public libraries.
You have pressed Esc, which cancels editing of the header, but the edit field is not empty. Would you like to save it?	= You have pressed Esc, which cancels editing of the header, but the edit field is not empty. Would you like to save it?
You have the newest version.	= You have the newest version.
No: reject them.											= No: reject them.
Yes: save them.											= Yes: save them.
You've changed at least one configuration parameter, but didn't yet apply it.	= You have changed at least one setting, but you have not applied the change yet.
You've left no triggerstring option selected. It is strongly recommended to mark at least "Z". Unless you know what you're doing.	= You have not selected any triggerstring option. Unless you know what you are doing, it is strongly recommended to select at least "Reset Recognizer (Z)".
Your hotstring definition contain one of the following characters:	= The last hotstring contains one of the following keys:
Your settings, libraries and database stay unchanged.	= Your settings, libraries and database stay unchanged.
Your current screen coordinates have changed. For example you've unplugged your laptop from docking station. Your settings in .ini file will be adjusted accordingly.	= The layout of your screens has changed, for example because you have disconnected your laptop from a docking station. The settings in Config.ini will be adjusted accordingly.
↓ Click here to select hotstring library ↓					= ↓ Click here to select hotstring library ↓
{1} was started before {2}. In this order hotstrings do not work, because each character is recognized twice.	= {1} was started before {2}. In this order hotstrings do not work, because each character is recognized twice.
{1} could not be restarted. Please exit it and start it again, otherwise hotstrings will not work.	= {1} could not be restarted. Please exit it and start it again, otherwise hotstrings will not work.
{Up} or {Down} or {Home} or {End} or {PgUp} or {PgDown}	= {Up}, {Down}, {Home}, {End}, {PgUp} or {PgDown}
ShowInfoText											= To open the main window, press the shortcut Win + Ctrl + H. `n`nSuggested steps after installation: `n`n1. Download libraries (files with definitions): menu Libraries → Download public libraries. `n`n2. Answer "Yes" to the question about loading them. The definitions work at once. `n`n3. The application is ready to use after the first start. Its settings are available in the menu Configuration. `n`n4. If you do not need the main window, you can run the application in silent mode: menu Application → Reload → Reload in silent mode.
)"
	TransConst .= "`n
(Join`n `
F_TI_ImmediateExecute									= * (asterisk): An EndChar (e.g. Space, ., or Enter) is not required to trigger the hotstring. For example:`n`n:*:j@::jsmith@somedomain.com`n`nThis hotstring is triggered as soon as you type the @ character.
F_TI_InsideWord										= ? (question mark): The hotstring will be triggered even when it is inside another word; `n`nthat is, when the character typed immediately before it is alphanumeric. `nFor example, if :?:al::airline is a hotstring, `ntyping "practical " would produce "practicairline ".
F_TI_NoBackSpace										= B0: The triggerstring you have typed is not erased. `n`nTo move the caret 5 places to the left, use {left 5}. `nFor example, the following hotstring produces "<em></em>" and moves the caret between the tags: `n`n:*b0:<em>::</em>{left 5}
F_TI_NoEndChar											= O: Omit the ending character of auto-replace hotstrings when the replacement is produced. `n`nThis is useful when you want a hotstring to be kept unambiguous by still requiring an ending character, `nbut don't actually want the ending character to be shown on the screen. `nFor example, if :o:ar::aristocrat is a hotstring, typing "ar" followed by the spacebar will produce "aristocrat" with no trailing space, `nwhich allows you to make the word plural or possessive without having to press Backspace.
F_TI_OptionResetRecognizer								= Z: Resets the hotstring recognizer each time the hotstring is triggered. `n`nIn other words, the application starts waiting for an entirely new hotstring and ignores everything you have typed before. `nThis can prevent unwanted triggering of hotstrings.
F_TI_CaseConforming										= This is the default option. The case of the hotstring depends on how you type the triggerstring. `n`nIf you type it in all caps, the hotstring is also written in all caps. `n`nIf you type only its first letter in caps, `nthe first letter of the hotstring is also capitalized (if it is a letter). `n`nIn all other cases the hotstring is written exactly as defined.
F_TI_CaseSensitive										= C: Case sensitive. `n`nThe triggerstring has to be typed in exactly the same case as in the definition.
F_TI_NotCaseConforming									= C1: Do not conform to typed case. `n`nUse this option to make the hotstring case insensitive `nand to prevent it from conforming to the case of the characters you type.
F_TI_CapitalizeEachWord									= C2: Capitalize each word. `n`nIf you type only the first letter of the triggerstring in caps, `nthe first letter of each word in the hotstring is capitalized. `nIf you type the triggerstring in all caps, the hotstring is also written in all caps. `nIn all other cases the hotstring is written exactly as defined.
F_TI_EnterTriggerstring									= Enter the triggerstring: the abbreviation you want to type. `n`nTip 1: To change the case of an abbreviation, do not select any triggerstring option, `ne.g. ascii → ASCII. `n`nTip 2: To replace an abbreviation with its full text, `nend the triggerstring with "/" and select the option Immediate Execute (*).
TI_SHOF													= Select the function that will be used to write the hotstring. `n`nAvailable options: `n`nSendInput (SI): This is usually the best method because of its speed and reliability. `nUnder most conditions even long strings are written almost instantly. `nBecause it is so fast, it is less likely that another window appears unexpectedly and intercepts the keystrokes. `nAnything the user types in the meantime is postponed. `n`nClipboard (CL): The hotstring is pasted from the clipboard. `nThis is the fastest method for long hotstrings. Its disadvantage is the delay `nwhich the operating system needs to paste the content into some windows. `nTo change this delay, use the menu "Clipboard Delay (F7)". `n`nMenu & SendInput (MSI): One triggerstring can be used to enter up to 7 hotstrings, which are displayed as a list (menu). `nThe selected hotstring is written with SendInput (SI). `n`nMenu & Clipboard (MCL): One triggerstring can be used to enter up to 7 hotstrings, which are displayed as a list (menu). `nThe selected hotstring is pasted from the clipboard (CL). `n`nSendRaw (SR): All characters, including the special characters ^+!#{}, are written literally: `n{Enter} is not translated to the Enter key, ^c is not translated to Ctrl+C, etc. `n`nSendPlay (SP): It can "play back" keystrokes in a broader variety of games than the other methods. `nFor example, a particular game may accept hotstrings only if they use SendPlay. `n`nSendEvent (SE): Sends keystrokes with the same method as the Send command before version 1.0.43 of AutoHotkey.
TI_EnterHotstring										= Enter the hotstring: the text that replaces the triggerstring. `n`nTip: You can use special key names in curly brackets. For example, {left 5} moves the caret 5 characters to the left.`n{Backspace 3} or {BS 3} removes 3 characters. `n`nSpaces and tabs at the end of the hotstring are removed. `nTo keep them, put an accent/backtick (`) after them. `n`nThe characters ^+!#{} have a special meaning, unless you use the function SendRaw (SR). `nTo write such a character, put it in curly brackets. `nFor example: {+}48 600 000.
TI_AddComment											= You can add an optional comment to the definition. `n`nThe comment can be up to 96 characters long. `n`nTip: Put here a link to Wikipedia or to another page which describes the text.
TI_SelectHotstringLib									= Select the library (.csv file) for the definition. `nBy default library files are located in the folder C:\Users\<UserName>\AppData\Local\HotstringsV2\Libraries.
TI_LibraryContent										= Press F2 to go to the table, then press ↑ or ↓ to move up or down. `n`nIf you press Enter, the selected definition is loaded into the left part of this window. `n`nPress the context menu key or Shift + F10 to display a menu with additional options: `n     * Show library header `n     * Edit library header `n`n     * Move definition to another library `n     * Delete the selected definition `n     * Enable/disable the selected definition
TI_Sandbox												= The sandbox is an edit field in which you can try out your definitions. `nIt can be switched on and off (Ctrl + F6), and it moves when you resize the main window.
TI_LibStats												= Three numbers: `n`n1) definitions in the selected library, `n2) all loaded definitions, `n3) all loaded definitions together with all positions of hotstring menus. `n`nFor example, if one of 7701 definitions is a menu with 5 positions, and no library is selected: 0 / 7701 / 7706.
F_HK_CallGUIInfo										= Note: this shortcut works in the whole operating system. Before you change it, make sure that no other application uses the new one.`n`nIt opens the main window of Hotstrings, even if the window is minimized or hidden.
F_HK_GeneralInfo										= You can enter any combination of Shift, Ctrl and Alt with another key. `n`nTo add a Windows key, tick Left Win key modifier or Right Win key modifier. `nIf both are ticked, any of them can be pressed.
F_HK_ClipCopyInfo										= Note: this shortcut works in the whole operating system. Before you change it, make sure that no other application uses the new one. `n`nIf the main window of Hotstrings exists (it may be minimized), this shortcut copies the content of the clipboard to the field "Enter hotstring". `nIn this way you can prepare a new definition much faster.
F_HK_TriggerDefInfo										= If you press this key after a triggerstring, the definition is triggered, as if you had typed a trigger character, e.g. a space. The character itself is not written.`n`nExample: definition btw → by the way. Type btw and press this key: you get by the way, without a space after it.`n`nA Windows key alone: tick Left or Right Win key modifier and leave the field empty (None).`n`nTo switch it off, clear the field (Backspace), leave all boxes empty and press "Apply new hotkey".
F_HK_UndoInfo											= Note: this shortcut works in the whole operating system. Before you change it, make sure that no other application uses the new one.`n`nIt undoes the last hotstring. The result depends on the position of the caret.
F_HK_TildeModInfo										= If this option is selected, the key also keeps its original function: it is not hidden from the operating system.
T_HMenuPosition											= Choose where the hotstring menu is displayed.`n`nWarning: some applications do not report the position of the caret. `nIn such a case the menu is displayed at the cursor.
T_SBackgroundColorInfo									= Select one of the 16 predefined HTML colors from the drop-down list, `nor type an RGB value in hexadecimal form (e.g. FF0000 for red) in the field next to it. `nThe field always shows the value of the selected color. If you change it, the list shows "custom". `nThe selected color is used as the background of the on-screen menu.
T_STypefaceColor										= Select one of the 16 predefined HTML colors from the drop-down list, `nor type an RGB value in hexadecimal form (e.g. FF0000 for red) in the field next to it. `nThe field always shows the value of the selected color. If you change it, the list shows "custom". `nThe selected color is used as the font color of the on-screen menu.
T_STypefaceFont											= Select one of the predefined fonts from the drop-down list. `nThe selected font is used in the on-screen menu.
T_STypefaceSize											= Select one of the predefined font sizes from the drop-down list. `nThe selected size is used in the on-screen menu.
T_StylPreview											= Press the button "Test styling" to preview the selected settings below.
T_SoundEnable											= A sound can be played each time the event takes place. `nYou can choose its note and duration.`n`nFrequency: one of 88 piano notes: number of the key from left to right, name of the note, frequency. `nThe note is played as soon as you choose it. You can also go through the list with the keys ↑ and ↓.`n`nDuration: you can move the slider in the following ways: `n`n1) drag the bar with the mouse; `n2) click inside the track of the bar with the mouse; `n3) turn the mouse wheel while the control has focus; `n4) press one of these keys while the control has focus: ↑, →, ↓, ←, PgUp, PgDn, Home or End. `n`nPgUp / PgDn change the value by 50. `nDuration: 50 ÷ 2 000 [ms]. `n`nTip: The recommended duration is between 100 and 400 ms. The lowest notes are hardly audible on small loudspeakers.
T_TooltipEnable											= You can switch the tooltip of this event on or off: `n"Hotstring was triggered! [Shortcut] to undo." or "Undid the last hotstring". `nIf it is on, it is displayed each time the event takes place. `nYou can also set its timeout, position and sound.
T_TooltipPosition										= Choose where the tooltip is displayed.`n`nWarning: some applications do not report the position of the caret. `nIn such a case the tooltip is displayed at the cursor.
T_TooltipTimeout										= A tooltip without a timeout stays on the screen until the next event. `nIt is advisable to set a timeout. `n`nYou can move the slider in the following ways: `n`n1) drag the bar with the mouse; `n2) click inside the track of the bar with the mouse; `n3) turn the mouse wheel while the control has focus; `n4) press one of these keys while the control has focus: ↑, →, ↓, ←, PgUp, PgDn, Home or End. `n`nPgUp / PgDn change the value by 500 ms. `nRange: 500 ÷ 10 000 [ms].
T_TriggerstringTips										= Triggerstring tips help you to recognize which triggerstrings are defined. `nThey are displayed as a short list while you are typing.`n`nTheir colors and font can be changed in the menu Configuration → Events: styling.
T_TtSortingOrder										= Decide how triggerstring tips are sorted in the list. `nThere are two options, which can be used at the same time: alphabetically and by length. `nPress the button "Tooltip test" to see the difference.
T_TtMaxNoOfTips											= Maximum number of triggerstring tips in the list. `n`nIf more tips are available, only this number of them is displayed. `nThe list can also be shorter.
T_TtNoOfChars											= Triggerstring tips can be displayed only after you have typed a few characters. `nE.g. if this parameter is set to 2, the list appears after you have typed at least 2 characters of an existing triggerstring.
T_ATT1													= If active triggerstring tips are enabled, you can use keyboard shortcuts `nto enter one of the triggerstrings from the displayed list. `n`nShortcuts: `n`nControl + Enter: enter the selected triggerstring `nControl + ↓ or Control + ↑: move down or up in the list `nControl + Tab or Control + Shift + Tab: move down or up in the list
T_TtComposition											= Decide which columns are displayed in the list. `n`nEach additional column makes the window wider.
T_SMT2													= This option displays a permanent, "static" window, `nin which you can always find the current triggerstring tips and hotstring menus. `n`nIts appearance depends on the settings in the other tabs.
)"
	TransA					:= V1_Assoc()	;this associative array (global) is used to store translations of this application text strings
	
	if (decision[1] = "create")
	{
		F_RefreshEnglishTxt(decision[2] . "\" . "English.txt", TransConst)
		if (!FileExist(decision[2] . "\" . "English.txt"))
		{
			ExitValue := 14
			V1_MsgBox(c_MB_I_Error, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . "Error", "English.txt" . A_Space . "could not be created." . A_Space . "The application will be closed." . "`n`n" . decision[2] . "\" . "English.txt" . "`n`n" . "Error no." . A_Space . ExitValue . ".")	;these text strings cannot be localized
			ExitApp(ExitValue)		;Config.ini file couldn't be created for some reason. Exiting.
		}
	}	
	
	if (decision[1] = "load")
	{
		F_ParseLanguageFile(TransConst)	;texts which are missing in the file, e.g. in a file of an older version, stay in English
		if (ini_Language = "English.txt")
		{
			F_RefreshEnglishTxt(decision[2] . "\" . ini_Language, TransConst)
			return
		}
		v_TheWholeFile := V1_FileRead(decision[2] . "\" . ini_Language)
		if (V1_ErrorLevel)
		{
			V1_MsgBox(c_MB_I_Error + c_MB_B_OK, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["Error"], ini_Language . A_Space . F_Text("could not be read. English texts will be used."))	;these text strings cannot be localized
			return
		}	
		F_ParseLanguageFile(v_TheWholeFile)
		return
	}
	F_ParseLanguageFile(TransConst)
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_ParseLanguageFile(argument)	;each line: name of the text = displayed text
{
	global	;assume-global mode
	local 	Position := 0, key := "", val := ""

	Loop Parse, argument, "`n", "`r"
	{
		Position := InStr(A_LoopField, "=")
		if (!Position) or (SubStr(LTrim(A_LoopField), 1, 1) = ";")
			Continue
		key := Trim(SubStr(A_LoopField, 1, Position - 1), " `t"), val := Trim(SubStr(A_LoopField, Position + 1), " `t")
		if (key != "") and (val != "")	;text without translation stays in English
			TransA[key] := val
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_RefreshEnglishTxt(File, Content)	;English.txt always contains current texts of the application; the previous file is kept as English.old
{
	if (FileExist(File)) and (StrReplace(V1_FileRead(File), "`r") == Content)
		return
	V1_FileDelete(File . ".tmp"), V1_FileAppend(Content, File . ".tmp", "UTF-8")
	if (V1_ErrorLevel)	;the folder is protected: texts are in memory, so the application works
		return
	if (FileExist(File))
		V1_FileMove(File, SubStr(File, 1, -4) . ".old", 1)
	V1_FileMove(File . ".tmp", File, 1)
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_CheckCreateLogFolder()
{
	global	v_ScriptDir
	if (!InStr(FileExist(v_ScriptDir . "\Log"), "D"))
		F_CreateFolder(v_ScriptDir . "\Log")
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_CreateFolder(folder)
{
	global	;assume-global mode of operation
	local	ExitValue := 9

	V1_FileCreateDir(folder)
	if (V1_ErrorLevel)
	{
		ExitValue := 9
		V1_MsgBox(c_MB_I_Error, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["error"], TransA[ "The following folder wasn't created for some reason"] . ":" . "`n`n" . folder . "`n`n" . TransA["Exiting"] . "." . "`n`n" . TransA["Error no."] . A_Space . ExitValue . ".")
		ExitApp(ExitValue) ; subfolder wasn't created for some reason.
	}	
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_LoadEndChars() ;Load from Config.ini 
{
	global	;assume-global mode
	local	vOutputVarSection := "", key := "", val := "", tick := false, LastKey := ""
	
	HotstringEndChars 	:= ""
	a_HotstringEndChars := V1_Assoc()
	
	vOutputVarSection := V1_IniRead(ini_HADConfig, "EndChars")
	Loop Parse, vOutputVarSection, "=`n", "`r" A_Tab
	{
		if !(tick)
		{
			key := A_LoopField
			tick := true
		}
		else
		{
			val := A_LoopField
			tick := false
			if (val)
			{
				Switch key, false
				{
					Case "Space": 	HotstringEndChars .= A_Space
					Case "Enter": 	HotstringEndChars .= "`n"
					Case "Tab":	HotstringEndChars .= "`t"
					Default:
					LastKey := SubStr(key, -1)
					HotstringEndChars .= LastKey
				}
			}
		}			
		a_HotstringEndChars[key] := val
	}
	
	Try
		Hotstring("EndChars", HotstringEndChars), o_Layers.EndChars := HotstringEndChars
	Catch
		V1_MsgBox("16", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Error"], TransA["Something went wrong with hotstring EndChars"] . "`n`n" . "EndChars" . ":" . A_Space . HotstringEndChars)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Validate_IniParam(&IniParam, IniFilename, Section, Parameter)
{
	global	;assume-global mode of operation
	local	temp := ""

	temp := F_Read_IniParam(&IniParam, IniFilename, Section, Parameter)
	if (temp = "ERROR") or (temp = "")
	{
		V1_IniWrite(IniParam, IniFilename, Section, Parameter)
		if (V1_ErrorLevel)
		{
			V1_MsgBox(c_MB_I_Exclamation, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["error"], TransA["Problem with writing parameter"] . A_Space . Parameter . A_Space . TransA["to the file"] . "`n" . IniFilename . "`n`n" . TransA["Non-existing or corrupted file."] . A_Space . TransA["The following default value"] . "`n" . IniParam . "`n" . TransA["will be used."])
		}
		else
			V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Default value of"] . A_Space . Parameter . A_Space . TransA["was written to the file"] . "`n" . IniFilename . "`n`n" . TransA["The following default value"] . "`n" . IniParam . "`n" . TransA["will be used."])
	}
}	
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CheckCreateLanguageTxt(FileName)
{
	global	;assume-global mode of operation
	local	Folder := v_ScriptDir . "\Languages"

	if (FileExist(Folder . "\" . FileName))
		return F_LoadCreateTranslationTxt("load", Folder)
	if (FileName != "English.txt")
		V1_MsgBox(c_MB_I_Exclamation, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], Folder . "\" . FileName . "`n`n" . F_Text("This language file does not exist. English will be used."))
	F_CheckFolderCreateTranslationTxt(Folder)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CheckFolderCreateTranslationTxt(folder)
{
	if (!InStr(FileExist(folder), "D"))
		F_CreateFolder(folder)
	F_LoadCreateTranslationTxt("create", folder)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CheckDuplicates()	;Checks if second instance of script or executable isn't running
{
	global	;assume-global mode of operation
	local	IfExistSF_exe 	:= false
		,	IfExistSF_ahk 	:= false
		,	ScriptNoExt	:= SubStr(A_ScriptName, 1, -4)
		,	PID			:= DllCall("GetCurrentProcessId")

	if (F_IsAnotherExe(ScriptNoExt . ".exe"))
		IfExistSF_exe := true
	V1_Process("Exist", ScriptNoExt . ".ahk")
	if (V1_ErrorLevel != 0) and (V1_ErrorLevel != PID)	;name of the process is returned in V1_ErrorLevel variable if it is different than 0
		IfExistSF_ahk := true

	if (IfExistSF_exe) or (IfExistSF_ahk)
	{
		V1_MsgBox(c_MB_I_Exclamation, A_ScriptName, F_Text("Another instance of this application is already running") . ":" . "`n`n" . (IfExistSF_exe ? ScriptNoExt . ".exe" : ScriptNoExt . ".ahk"))
	}	
	; OutputDebug, % "IfExistSF_exe:" . IfExistSF_exe . A_Space . "IfExistSF_ahk:" . IfExistSF_ahk . "`n"
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
