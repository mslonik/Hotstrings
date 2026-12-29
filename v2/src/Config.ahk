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
F_VerUpdDownload()	;HotstringsV2 consists of several files, so they are replaced by the user; overwriting of this script with one downloaded file would destroy the application
{
	global	;assume-global mode
	
	V1_MsgBox("65", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], F_Text("The web browser will download the current version as a .zip file.") . "`n`n"
		. "1. " . F_Text("Exit Hotstrings.") . "`n" . "2. " . F_Text("Unpack the folder v2 from the .zip file and replace the old files in the folder:") . "`n    " . A_ScriptDir . "`n" . "3. " . F_Text("Run Hotstrings again.") . "`n`n"
		. F_Text("Your settings, libraries and database are not a part of the .zip file, so they stay unchanged."))
	if (V1_MsgResult = "OK")
		V1_Run("https://github.com/mslonik/Hotstrings/archive/HEAD.zip")	;HEAD: main branch, whatever its name is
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
F_ServerVersion()	;version from the main branch of the repository, "" if it is not available
{
	local	M := ""
	return RegExMatch(F_WebText("https://raw.githubusercontent.com/mslonik/Hotstrings/HEAD/v2/HotstringsV2.ahk"), 'AppVersion\s*:=\s*"(\d+\.\d+\.\d+)"', &M) ? M[1] : ""
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_VerUpdCheckServ(param*)	;param[1] := {"OnStartUp", "ReturnResult" or by default just show server version}
{
	global	;assume-global mode
	local	ServerVer := F_ServerVersion()

	Switch param[1], false
	{
		Case "OnStartUp":
			if (ServerVer != "") and (ServerVer != AppVersion)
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
		A_StringCaseSense := false
	}
	else
		ShortcutLong := "None"
	return ShortcutLong
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_InterpretNewDynHK(WhichHK)
{
	global	;assume-global mode of operation
	local	DynVarRef1 := "", DynVarRef2 := "", WindowKey := false, TildeKey := false, vCapsLock := false , vScrollLock := false, vNumLock := false, WhichHotkey := ""

	DynVarRef1 := "ini_HK_" . WhichHK
,	DynVarRef2 := "HK_" . WhichHK
	WindowKey := V1_GuiControlGet("", IdShortDefCB1)
	TildeKey := V1_GuiControlGet("", IdShortDefCB2)
	vScrollLock := V1_GuiControlGet("", IdShortDefCB3)	;ScrollLock
	vCapsLock := V1_GuiControlGet("", IdShortDefCB4)	;CapsLock
	vNumLock := V1_GuiControlGet("", IdShortDefCB5)	;NumLock
	WhichHotkey := V1_GuiControlGet("", IdShortDefH1)	;hotkey edit field

	if (WhichHotkey and vCapsLock) or (WhichHotkey and vScrollLock) or (WhichHotkey and vNumLock)
		V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], TransA["Sorry, it's not allowed to use ordinary hotkey combined with Caps Lock or Scroll Lock or Num Lock."] . "`n`n"  . TransA["Please try again."])
	if (WhichHotkey)
	{
		%DynVarRef1% := WhichHotkey
		if (WindowKey)
			%DynVarRef1% := "#" . %DynVarRef1%
		if (TildeKey)
			%DynVarRef1% := "~" . %DynVarRef1%
	}
	if (vCapsLock and vScrollLock) or (vCapsLock and vNumLock) or (vScrollLock and vNumLock) or (vCapsLock and vScrollLock and vNumLock) ;impossible to have both settings at the same time
		V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], TransA["Sorry, it's not allowed to use combination of Caps Lock, Scroll Lock and Num Lock for the same purpose."] . "`n`n"  . TransA["Please try again."])
	if (vCapsLock or vScrollLock or vNumLock)
	{
		if (vScrollLock)
		{
			%DynVarRef1% := "ScrollLock"
			V1_GuiControl("", IdShortDefH1, "`"none`"")
		}
		if (vCapsLock)
		{
			%DynVarRef1% := "CapsLock"
			V1_GuiControl("", IdShortDefH1, "`"none`"")
		}
		if (vNumLock)
		{
			%DynVarRef1% := "NumLock"
			V1_GuiControl("", IdShortDefH1, "`"none`"")
		}
		if (WindowKey)
			%DynVarRef1% := "#" . %DynVarRef1%
		if (TildeKey)
			%DynVarRef1% := "~" . %DynVarRef1%
	}
	if (!WhichHotkey) and (!vCapsLock) and (!vScrollLock) and (!vNumLock)
		%DynVarRef1% := "none"
	if (%DynVarRef1% != "")
		V1_IniWrite(%DynVarRef1%, ini_HADConfig, "Configuration", DynVarRef2)
	else
	{
		%DynVarRef1% := "none"
		V1_IniWrite(%DynVarRef1%, ini_HADConfig, "Configuration", DynVarRef2)
	}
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
F_LoadSignalingParams()
{
	global	;assume-global mode
	ini_OHTtEn := 1, 	ini_OHTD := 0, 	ini_OHTP := 1, 	ini_OHSEn := 1, 	ini_OHSF := 500, 	ini_OHSD := 250, 	ini_MHMP := 1, 	ini_MHSEn := 1
	,ini_MHSF := 500, 	ini_MHSD := 250, 	ini_UHTtEn := 1, 	ini_UHTD := 0, 	ini_UHTP := 1, 	ini_UHSEn := 1, 	ini_UHSF := 500, 	ini_UHSD := 250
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
		ini_OHSF := 500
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
		ini_MHSF := 500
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
		ini_UHSF := 500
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
	SendLevel=1
	MinSendLevel=1
	RestartShiftFunctions=0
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
	OHSF=500
	OHSD=250
	[Event_MenuHotstring]
	MHMP=1
	MHSEn=1
	MHSF=400
	MHSD=250
	[Event_UndoHotstring]
	UHTtEn=1
	UHTD=2000
	UHTP=1
	UHSEn=0
	UHSF=600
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

	if (!FileExist(ini_HADConfig)) ;if Config.ini doesn't exist in default location 
	{
		SetTimer(F_ChangeButtonNames,50)
		V1_MsgBox(c_MB_B_YesNo + c_MB_I_Question, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["question"] . A_Space . TransA["1 or 2"], "Config.ini" . A_Space . TransA["does not exist. Where would you like to create it?"] . "`n`n" . "1." . A_Space . TransA["Default location"] . ":" . "`n" . ini_HADConfig . "`n`n" . "2." . A_Space . TransA["Current script / application location"] . ":" . "`n" . A_ScriptDir)
		if (V1_MsgResult = "Yes")	;1 = Default location
		{
			if ( !InStr(FileExist(v_ScriptDir), "D", A_StringCaseSense))				; if  there is no "Languages" subfolder 
			{
				V1_FileCreateDir(v_ScriptDir)
				if (V1_ErrorLevel)
				{
					ExitValue := 9
					V1_MsgBox(c_MB_I_Error, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["error"], TransA[ "The following folder wasn't created for some reason"] . ":" . "`n`n" . v_ScriptDir . "`n" . TransA["Exiting"] . "." . "`n`n" . TransA["Error no."] . A_Space . ExitValue . ".")
					ExitApp(ExitValue) ; subfolder wasn't created for some reason.
				}	
			}
				V1_FileAppend(StrReplace(ConfigIni, "HADL=`n", "HADL=" . ini_HADL . "`n"), ini_HADConfig)
				if (V1_ErrorLevel)
				{
					ExitValue := 14
					V1_MsgBox(c_MB_I_Error, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["error"], "Config.ini" . A_Space . TransA["file couldn't be created for some reason."] . A_Space . TransA["Exiting."] . "`n`n" . ini_HADConfig . "`n`n" . TransA["Error no."] . A_Space . ExitValue . ".")
					ExitApp(ExitValue)		;Config.ini file couldn't be created for some reason. Exiting.
				}
				V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["information"], TransA["The default Config.ini has now been created in location:"] . "`n`n" . ini_HADConfig)
			if (FileExist(c_AppDataLocal . "\" . SubStr(A_ScriptName, 1, -4) . "\Languages\English.txt"))	;if default language file exists, delete it 
			{
				V1_FileDelete(v_ScriptDir . "\Languages\English.txt")
				if (V1_ErrorLevel)
				{
					ExitValue := 15
					V1_MsgBox(c_MB_I_Error, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["error"], "English.txt" . A_Space . TransA["file couldn't be deleted for some reason."] . TransA["Exiting."] . "`n`n" . v_ScriptDir . "\Languages\English.txt" . "`n`n" . TransA["Error no."] . A_Space . ExitValue . ".")
					ExitApp(ExitValue)	;Unexpected problem on time of deleting the file ""\Languages\English.txt"".
				}	
			}	
		}	

		if (V1_MsgResult = "No")	;2 = Current script / application location, scenario when script is run e.g. from USB pendrive
		{
			v_ScriptDir 	:= A_ScriptDir
		,	ini_HADConfig 	:= A_ScriptDir . "\" . "Config.ini"
		,	ini_HADL 		:= A_ScriptDir . "\" . "Libraries"
			V1_FileAppend(StrReplace(ConfigIni, "HADL=`n", "HADL=" . ini_HADL . "`n"), ini_HADConfig)
			if (V1_ErrorLevel)
			{
				ExitValue := 14
				V1_MsgBox(c_MB_I_Error, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["error"], "Config.ini" . A_Space . TransA["file couldn't be created for some reason."] . "`n" . TransA["Exiting."] . "`n`n" . ini_HADConfig . "`n`n" . TransA["Error no."] . A_Space . ExitValue . ".")
				ExitApp(ExitValue)		;Config.ini file couldn't be created for some reason. Exiting.
			}
			V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["information"], TransA["The default Config.ini has now been created in location:"] . "`n`n" . ini_HADConfig)
		}	
	}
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
; This file contains definitions of text strings used by Hotstrings application. The left column (preceding equal sign) contains definitions of text strings as defined in source code. 
; The right column contains text strings which are replaced instead of left column definitions. Exchange text strings in right columnt with localized translations of text strings. 
; You don't have to remove lines starting with semicolon. Those lines won't be read by Hotstrings application.
)"

	TransConst .= "`n`n
(Join`n `
1 or 2												= 1 or 2
About / Help 											= &About / Help
About this application...								= About this application...
Above information is saved to configuration file.				= Above information is saved to configuration file.
According to your wish the new version of application was found on the server and downloaded. = According to your wish the new version of application was found on the server and downloaded.
Activation limit										= Activation limit
Activation usage										= Activation usage
Active triggerstring tips								= Active triggerstring tips
Active triggerstring tips styling							= Active triggerstring tips styling
Actual computer name									= Actual computer name
Actual logon name										= Actual logon name
Add comment (optional) 									= Add comment (optional)
Add / Edit hotstring (F9) 								= Add / Edit hotstring (F9)
Add new library file									= Add new library file
Add to Autostart										= Add to Autostart
After downloading libraries aren't automaticlly loaded into memory. Would you like to upload content of libraries folder into memory? = After downloading libraries aren't automaticlly loaded into memory. Would you like to upload content of libraries folder into memory?
A library with that name already exists! 					= A library with that name already exists!
All library files are up-to-date.						= All library files are up-to-date.
All of them are "immediate execute" (*)					= All of them are "immediate execute" (*)
All tips (e.g. triggerstring tips, tips displayed after definition is completed, udno) are now ACTIVE. = All tips (e.g. triggerstring tips, tips displayed after definition is completed, udno) are now ACTIVE.
All tips (e.g. triggerstring tips, tips displayed after definition is completed, udno) are now SUSPENDED. = All tips (e.g. triggerstring tips, tips displayed after definition is completed, udno) are now SUSPENDED.
Alphabetically 										= Alphabetically
already exists in another library							= already exists in another library
and active in whole operating system (any window)				= and active in whole operating system (any window)
Apostrophe ' 											= Apostrophe '
"AppData\Hotstrings" subfolder wasn't created for some reason. Exiting. = "AppData\Hotstrings" subfolder wasn't created for some reason. Exiting.
and														= and
Application											= A&pplication
Application has been running for						= Application has been running for
Application has been running since							= Application has been running since
Application help										= Application help
Application hotkeys										= Application hotkeys
Application hotstrings									= Application hotstrings
Application hotstrings && hotkeys							= Application hotstrings && hotkeys
Application language changed to: 							= Application language changed to:
Application mode										= Application mode
Application statistics									= Application statistics
Application will exit now.								= Application will exit now.
Application will exit with error no. 3 (not-recognized bom).	= Application will exit with error no. 3 (not-recognized bom).
Apply												= Apply
Apply new hotkey										= Apply new hotkey
aqua													= aqua
Are you sure?											= Are you sure?
Are you sure you want to close this window?					= Are you sure you want to close this window?
Are you sure you want to exit this application now?			= Are you sure you want to exit this application now?
Are you sure you want to move "Hotstrings" folder and all its content to the new location? = Are you sure you want to move "Hotstrings" folder and all its content to the new location?
Are you sure you want to reload this application now?			= Are you sure you want to reload this application now?
As a consequence the default language file English.txt will be recreated. = As a consequence the default language file English.txt will be recreated.
At first select library name which you intend to delete.		= At first select library name which you intend to delete.
AutoHotkey version										= AutoHotkey version
Background color										= Background color
Backslash \ 											= Backslash \
Basic hotstring is triggered								= Basic hotstring is triggered
black												= black
blue													= blue
Both optional locations for library folder are empty (do not contain any library files). The second one will be used. = Both optional locations for library folder are empty (do not contain any library files). The second one will be used.
Both optional library folder locations contain *.csv files. Would you like to use the first one? = Both optional library folder locations contain *.csv files. Would you like to use the first one?
Built with Autohotkey.exe version							= Built with Autohotkey.exe version
By length 											= By length
Call Graphical User Interface								= Call Graphical User Interface
Cancel 												= &Cancel
Cancel												= Cancel
Capitalize each word (C2)								= Capitalize each word (C2)
caret												= caret
Case Sensitive (C) 										= Case Sensitive (C)
Case-Conforming										= Case-Conforming
caused problem on line URLDownloadToFile.					= caused problem on line URLDownloadToFile.
Change language 										= Change language
Check if update is available on startup?					= Check if update is available on startup?
Check repository version									= Check repository version
Choose existing hotstring library file before saving new (triggerstring, hotstring) definition!	= Choose existing hotstring library file before saving new (triggerstring, hotstring) definition!
Choose (.ahk) file containing (triggerstring, hotstring) definitions for import	= Choose (.ahk) file containing (triggerstring, hotstring) definitions for import
Choose library file (.csv) for export 						= Choose library file (.csv) for export
Choose new library file name:								= Choose new library file name:
Choose menu position 									= Choose menu position
Choose sending function! 								= Choose sending function!
Choose the method of sending the hotstring! 					= Choose the method of sending the hotstring!
Choose tips location 									= Choose tips location
Clear (F5) 											= Clear (F5)
Clipboard Delay (F7)									= Clipboard &Delay (F7)
Clipboard paste delay in [ms]:  							= Clipboard paste delay in [ms]:
Close												= Cl&ose
Close and interrupt										= Close and interrupt
Closing Curly Bracket } 									= Closing Curly Bracket }
Closing it will exit application.							= Closing it will exit application.
Closing Round Bracket ) 									= Closing Round Bracket )
Closing Square Bracket ] 								= Closing Square Bracket ]
Colon : 												= Colon :
Comma , 												= Comma ,
Comment												= Comment
Composition of triggerstring tips							= Composition of triggerstring tips
Compressed executable (upx.exe)							= Compressed executable (upx.exe)
Compressed executable (mpress.exe)							= Compressed executable (mpress.exe)
Computer name											= Computer name
Config.ini file: move it to script / app location				= Config.ini file: move it to script / app location
Config.ini file: restore it to default location				= Config.ini file: restore it to default location
Config.ini file was successfully moved to the new location.		= Config.ini file was successfully moved to the new location.
The default Config.ini has now been created in location: = The default Config.ini has now been created in location:
Configuration 											= &Configuration
Content of current log file (read only)						= Content of current log file (read only)
Convert to executable (.exe)								= Convert to executable (.exe)
Content of clipboard contain new line characters. Do you want to remove them? = Content of clipboard contain new line characters. Do you want to remove them?
Content of this text field is not file path or file wasn't found. For ouput function "Picture (P)" it is required to enter correct filepath. = Content of this text field is not file path or file wasn't found. For ouput function "Picture (P)" it is required to enter correct filepath.
Content of this text field is not recognized as file path or file wasn't found.  = Content of this text field is not recognized as file path or file wasn't found. 
Continue reading the library file? If you answer "No" then application will exit! = Continue reading the library file? If you answer "No" then application will exit!
Conversion of .ahk file into new .csv file (library) and loading of that new library = Conversion of .ahk file into new .csv file (library) and loading of that new library
Conversion of .csv library file into new .ahk file containing static (triggerstring, hotstring) definitions = Conversion of .csv library file into new .ahk file containing static (triggerstring, hotstring) definitions
Conversion of .csv library file into new .ahk file containing dynamic (triggerstring, hotstring) definitions = Conversion of .csv library file into new .ahk file containing dynamic (triggerstring, hotstring) definitions
Converted												= Converted
Copy clipboard content into "Enter hotstring"				= Copy clipboard content into "Enter hotstring"
Copy Config.ini folder path to Clipboard					= Copy Config.ini folder path to Clipboard
Copy from the last day									= Copy from the last day
Copy Libraries folder path to Clipboard						= Copy Libraries folder path to Clipboard
Copy Log folder path to Clipboard							= Copy Log folder path to Clipboard
Open picture in MSPaint and copy to Clipboard				= Open picture in MSPaint and copy to Clipboard
Copy picture to Clipboard								= Copy picture to Clipboard
Copy picture path to Clipboard							= Copy picture path to Clipboard
Created at											= Created at
Cumulative gain [characters]								= Cumulative gain [characters]
Current Config.ini file location:							= Current Config.ini file location:
(Current configuration will be saved befor reload takes place).	= (Current configuration will be saved befor reload takes place).
Current "Libraries" location:							= Current "Libraries" location:
Current script / application location						= Current script / application location
Current shortcut (hotkey):								= Current shortcut (hotkey):
Current time											= Current time
cursor												= cursor
custom												= custom
Customer id											= Customer id
Customer name											= Customer name
Dark													= Dark
default 												= default
Default Config.ini file location:							= Default Config.ini file location:
Default shortcut (hotkey):								= Default shortcut (hotkey):
Default mode											= Default mode
Default value of										= Default value of
Default location										= Default location
Delete selected library file								= Delete selected library file
Delete hotstring (F8) 									= Delete hotstring (F8)
Delete selected definition								= Delete selected definition
Deleting hotstring... 									= Deleting hotstring...
Deleting hotstring. Please wait... 						= Deleting hotstring. Please wait...
Disable 												= Disable
disable												= disable
disable triggerstring tips and hotstrings					= disable triggerstring tips and hotstrings
DISABLED												= DISABLED
Do you want to load them? Definitions of these libraries will be replaced by content of the files.	= Do you want to load them? Definitions of these libraries will be replaced by content of the files.
Do you want to overwrite them with definitions from Hotstrings?	= Do you want to overwrite them with definitions from Hotstrings?
does not exist. Instead default English.txt will be created. Where would you like to create it? = does not exist. Instead default English.txt will be created. Where would you like to create it?
Do you want to replace it with source definition?				= Do you want to replace it with source definition?
Download if update is available on startup?					= Download if update is available on startup?
Download public libraries								= Download public libraries
Do you wish to apply your changes?							= Do you wish to apply your changes?
Do you want to overwrite it?								= Do you want to overwrite it?
Do you want to proceed? 									= Do you want to proceed?
Dot . 												= Dot .
Do you want to reload application now?						= Do you want to reload application now?
doesn't exist in application folder						= doesn't exist in application folder
Do you want to continue?									= Do you want to continue?
down													= down
Download repository version								= Download repository version
Downloading public library files							= Downloading public library files
Dynamic hotstrings 										= &Dynamic hotstrings
Edit library header										= Edit library header
Edit Hotstrings 										= Edit Hotstrings
Editing of library header is possible only if library is enabled (not DISABLED). = Editing of library header is possible only if library is enabled (not DISABLED).
En/Dis|Triggerstring|Trigg Opt|Out Fun|Hotstring|Comment 		= En/Dis|Triggerstring|Trigg Opt|Out Fun|Hotstring|Comment
Enable												= Enable
enable												= enable
ENABLED												= ENABLED
En/Dis												= En/Dis
En. / Dis.											= En. / Dis.
Enable/disable libraries									= Enable/disable &libraries
Enable/disable selected definition							= Enable/disable selected definition
Enable/disable triggerstring tips 							= Enable/disable triggerstring tips	
Enables Convenient Definition 							= Enables convenient definition and use of hotstrings (triggered by shortcuts longer text strings). `n2022 Copyright  by Maciej Słojewski (🐘).
enable triggerstring tips and hotstrings					= enable triggerstring tips and hotstrings
EnDis parameter is missing								= EnDis parameter is missing
Enter 												= Enter 
Enter a name for the new library 							= Enter a name for the new library
Enter a new library name									= Enter a new library name
Enter hotstring 										= Enter hotstring
enter selected hotstring									= enter selected hotstring
Enter triggerstring										= Enter triggerstring
Entered license key										= Entered license key
Entered license key was not found.							= Entered license key was not found.
Error												= Error
Error no.												= Error no.
ERROR was read											= ERROR was read
ErrorLevel was triggered by NewInput error. 					= ErrorLevel was triggered by NewInput error.
Error reading library file:								= Error reading library file:
Events: styling										= Events: styling
Exclamation Mark ! 										= Exclamation Mark !
exists in the currently selected library					= exists in the currently selected library
exists in the library									= exists in the library
Exit													= Exit
Exit application										= Exit application
exit Hotstrings application								= exit Hotstrings application
Exit Hotstrings.										= Exit Hotstrings.
Exiting												= Exiting
Exiting.												= Exiting.
Expiration date										= Expiration date
Expires at											= Expires at
Export from .csv to .ahk 								= &Export from .csv to .ahk
Export to .ahk with static definitions of hotstrings			= Export to .ahk with static definitions of hotstrings
Export to .ahk with dynamic definitions of hotstrings			= Export to .ahk with dynamic definitions of hotstrings
Exported												= Exported
Facilitate working with AutoHotkey triggerstring and hotstring concept, with GUI and libraries = Facilitate working with AutoHotkey triggerstring and hotstring concept, with GUI and libraries
Found another definition which will be enabled				= Found another definition which will be enabled
F3 or Esc: Close Search hotstrings | ↓ ↑ → ←: to change position | Enter: Select definition and close = F3 or Esc: Close Search hotstrings | ↓ ↑ → ←: to change position | Enter: Select definition and close
Filecopy was not susscessful.								= Filecopy was not susscessful.
Filedelete was not susscessful.							= Filedelete was not susscessful.
File couldn't be created for some reason.					= File couldn't be created for some reason.
file couldn't be deleted for some reason.				= file couldn't be deleted for some reason.
file! 												= file!
Finite timeout?										= Finite timeout?
Folder couldn't be created for some reason.				= Folder couldn't be created for some reason.
folder was created										= folder was created
Font type												= Font type
free													= free
from the file											= from the file
fuchsia												= fuchsia
Function												= Function
Graphical User Interface									= Graphical User Interface
gray													= gray
green												= green
)"	;A continuation section cannot produce a line whose total length is greater than 16,383 characters. See documentation for workaround.
	TransConst .= "`n
(Join`n `
has been created. 										= has been created.
has been downloaded to the location						= has been downloaded to the location
has been renamed to										= has been renamed to
have to be escaped in the following form:					= have to be escaped in the following form:
Header of library										= Header of library
Help: AutoHotkey Hotstrings reference guide					= Help: AutoHotkey Hotstrings reference guide
Help: Hotstrings application								= Help: Hotstrings application
Hotstring 											= Hotstring
Hotstring added to the file								= Hotstring added to the file
Hotstrings application technical support e-mail: support@hotstrings.com = Hotstrings application technical support e-mail: support@hotstrings.com
Hotstring definitions are now ACTIVE.						= Hotstring definitions are now ACTIVE.
Hotstring definitions are now SUSPENDED.					= Hotstring definitions are now SUSPENDED.
Hotstring definitions are still active.						= Hotstring definitions are still active.
Hotstring has been deleted. Now application will restart itself in order to apply changes, reload the libraries (.csv) = Hotstring has been deleted. Now application will restart itself in order to apply changes, reload the libraries (.csv)
Hotstring menu styling									= Hotstring menu styling
Hotstring was triggered! 								= Hotstring was triggered!
Hotstring moved to the 									= Hotstring moved to the
Hotstring paste from Clipboard delay 1 s 					= Hotstring paste from Clipboard delay 1 s
Hotstring paste from Clipboard delay 						= Hotstring paste from Clipboard delay
Hotstrings											= Hotstrings
Hotstrings have been loaded 								= Hotstrings have been loaded
HTML color RGB value, e.g. 00FF00							= HTML color RGB value, e.g. 00FF00
I wish you good work with Hotstrings and DFTBA (Don't Forget to be Awsome)! = I wish you good work with Hotstrings and DFTBA (Don't Forget to be Awsome)!
If not finite, define tooltip timeout						= If not finite, define tooltip timeout
If sound is enabled, define it							= If sound is enabled, define it
(Any existing files in destination folder will be overwritten). 	= (Any existing files in destination folder will be overwritten).
If you answer "Yes" it will overwritten.					= If you answer "Yes" it will overwritten.
If you answer "Yes" definition existing in another library will not be changed. = If you answer "Yes" definition existing in another library will not be changed.
If you answer "Yes" it will be overwritten with chosen settings. = If you answer "Yes" it will be overwritten with chosen settings.
If you answer "Yes", new definition will be added just as you've entered it. = If you answer "Yes", new definition will be added just as you've entered it.
If you answer "Yes", new definition will be added with no triggerstring option selected. = If you answer "Yes", new definition will be added with no triggerstring option selected.
If you answer "Yes", the existing file will be deleted. If you answer "No", the current task will be continued and new content will be added to existing file.	= If you answer "Yes", the existing file will be deleted. If you answer "No", the current task will be continued and new content will be added to existing file.
If you answer "Yes", the icon file will be downloaded. If you answer "No", the default AutoHotkey icon will be used. = If you answer "Yes", the icon file will be downloaded. If you answer "No", the default AutoHotkey icon will be used.
If you answer "Yes", the old file will be saved with extension changed from .csv to .old and new file with the filename and BOM will be saved. = If you answer "Yes", the old file will be saved with extension changed from .csv to .old and new file with the filename and BOM will be saved.
If you answer "Yes", the existing file will be overwritten. This is recommended choice. If you answer "No", new content will be added to existing file. = If you answer "Yes", the existing file will be overwritten. This is recommended choice. If you answer "No", new content will be added to existing file.
If you answer "Yes", then new definition will be created, but seleced special character will not be visible. = If you answer "Yes", then new definition will be created, but seleced special character will not be visible.
If you answer "No", application will exit.					= If you answer "No", application will exit.
If you answer "No", the application will exit with error no. 3 (not-recognized bom). = If you answer "No", the application will exit with error no. 3 (not-recognized bom).
If you answer "No" edition of the current definition will be interrupted. = If you answer "No" edition of the current definition will be interrupted.
If you answer "No", you'll get a chance to try again.		= If you answer "No", you'll get a chance to try again.
(If you answer "No", the second one will be used).			= (If you answer "No", the second one will be used).
If you answer "No", then you will get a chance to fix your new created definition. = If you answer "No", then you will get a chance to fix your new created definition.
If you apply "SI" or "MSI" or "SE" output function then some characters like = If you apply "SI" or "MSI" or "SE" output function then some characters like
If you don't apply it, previous changes will be lost.			= If you don't apply it, previous changes will be lost.
Immediate Execute (*) 									= Immediate Execute (*)
Import from .ahk to .csv 								= &Import from .ahk to .csv
Incorrect value. Select custom RGB hex value. Please try again.	= Incorrect value. Select custom RGB hex value. Please try again.
(In default folder Config.ini is protected among others against changes implied by other users). = (In default folder Config.ini is protected among others against changes implied by other users).
In order to display library content please at first select hotstring library = In order to display library content please at first select hotstring library
In order to restore default configuration, the current Config.ini file will be deleted. This action cannot be undone. Next application will be reloaded and upon start the Config.ini with default settings will be created. = In order to restore default configuration, the current Config.ini file will be deleted. This action cannot be undone. Next application will be reloaded and upon start the Config.ini with default settings will be created.
information											= information
Inside Word (?) 										= Inside Word (?)
In order to add similar definition to existing one use C option for both definitions (old and new) and change the case of triggerstrings. = In order to add similar definition to existing one use C option for both definitions (old and new) and change the case of triggerstrings.
In order to aplly new font style it's necesssary to reload the application. 	= In order to aplly new font style it's necesssary to reload the application.
In order to aplly new font type it's necesssary to reload the application. 	= In order to aplly new font type it's necesssary to reload the application.
In order to aplly new size of margin it's necesssary to reload the application. = In order to aplly new size of margin it's necesssary to reload the application.
In order to aplly new style it's necesssary to reload the application. 		= In order to aplly new style it's necesssary to reload the application.
In order to change existing library filename at first select one from drop down list. = In order to change existing library filename at first select one from drop down list.
In order to edit library header please at first select library name from drop down list. = In order to edit library header please at first select library name from drop down list.
In order to Delete selected library filename at first select one from drop down list. = In order to Delete selected library filename at first select one from drop down list.
In order to display library header please at first select library name from drop down list. = In order to display library header please at first select library name from drop down list.
Insufficient length of license key. Do you want to try again?	= Insufficient length of license key. Do you want to try again?
is added in section  [GraphicalUserInterface] of Config.ini		= is added in section  [GraphicalUserInterface] of Config.ini
is empty at the moment.									= is empty at the moment.
Introduction											= Introduction
It had expired.										= It had expired.
It means other script threads are still running. Triggerstring tips are off for your convenience. = It means other script threads are still running. Triggerstring tips are off for your convenience.
It means triggerstring tips state is restored and hotstring definitions will be triggered as usual.		= It means triggerstring tips state is restored and hotstring definitions will be triggered as usual.
Key to trigger definition								= Key to trigger definition
Keyboard or mouse scrolling								= Keyboard or mouse scrolling
Keyboard or mouse selection								= Keyboard or mouse selection
\Languages\`nMind that Config.ini Language variable is equal to 	= \Languages\`nMind that Config.ini Language variable is equal to
Last hotstring undo function is currently unsuported for those characters, sorry. = Last hotstring undo function is currently unsuported for those characters, sorry.
Leave this field empty and then press "Add/Edit hotstring (F9)" again to get GUI enabling file selection. = Leave this field empty and then press "Add/Edit hotstring (F9)" again to get GUI enabling file selection.
Let's make your PC personal again... 						= Let's make your PC personal again...
User Data: move it to new location					= User Data: move it to new location
User Data: restore it to default location				= User Data: restore it to default location
Libraries 											= &Libraries
Library content (F2, context menu)							= Library content (F2, context menu)
Library 												= Library
Library name:											= Library name:
Library export. Please wait... 							= Library export. Please wait...
Library has been exported 								= Library has been exported
Library has been imported. 								= Library has been imported.
License												= License
License activation unsuccessful.							= License activation unsuccessful.
License activated										= License activated
License details										= License details
License instance was not found on this PC / user domain account.	= License instance was not found on this PC / user domain account.
License key was										= License key was
License key was validated								= License key was validated
License ID											= License ID
License key											= License key
License server response do not contain correct id of store or product. = License server response do not contain correct id of store or product.
License status											= License status
License type											= License type
Licensed to											= Licensed to
Light (default)										= Light (default)
lime													= lime
Link file (.lnk) was created in AutoStart folder				= Link file (.lnk) was created in AutoStart folder
List of public libraries could not be downloaded. Check your Internet connection or download the files manually:	= List of public libraries could not be downloaded. Check your Internet connection or download the files manually:
Load new and changed .csv files							= Load new and changed .csv files
Location of application specific data						= Location of application specific data
Loading of (triggerstring, hotstring) definitions from the library file = Loading of (triggerstring, hotstring) definitions from the library file
Loading file											= Loading file
Loaded hotstrings: 										= Loaded hotstrings:
Loading hotstrings from libraries... 						= Loading hotstrings from libraries...
Loading imported library. Please wait...					= Loading imported library. Please wait...
Loaded												= Loaded
Local version											= Local version
Logging of d(t, o, h)									= Logging of d(t, o, h)
Logon name											= Logon name
Log triggered hotstrings									= Log triggered hotstrings
LS:													= LS:
maroon												= maroon
Max. no. of shown tips									= Max. no. of shown tips
Menu hotstring is triggered								= Menu hotstring is triggered
Menu position											= Menu position
Menu position: caret									= Menu position: caret
Menu position: cursor									= Menu position: cursor
Input (MinSendLevel) value								= Input (MinSendLevel) value
Minus - 												= Minus -
MIT license											= MIT license
Mode of operation										= Mode of operation
Move definition to another library							= Move definition to another library
Move (F8)												= Move (F8)
MSPaint.exe (Paint application) wasn't found or couldn't be run. = MSPaint.exe (Paint application) wasn't found or couldn't be run.
Name of the library cannot contain any of the following characters	= Name of the library cannot contain any of the following characters
navy													= navy
New definition is identical with existing one. Please try again.	= New definition is identical with existing one. Please try again.
New definition was added.								= New definition was added.
New location:											= New location:
New location (default):									= New location (default):
New settings are now applied.							     = New settings are now applied.
New shortcut (hotkey)									= New shortcut (hotkey)
never												= never
Next the default language file (English.txt) will be deleted,	= Next the default language file (English.txt) will be deleted,
No													= No
no													= no
No Backspace (B0) 										= No Backspace (B0)
No EndChar (O) 										= No EndChar (O)
No libraries have been found!								= No libraries have been found!
No license key was found in Config.ini.						= No license key was found in Config.ini.
Non-existing or corrupted file.							= Non-existing or corrupted file.
Not Case-Conforming (C1)									= Not Case-Conforming (C1)
not relevant											= not relevant
Nothing to do to me, Config.ini is already where you want it to be.	= Nothing to do to me, Config.ini is already where you want it to be.
Now application must be restarted (into default mode) in order to apply settings from new location. = Now application must be restarted (into default mode) in order to apply settings from new location.
Number of characters for tips 							= &Number of characters for tips
Number of fired hotstrings								= Number of fired hotstrings
Number of loaded d(t, o, h)								= Number of loaded d(t, o, h)
of													= of
OK													= &OK
Old location:											= Old location:
olive												= olive
On start-up the local version of application was compared with repository version and difference was discovered: = On start-up the local version of application was compared with repository version and difference was discovered:
Open current log (view only)								= Open current log (view only)
Open Config.ini in your default editor						= Open Config.ini in your default editor
Open Config.ini folder in Windows Explorer					= Open Config.ini folder in Windows Explorer
Open log folder in Windows Explorer						= Open log folder in Windows Explorer
Open libraries folder in Windows Explorer					= Open libraries folder in Windows Explorer
Opening Curly Bracket { 									= Opening Curly Bracket {
Opening Round Bracket ( 									= Opening Round Bracket (
Opening Square Bracket [ 								= Opening Square Bracket [
options												= options
or													= or
Out. Fun.												= Out. Fun.
output function										= output function
pro														= pro
question												= question
Question Mark ? 										= Question Mark ?
Quote " 												= Quote "
)"
	TransConst .= "`n
(Join`n `
Parameter has no value.									= Parameter has no value.
Parameter is missing within Config.ini or file is corrupted.	= Parameter is missing within Config.ini or file is corrupted.
Path to executable file is blank. Do you want to select it now from inteactive GUI? = Path to executable file is blank. Do you want to select it now from inteactive GUI?
Path to picture file is blank. Do you want to select it now from inteactive GUI?			= Path to picture file is blank. Do you want to select it now from inteactive GUI?
Pause												= Pause
Phrase to search for:									= Phrase to search for:
Picture (P)											= Picture (P)
pixels												= pixels
Please contact support at support@hotstrings.com if in doubts. Press Ctrl + C to copy this message into clipboard for future reference. = Please contact support at support@hotstrings.com if in doubts. Press Ctrl + C to copy this message into clipboard for future reference.
Please enter below your license number						= Please enter below your license number
Please try again.										= Please try again.
Please wait, uploading .csv files... 						= Please wait, uploading .csv files...
Position of this window is saved in Config.ini.				= Position of this window is saved in Config.ini.	
premium												= premium
Preview												= &Preview
Problem with reading parameter							= Problem with reading parameter
Problem with writing parameter							= Problem with writing parameter
Programm												= Programm
Public library:										= Public library:
purple												= purple
question												= question
Recognized encoding of the file:							= Recognized encoding of the file:
red													= red
Reload												= Reload
reload Hotstrings application								= reload Hotstrings application
Reload in default mode									= Reload in default mode
Reload in silent mode									= Reload in silent mode
reloaded and fresh language file (English.txt) will be recreated. = reloaded and fresh language file (English.txt) will be recreated.
Rename selected library filename							= Rename selected library filename
Right Windows Key										= Right Windows Key
Hotstring text is blank. Do you want to proceed? 				= Hotstring text is blank. Do you want to proceed?
Repository version										= Repository version
Required content is copied to the Clipboard					= Required content is copied to the Clipboard
Required encoding: UTF-8 with BOM.	= Required encoding: UTF-8 with BOM.
Reset Recognizer (Z)									= Reset Recognizer (Z)
Restore default										= Restore default
Restore default configuration								= Restore default configuration
Restore default hotkey									= Restore default hotkey
Row													= Row
Run (R)												= Run (R)
Run Hotstrings again.									= Run Hotstrings again.
run web browser, enter Hotstrings webpage					= run web browser, enter Hotstrings webpage
Sandbox												= Sandbox
Save && Close											= Save && Close
Save changed libraries to .csv files					= Save changed libraries to .csv files
Save position of application window	 					= &Save position of application window
Save window position									= Save window position
Saved												= Saved
Saving of sorted content into .csv file (library)				= Saving of sorted content into .csv file (library)
Application Data: move it to new location					= Application Data: move it to new location
Application Data: restore it to default location				= Application Data: restore it to default location
Search by: 											= Search by:
Search Hotstrings 										= Search Hotstrings
Search (F3)											= &Search (F3)
Select a row in the list-view, please! 						= Select a row in the list-view, please!
Select executable file									= Select executable file
Select folder where "Hotstrings" folder will be moved.		= Select folder where "Hotstrings" folder will be moved.
Select folder where libraries (*.csv  files) will be moved.		= Select folder where libraries (*.csv  files) will be moved.
Select hotstring library									= Select hotstring library
Selected definition d(t, o, h) will be deleted. Do you want to proceed? 	= Selected definition d(t, o, h) will be deleted. Do you want to proceed?
Select hotstring output function 							= Select hotstring output function
Select library file to be deleted							= Select library file to be deleted
Select picture filename									= Select picture filename
Select the target library: 								= Select the target library:
Select triggerstring option(s)							= Select triggerstring option(s)
selection												= selection
Semicolon ; 											= Semicolon ;
Output (SendLevel) value									= Output (SendLevel) value
Send Raw (R)											= Send Raw (R)
Set Clipboard Delay										= Set Clipboard Delay
Set delay												= Set delay
Set triggerstring tip(s) tooltip timeout					= Set triggerstring tip(s) tooltip timeout
Set parameters of menu sound								= Set parameters of menu sound
Set parameters of triggerstring sound						= Set parameters of triggerstring sound
Shortcut (hotkey) definition								= Shortcut (hotkey) definition
Shortcut (hotkey) definitions								= Shortcut (hotkey) definitions
Shortcuts available for active triggerstring tips:			= Shortcuts available for active triggerstring tips:
Shortcuts available for hotstring menu:						= Shortcuts available for hotstring menu:
show application statistics								= show application statistics
Show intro											= Show intro
Show Introduction window after application is restarted?		= Show Introduction window after application is restarted?
Show library header										= Show library header
show main application GUI								= show main application GUI
Show Sandbox											= Show Sandbox
Events: signalling										= Events: signalling
silent													= silent
Silent mode											= Silent mode
silver												= silver
Size of font											= Size of font
Size of margin:										= Size of margin:
Slash / 												= Slash /
Something went wrong during hotstring setup					= Something went wrong during hotstring setup
Something went wrong on time of file removal.				= Something went wrong on time of file removal.
Something went wrong on time of library file selection or you've cancelled. = Something went wrong on time of library file selection or you've cancelled.
Something went wrong on time of file rename. Perhaps file was occupied by any process? = Something went wrong on time of file rename. Perhaps file was occupied by any process?
Something went wrong on time of moving Config.ini file. This operation is aborted. = Something went wrong on time of moving Config.ini file. This operation is aborted.
Something went wrong with disabling of existing hotstring		= Something went wrong with disabling of existing hotstring
Something went wrong with enabling of existing hotstring		= Something went wrong with enabling of existing hotstring
Something went wrong on time of processint d(t, o, h)	= Something went wrong on time of processint d(t, o, h)
Something went wrong with hotstring deletion					= Something went wrong with hotstring deletion
Something went wrong with hotstring EndChars					= Something went wrong with hotstring EndChars
Something went wrong with link file (.lnk) creation			= Something went wrong with link file (.lnk) creation
Something went wrong with moving of "Hotstrings" folder. This operation is aborted. = Something went wrong with moving of "Hotstrings" folder. This operation is aborted.
Sound disable											= Sound disable
Sound duration [ms]										= Sound duration [ms]
Sound enable											= Sound enable
Sound frequency										= Sound frequency
Sound test											= Sound test
Sorting order											= Sorting order
Sorry, it's not allowed to use combination of Caps Lock, Scroll Lock and Num Lock for the same purpose. = Sorry, it's not allowed to use combination of Caps Lock, Scroll Lock and Num Lock for the same purpose.
Sorry, it's not allowed to use ordinary hotkey combined with Caps Lock or Scroll Lock or Num Lock. = Sorry, it's not allowed to use ordinary hotkey combined with Caps Lock or Scroll Lock or Num Lock.
Sorry, your computer data do not match with license information. Application will exit now. If you think this is application error please contact our support showing the following data. If you press Ctrl + C content of this message for your convenience will be copied in text mode to clipboard. = Sorry, your computer data do not match with license information. Application will exit now. If you think this is application error please contact our support showing the following data. If you press Ctrl + C content of this message for your convenience will be copied in text mode to clipboard.
Sorry, your license is no longer active.					= Sorry, your license is no longer active.
"SP" or SendPlay may have no effect at all if UAC is enabled, even if the script is running as an administrator. For more information, refer to the AutoHotkey FAQ (help). = "SP" or SendPlay may have no effect at all if UAC is enabled, even if the script is running as an administrator. For more information, refer to the AutoHotkey FAQ (help).
Space												= Space
Special function 1 (S1)									= Special function 1 (S1)
Special function 2 (S2)									= Special function 2 (S2)
Specified definition of hotstring has been deleted			= Specified definition of hotstring has been deleted
Standard executable (Ahk2Exe.exe)							= Standard executable (Ahk2Exe.exe)
started												= started
Start-up time											= Start-up time
Static hotstrings 										= &Static hotstrings
Static triggerstring / hotstring menus						= Static triggerstring / hotstring menus
Style of GUI											= Style of GUI
Such file already exists									= Such file already exists
Support: technical issue request							= Support: technical issue request
Suspend all tips										= Suspend all tips
Suspend Hotstrings and all tips							= Suspend Hotstrings and all tips
suspend triggerstrings tips and hotstrings					= suspend triggerstrings tips and hotstrings
)"

TransConst .= "`n
(Join`n `
switched off											= switched off
Tab 													= Tab 
teal													= teal
Test styling											= Test styling
The application										= The application
The application will be reloaded with the new language file. 	= The application will be reloaded with the new language file.
does not exist. Where would you like to create it? 			= does not exist. Where would you like to create it?
The database with definitions cannot be opened.			= The database with definitions cannot be opened.
The default											= The default
The default language file (English.txt) will be deleted (it will be automatically recreated after restart). However if you use localized version of language file, you'd need to download it manually. = The default language file (English.txt) will be deleted (it will be automatically recreated after restart). However if you use localized version of language file, you'd need to download it manually.
The definition											= The definition
The definition was moved to another library.			= The definition was moved to another library.
The executable file is prepared by Ahk2Exe and compressed by mpress.exe: = The executable file is prepared by Ahk2Exe and compressed by mpress.exe:
The executable file is prepared by Ahk2Exe and compressed by upx.exe: = The executable file is prepared by Ahk2Exe and compressed by upx.exe:
The executable file is prepared by Ahk2Exe, but not compressed:	= The executable file is prepared by Ahk2Exe, but not compressed:
The file which you want to download from Internet, already exists on your local harddisk. Are you sure you want to download it? = The file which you want to download from Internet, already exists on your local harddisk. Are you sure you want to download it? `n`n If you answer "yes", your local file will be overwritten. If you answer "no", download will be continued.
The following folder wasn't created for some reason			= The following folder wasn't created for some reason
The icon file											= The icon file
The already imported file already existed. As a consequence some (triggerstring, hotstring) definitions could also exist and "Total" could be incredible. Therefore application will be now restarted in order to correctly apply the changes. = The already imported file already existed. As a consequence some (triggerstring, hotstring) definitions could also exist and "Total" could be incredible. Therefore application will be now restarted in order to correctly apply the changes.
The library  											= The library 
The default English text definitions will be loaded.			= The default English text definitions will be loaded.
The file path is: 										= The file path is:
The following default value								= The following default value
The following file(s) haven't been downloaded as they are already present in the location = The following file(s) haven't been downloaded as they are already present in the location
the following line is found:								= the following line is found:
The "Hotstrings" folder was successfully moved to the new location: = The "Hotstrings" folder was successfully moved to the new location:
The library has been deleted, its content have been removed from memory. = The library has been deleted, its content have been removed from memory.
The [LicenseInfo] section will be removed from Congig.ini. When run next time, prompt to enter valid license key will be displayed. = The [LicenseInfo] section will be removed from Congig.ini. When run next time, prompt to enter valid license key will be displayed.
The following files could not be downloaded				= The following files could not be downloaded
The following hotstrings were not imported, because they run code or contain characters reserved by Hotstrings	= The following hotstrings were not imported, because they run code or contain characters reserved by Hotstrings
The following libraries were loaded						= The following libraries were loaded
The following library files could not be saved			= The following library files could not be saved
The following library files were changed outside of Hotstrings	= The following library files were changed outside of Hotstrings
The following library files were not loaded, because they contain errors	= The following library files were not loaded, because they contain errors
The following library files were saved					= The following library files were saved
There is no Libraries subfolder and no lbrary (*.csv) file exists! = There is no Libraries subfolder and no lbrary (*.csv) file exists!
There is the only one library, so you can't move definition to another library. = There is the only one library, so you can't move definition to another library.
The parameter Language in section [GraphicalUserInterface] of Config.ini is missing. = The parameter Language in section [GraphicalUserInterface] of Config.ini is missing.
The same triggerstring exists also in the following libraries	= The same triggerstring exists also in the following libraries
The selected library file will be deleted. The content of this library will be unloaded from memory. = The selected library file will be deleted. The content of this library will be unloaded from memory.
The script											= The script
The selected file is empty. Process of import will be interrupted. = The selected file is empty. Process of import will be interrupted.
At first select library name which you intend to delete.		= At first select library name which you intend to delete.
The selected triggerstring already exists in destination library file: = The selected triggerstring already exists in destination library file:
The triggerstring										= The triggerstring
The (triggerstring, hotstring) definitions have been uploaded from library file = The (triggerstring, hotstring) definitions have been uploaded from library file
The (triggerstring, hotstring) definitions stored in the following library file have been unloaded from memory = The (triggerstring, hotstring) definitions stored in the following library file have been unloaded from memory
The selected file is empty. Process of export will be interrupted.	= The selected file is empty. Process of export will be interrupted.
The selected library file will be permanently deleted.	= The selected library file will be permanently deleted.
The web browser will download the current version as a .zip file.	= The web browser will download the current version as a .zip file.
There are no new or changed library files.				= There are no new or changed library files.
There is no Libraries subfolder and no library (*.csv) file exists!	= There is no Libraries subfolder and no library (*.csv) file exists!
This instance of Hotstrings application is licensed for the following data = This instance of Hotstrings application is licensed for the following data
This isn't correct license key. Do you want to try again?		= This isn't correct license key. Do you want to try again?
This library was changed also in Hotstrings. These changes would be lost.	= This library was changed also in Hotstrings. These changes would be lost.
This library:											= This library:
This line do not comply to format required by this application.  = This line do not comply to format required by this application.
This operation is aborted.								= This operation is aborted.
The old version is already overwritten.						= The old version is already overwritten.
This option is valid 									= In case you observe some hotstrings aren't pasted from clipboard increase this value. `nThis option is valid for CL and MCL hotstring output functions. 
Timeout value [ms]										= Timeout value [ms]
Tilde (~) key modifier									= Tilde (~) key modifier
Tip: If you copy text from PDF file it's adviced to remove them. = Tip: If you copy text from PDF file it's adviced to remove them.
Tips are shown after no. of characters						= Tips are shown after no. of characters
(Together with accompanying files and subfolders).			= (Together with accompanying files and subfolders).
to activate											= to activate
To move folder into "Program Files" folder you must allow admin privileges to "Hotstrings", which will restart to move its folder. = To move folder into "Program Files" folder you must allow admin privileges to "Hotstrings", which will restart to move its folder.
to toggle												= to toggle
to the file											= to the file
toggle triggerstrings tips and hotstrings					= toggle triggerstrings tips and hotstrings
Toggle main GUI										= Toggle main GUI
Toggle trigger characters (↓ or EndChars)					= &Toggle trigger characters (↓ or EndChars)
Toggle triggerstring tips								= Toggle triggerstring tips
Tooltip: "Hotstring was triggered"						= Tooltip: "Hotstring was triggered"
Tooltip: "Undid the last hotstring"						= Tooltip: "Undid the last hotstring"
Tooltip disable										= Tooltip disable
Tooltip enable											= Tooltip enable
Tooltip position										= Tooltip position
Tooltip test											= Tooltip test
Tooltip timeout										= Tooltip timeout
to undo.												= to undo.
(triggerstring, hotstring) definitions						= (triggerstring, hotstring) definitions
Trigger Opt.											= Trigger Opt.
Triggers												= Triggers
Triggerstring 											= Triggerstring
Triggerstring cannot be empty if you wish to add new hotstring	= Triggerstring cannot be empty if you wish to add new hotstring
Triggerstring contains only white characters. Are you sure to continue? = Triggerstring contains only white characters. Are you sure to continue?
Triggerstring / hotstring behaviour						= Triggerstring / hotstring behaviour
Triggerstring sound duration [ms]							= Triggerstring sound duration [ms]
Triggerstring sound frequency range						= Triggerstring sound frequency range
Triggerstring tips 										= Triggerstring tips
Triggerstring tips  are now								= Triggerstring tips  are now
Triggerstring tips have been loaded from the following library file to memory: = Triggerstring tips have been loaded from the following library file to memory:
Triggerstring tips related to the following library file have been unloaded from memory: = Triggerstring tips related to the following library file have been unloaded from memory:
Triggerstring tips styling								= Triggerstring tips styling
Triggerstring tooltip timeout in [ms]						= Triggerstring tooltip timeout in [ms]
Type													= Type
Typeface color											= Typeface color
Typeface font											= Typeface font
Typeface size											= Typeface size
)"

TransConst .= "`n
(Join`n `
Underscore _											= Underscore _
Undo the last hotstring									= Undo the last hotstring
Undo the last hotstring									= Undo the last hotstring
up													= up
Undid the last hotstring 								= Undid the last hotstring
Unpack the folder v2 from the .zip file and replace the old files in the folder:	= Unpack the folder v2 from the .zip file and replace the old files in the folder:
valid												= valid
Valid till											= Valid till
Version / Update										= Version / Update
Version												= Version
Visit public libraries webpage							= Visit public libraries webpage
warning												= warning
Warning, code generated automatically for definitions based on menu, see documentation of Hotstrings application for further details. = Warning, code generated automatically for definitions based on menu, see documentation of Hotstrings application for further details.
was just deleted from									= was just deleted from
was successfully downloaded.								= was successfully downloaded.
was written to the file									= was written to the file
wasn't found or couldn't be run							= wasn't found or couldn't be run
Welcome to Hotstrings application!							= Welcome to Hotstrings application!
Windows key modifier									= Windows key modifier
When triggerstring event takes place, sound is emitted according to the following settings. = When triggerstring event takes place, sound is emitted according to the following settings.
white												= white
will be used.											= will be used.
Would you like now to add BOM to this file?					= Would you like now to add BOM to this file?
Would you like to change the current "Libraries" folder location? = Would you like to change the current "Libraries" folder location?
Would you like to change Config.ini file location to default one? = Would you like to change Config.ini file location to default one?
Would you like to change Config.ini file location to folder where is "Hotstrings" script / app? = Would you like to change Config.ini file location to folder where is "Hotstrings" script / app?
Would you like to download the icon file?					= Would you like to download the icon file?
Would you like to move "Libraries" folder and all *.csv files to the new location? = Would you like to move "Libraries" folder and all *.csv files to the new location?
Would you like now to reload it in order to run the just downloaded version? = Would you like now to reload it in order to run the just downloaded version?
Would you like to move "Hotstrings" script / application to default location? = Would you like to move "Hotstrings" script / application to default location?
Would you like to move "Hotstrings" script / application somewhere else? = Would you like to move "Hotstrings" script / application somewhere else?
yellow												= yellow
Yes													= Yes
yes													= yes
You can download free libraries later: menu Libraries → Download public libraries.	= You can download free libraries later: menu Libraries → Download public libraries.
You cannot move existing definition to library which is DISABLED. = You cannot move existing definition to library which is DISABLED.
You should receive it by e-mail							= You should receive it by e-mail
You've cancelled this process.							= You've cancelled this process.
You've changed at least one configuration parameter, but didn't yet apply it. = You've changed at least one configuration parameter, but didn't yet apply it.
You've left no triggerstring option selected. It is strongly recommended to mark at least "Z". Unless you know what you're doing. = You've left no triggerstring option selected. It is strongly recommended to mark at least "Z". Unless you know what you're doing.
Your hotstring definition contain one of the following characters: = Your hotstring definition contain one of the following characters:
Your current screen coordinates have changed. For example you've unplugged your laptop from docking station. Your settings in .ini file will be adjusted accordingly. = Your current screen coordinates have changed. For example you've unplugged your laptop from docking station. Your settings in .ini file will be adjusted accordingly.
Your settings, libraries and database are not a part of the .zip file, so they stay unchanged.	= Your settings, libraries and database are not a part of the .zip file, so they stay unchanged.
↓ Click here to select hotstring library ↓					= ↓ Click here to select hotstring library ↓
{Up} or {Down} or {Home} or {End} or {PgUp} or {PgDown}		= {Up} or {Down} or {Home} or {End} or {PgUp} or {PgDown}
ShowInfoText											= In order to display graphical user interface (GUI) of the application just press shortcut: Win + Ctrl + H. `n`nSuggested steps after installation: `n`n1. Download some libraries (files containing (triggerstring, hotstring) definitions. You can do it from application menu:  → Libraries. `n`n2. After downloading of libraries restart application to apply the changes. Again, you can do it from application menu: Application → Restart. `n`n3. Application is preconfigured on the first start. Options available to be configured area available from GUI, application menu → Configuration. `n`n4. Application runs by default in default mode. If you don't wish to modify configuration, `nmay consider to run it in simplified mode: application menu → Application → Reload → Reload in silent mode.
)"
	TransConst .= "`n
(Join`n `
F_TI_ImmediateExecute									= * (asterisk): An EndChar (e.g. Space, ., or Enter) is not required to trigger the hotstring. For example:`n`n:*:j@::jsmith@somedomain.com`n`nThe example above would send its replacement the moment you type the @ character.
F_TI_InsideWord										= ? (question mark): The hotstring will be triggered even when it is inside another word; `n`nthat is, when the character typed immediately before it is alphanumeric. `nFor example, if :?:al::airline is a hotstring, `ntyping "practical " would produce "practicairline ".
F_TI_NoBackSpace										= B0: Automatic backspacing is not done to erase the abbreviation you type. `n`nOne may send ← five times via {left 5}. For example, the following hotstring produces "<em></em>" and `nmoves the caret 5 places to the left (so that it's between the tags) `n`n::*b0:<em>::</em>{left 5}
F_TI_NoEndChar											= O: Omit the ending character of auto-replace hotstrings when the replacement is produced. `n`nThis is useful when you want a hotstring to be kept unambiguous by still requiring an ending character, `nbut don't actually want the ending character to be shown on the screen. `nFor example, if :o:ar::aristocrat is a hotstring, typing "ar" followed by the spacebar will produce "aristocrat" with no trailing space, `nwhich allows you to make the word plural or possessive without having to press Backspace.
F_TI_OptionResetRecognizer								= Z: Resets the hotstring recognizer after each triggering of the hotstring. `n`nIn other words, the script will begin waiting for an entirely new hotstring, eliminating from consideration anything you previously typed. `nThis can prevent unwanted triggerings of hotstrings. 
F_TI_CaseConforming										= By default (if option Case-Sensitive (C) or Not-Case-Sensitive (C1) aren't set) `ncase-conforming hotstrings produce their replacement text in all caps `nif you type the triggerstring in all caps. `n`nIf you type the first letter in caps, `nthe first letter of the replacement will also be capitalized (if it is a letter). `n`nIf you type the case in any other way, the replacement is sent exactly as defined.
F_TI_CaseSensitive										= C: Case sensitive: `n`nWhen you type a triggerstring, `nit must exactly match the case defined.
F_TI_NotCaseConforming									= C1: Do not conform to typed case. `n`nUse this option to make hotstrings case insensitive `nand prevent them from conforming to the case of the characters you actually type.
F_TI_CapitalizeEachWord									= C2: Capitalize each word. `n`nUse this option to capitalize first letter of each word in hotstring `nif the first letter in triggerstring is capital. `nIf the first letter is ordinary, the hotstring will conform casing.
F_TI_EnterTriggerstring									= Enter text of triggerstring. `n`nTip1: If you want to change capitalization in abbreviation, use no triggerstring options. `nE.g. ascii → ASCII. `n`nTip2: If you want exchange triggerstring of abbreviation into full phrase, `nend your triggerstring with "/" and `napply Immediate Execute (*) triggerstring option.
F_TI_OptionDisable										= Disables the hotstring. `n`nIf ticked, this option is shown in red color. `nBe aware that triggerstring tooltips (if enabled) `nare displayed even for disabled (triggerstring, hotstring) definitions.
TI_SHOF												= Select function, which will be used to show up hotstring. `n`nAvailable options: `n`nSendInput (SI): SendInput is generally the preferred method because of its superior speed and reliability. `nUnder most conditions, SendInput is nearly instantaneous, even when sending long strings. `nSince SendInput is so fast, it is also more reliable because there is less opportunity for some other window to pop up unexpectedly `nand intercept the keystrokes. Reliability is further improved by the fact `nthat anything the user types during a SendInput is postponed until afterward. `n`nClipboard (CL): hotstring is copied from clipboard. `nIn case of long hotstrings this is the fastest method. The downside of this method is delay `nrequired for operating system to paste content into specific window. `nIn order to change value of this delay see "Clipboard Delay (F7)" option in menu. `n`nMenu and SendInput (MSI): One triggerstring can be used to enter up to 7 hotstrings which are desplayed in form of list (menu). `nFor entering of chosen hotstring again SendInput (SI) is used. `n`nMenu & Clipboard (MCL): One triggerstring can be used to enter up to 7 hotstrings which are desplayed in form of list (menu). `nFor entering of chosen hotstring Clipboard (CL) is used. `n`nSenRaw (R): All subsequent characters, including the special characters ^+!#{}, `nto be interpreted literally rather than translating {Enter} to Enter, ^c to Ctrl+C, etc. `n`nSendPlay (SP): SendPlay's biggest advantage is its ability to "play back" keystrokes and mouse clicks in a broader variety of games `nthan the other modes. `nFor example, a particular game may accept hotstrings only when they have the SendPlay option. `n`nSendEvent (SE): SendEvent sends keystrokes using the same method as the pre-1.0.43 Send command.
TI_EnterHotstring										= Enter hotstring corresponding to the triggerstring. `n`nTip: You can use special key names in curved brackets. E.g.: {left 5} will move caret by 5x characters to the left.`n{Backspace 3} or {BS 3} will remove 3 characters from the end of triggerstring. `n`nTo send an extra space or tab after a replacement, include the space or tab at the end of the replacement `nbut make the last character an accent/backtick (`). `nFor example: `n:*:btw::By the way ``n`nBy default (that is, if SendRaw isn't used), the characters ^+!#{} have a special meaning. `nTo send those keys on its own, enclose the name in curly braces. `nFor example: {+}48 600 000.
TI_AddComment											= You can add optional (not mandatory) comment to new (triggerstring, hotstring) definition. `n`nThe comment can be max. 96 characters long. `n`nTip: Put here link to Wikipedia definition or any other external resource containing reference to entered definition.
TI_SelectHotstringLib									= Select .csv file containing (triggerstring, hotstring) definitions. `nBy default those files are located in C:\Users\<UserName>\Documents folder.
TI_LibraryContent										= After pressing (F2) you can move up or down in the table by pressing ↑ or ↓ keys. `n`nIf you press Enter key when any row is selected, its content will be automatically loaded to left part of this window. `n`nPress context key or Shift + F10 to display context menu with additional options: `n     * Show library header `n     * Edit library header `n`n     * Move definition to another library `n     * Delete selected definition `n     * Enable/disable selected definition
TI_Sandbox											= Sandbox is used as editing field where you can test `nany (triggerstring, hotstring) definition, e.g. for testing purposes. `nThis area can be switched on/off and moves when you rescale `nthe main application window.
TI_LibStats											= Amount of definitions in currently selected library to `ntotal amount of currently loaded definitions from all libraries.
F_HK_CallGUIInfo										= Remark: this hotkey is operating system wide, so before changing it be sure it's not in conflict with any other system wide hotkey.`n`nIt opens Graphical User Interface (GUI) of Hotstrings, even if window is minimized or invisible.
F_HK_GeneralInfo										= You can enter any hotkey as combination of Shift, Ctrl, Alt modifier and any other keyboard key. `nIf you wish to have hotkey where Win modifier key is applied, use the checkbox separately.
F_HK_ClipCopyInfo										= Remark: this hotkey is operating system wide, so before changing it be sure it's not in conflict with any other system wide hotkey. `n`nWhen Hotstrings window exists (it could be minimized) pressing this hotkey copies content of clipboard to "Enter hotstring" field. `nThanks to that you can prepare new definition much quicker.
F_HK_UndoInfo											= Remark: this hotkey is operating system wide, so before changing it be sure it's not in conflict with any other system wide hotkey.`n`n When pressed, it undo the very last hotstring. Please note that result of undo depends on cursor position.
F_HK_TildeModInfo										= When the hotkey fires, its key's native function will not be blocked (hidden from the system). 
F_HK_ToggleTtInfo										= Toggle visibility of all triggerstring tips. Advice: use ScrollLock or CapsLock for that purpose.
T_HMenuPosition										= Specify where "hotstring menu" should be displayed by default.`n`nWarning: some applications do not accept "caret" position. `n`nThen automatically "cursor" position is followed.
T_SBackgroundColorInfo									= Select from drop down list predefined color (one of 16 HTML colors) `nor select Custom one and then provide RGB value in HEX format (e.g. FF0000 for red). `nThe selected color will be displayed as background for on-screen menu.
T_STypefaceColor										= Select from drop down list predefined color (one of 16 HTML colors) `nor select Custom one and then provide RGB value in HEX format (e.g. FF0000 for red). `nThe selected color will be displayed as font color for on-screen menu.
T_STypefaceFont										= Select from drop down list predefined font type. `nThe selected font type will be used in on screen menu.
T_STypefaceSize										= Select from drop down list predefined size of font. `nThe selected font size will be used in on screen menu.
T_StylPreview											= Press the "Test styling" button to get look & feel of selected styling settings below.
T_SoundEnable											= Sound can be emitted each time when event takes place. `nOne can specify sound frequency and duration.`n`nYou may slide the control by the following means: `n`n1) dragging the bar with the mouse; `n2) clicking inside the bar's track area with the mouse; `n3) turning the mouse wheel while the control has focus or `n4) pressing the following keys while the control has focus: ↑, →, ↓, ←, PgUp, PgDn, Home, and End. `n`nPgUp / PgDn step: 50 [ms]; `nInterval:         150 [ms]; `nRange:            50 ÷ 2 000 [ms]. `n`nTip: Recommended time is between 200 to 400 ms. `n`nPgUp / PgDn step: 50 [ms]; `nInterval:         150 [ms]; `nRange:            50 ÷ 2 000 [ms]. `n`nTip: Recommended time is between 200 to 400 ms.
T_TooltipEnable										= You can enable or disable the following tooltip: "Hotstring was triggered! [Shortcut] to undo." `nIf enabled, this tooltip is shown each time when even of displaying hotstring upon triggering it takes place. `nNext you can set accompanying features like timeout, position and even sound. 
T_TooltipPosition										= Specify where tooltip should be displayed by default.`n`nWarning: some applications do not accept "caret" position. `n`nThen automatically "cursor" position is followed.
T_TooltipTimeout										= The infinite tooltip stays displayed on a screen till next event is triggered. `nIt's adviced to set finite tooltip. `n`nYou may slide the control by the following means: `n`n1) dragging the bar with the mouse; `n2) clicking inside the bar's track area with the mouse; `n3) turning the mouse wheel while the control has focus or `n4) pressing the following keys while the control has focus: ↑, →, ↓, ←, PgUp, PgDn, Home, and End. `n`nPgUp / PgDn step: 500 [ms]; `nInterval:         500 [ms]; `nRange:            1000 ÷ 10 000 [ms].
T_TriggerstringTips										= The triggerstring tips are displayed to help you recognize which triggerstrings are defined or available. `nThey are displayed in form of short list (tooltips).`n`nYou can define styling of triggerstring tips: Menu → Configuration.
T_TtSortingOrder										= The sorting order let you define how the triggerstring tips list positions are sorted out. `nThere are two options, which can be active on the same time: alphabetically or by length. `nYou can check out the differences by pressing the Tooltip test button.
T_TtMaxNoOfTips										= Maximum length of the triggerstring tips list. `n`nIf currently available list is longer, only the specified amount of triggerstring tips is displayed. `nPlease mind that displayed list could be just shorter.
T_TtNoOfChars											= It is possible to configure triggerstring tips to be displayed only if some first characters are already entered. `nE.g. if this parameter is set to 2, the first list appears if 2 or more characters of any existing triggerstring tip are entered.
T_ATT1												= If active triggerstring tips are enabled, then it is possible to use keyboard shortcuts `nto enter one of the triggerstrings from currently displayed list. `n`nActive triggerstring shortcuts: `n`nControl + Enter to enter any of the triggerstring tips `nControl + ↓ or Control + ↑ to move down or up on the list `n Control + Tab or Control + Shift + Tab to move down or up on the list.
T_TtComposition										= `n`nOf course if additional columns are chosen, window will become wider.
T_SMT2												= This option let's you to display permanent, "static" window `nwhere you can always find up-to-date "triggerstring tips" and "hotstring menus". `n`nOptions are combinations of other "events" options (set in other tabs).
)"
	TransA					:= V1_Assoc()	;this associative array (global) is used to store translations of this application text strings
	
	if (decision[1] = "create")
	{
		V1_FileAppend(TransConst, decision[2] . "\" . "English.txt", "UTF-8")
		if (V1_ErrorLevel)
		{
			ExitValue := 14
			V1_MsgBox(c_MB_I_Error, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . "error", "English.txt" . A_Space . "file couldn't be created for some reason." . A_Space . "Exiting." . "`n`n" . decision[2] . "\" . "English.txt" . "`n`n" . "Error no." . A_Space . ExitValue . ".")	;these text strings cannot be localized
			ExitApp(ExitValue)		;Config.ini file couldn't be created for some reason. Exiting.
		}
	}	
	
	if (decision[1] = "load")
	{
		F_ParseLanguageFile(TransConst)	;texts which are missing in the file, e.g. in a file of an older version, stay in English
		v_TheWholeFile := V1_FileRead(decision[2] . "\" . ini_Language)
		if (V1_ErrorLevel)
		{
			V1_MsgBox(c_MB_I_Error + c_MB_B_OK, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . "error", ini_Language . A_Space . "file couldn't be read for some reason." . A_Space . "The default English text definitions will be loaded.")	;these text strings cannot be localized
			return
		}	
		F_ParseLanguageFile(v_TheWholeFile)
		return
	}
	F_ParseLanguageFile(TransConst)
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_ParseLanguageFile(argument)
{
	global	;assume-global mode
	local 	tick := false, key := "", val := ""
			,WithoutLastChar := 0,	AllChars := 0,		LastChar := ""
	
	Loop Parse, argument, "=`n", A_Space "" A_Tab "`r"
	{
		if ((InStr((LTrim(A_LoopField)), ";", A_StringCaseSense) = 1) or ((StrLen(A_LoopField) = 1) and (A_LoopField = "`r"))) ;this line don't take into account lines starting with semicolon (;) or empty
			Continue
		if (A_LoopField)	;this line is necessary for variant with plain variable (without file loading)
		{
			if !(tick)
			{
				key := A_LoopField
,				tick := true
			}
			else
			{
				val := A_LoopField
,				tick := false
			}			
			TransA[key] := val
		}
	}
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_CheckCreateLogFolder()
{
	global 	;assume-global mode of operation
	local	DefaultFolder := v_ScriptDir . "\" . "Log"	;Libraries folder already exists
	; local	DefaultFolder := SubStr(ini_HADL, 1, -StrLen("Libraries") - 1) . "\" . "Log"	;Libraries folder already exists
		,	SecondFolder := A_ScriptDir . "\" . "Log"

	if (!InStr(FileExist(DefaultFolder), "D", A_StringCaseSense))
	{
		SetTimer(F_ChangeButtonNames,50)
		V1_MsgBox(c_MB_B_YesNo + c_MB_I_Question, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["question"] . A_Space . TransA["1 or 2"], "Log" . A_Space . TransA["does not exist. Where would you like to create it?"] . "`n`n" . "1." . A_Space . TransA["Default location"] . ":" . "`n" . DefaultFolder . "`n`n" . "2." . A_Space . TransA["Current script / application location"] . ":" . "`n" . SecondFolder)
		if (V1_MsgResult = "Yes")	;1 = Default location
			F_CreateLogFoder(DefaultFolder)
		if (V1_MsgResult = "No")	;2 = Current script / application location, scenario when script is run e.g. from USB pendrive
			F_CreateLogFoder(SecondFolder)
	}	
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_CreateLogFoder(folder)
{
	global	;assume-global mode of operation
	ExitValue := 9

	V1_FileCreateDir(folder)
	if (V1_ErrorLevel)
	{
		ExitValue := 9
		V1_MsgBox(c_MB_I_Error, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["error"], TransA[ "The following folder wasn't created for some reason"] . ":" . "`n`n" . folder . "`n" . TransA["Exiting"] . "." . "`n`n" . TransA["Error no."] . A_Space . ExitValue . ".")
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
		Hotstring("EndChars", HotstringEndChars)
	Catch
		V1_MsgBox("16", SubStr(A_ScriptName, 1, -4) . A_Space . TransA["Error"], A_ThisFunc . A_Space . TransA["Something went wrong with hotstring EndChars"] . ":" . "`n`n" . "EndChars" . ":" . A_Space . HotstringEndChars)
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
			V1_MsgBox(c_MB_I_Exclamation, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["error"], TransA["Problem with writing parameter"] . A_Space . Parameter . A_Space . TransA["to the file"] . "`n" . IniFilename . "`n`n" . TransA["Non-existing or corrupted file."] . TransA["The following default value"] . "`n" . IniParam . "`n" . TransA["will be used."])
		}
		else
			V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Default value of"] . A_Space . Parameter . A_Space . TransA["was written to the file"] . "`n" . IniFilename . "`n`n" . TransA["The following default value"] . "`n" . IniParam . "`n" . TransA["will be used."])
	}
}	
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CheckCreateLanguageTxt(FileName)
{
	global	;assume-global mode of operation
	local	ExitValue := 0
		,	DefaultFolder := c_AppDataLocal . "\" . SubStr(A_ScriptName, 1, -4) . "\" . "Languages"
		,	SecondFolder := A_ScriptDir . "\" . "Languages"

	if (FileExist(v_ScriptDir . "\" . "Languages" . "\" . FileName))
	{
		F_LoadCreateTranslationTxt("load", v_ScriptDir . "\" . "Languages")
		return
	}	

	if (!FileExist(v_ScriptDir . "\" . "Languages" . "\" . FileName))
	{
		SetTimer(F_ChangeButtonNames,50)		;This is a trick to change label names of the following MsgBox
		V1_MsgBox(c_MB_B_YesNo + c_MB_I_Question, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["question"] . A_Space . TransA["1 or 2"], ini_Language . A_Space . TransA["does not exist. Instead default English.txt will be created. Where would you like to create it?"] . "`n`n" . "1." . A_Space . TransA["Default location"] . ":" . "`n" . DefaultFolder . "`n`n" . "2." . A_Space . TransA["Current script / application location"] . ":" . "`n" . SecondFolder)
		if (V1_MsgResult = "Yes")	;1 = Default location
			F_CheckFolderCreateTranslationTxt(DefaultFolder)
		if (V1_MsgResult = "No")	;2 = Current script / application location, scenario when script is run e.g. from USB pendrive
			F_CheckFolderCreateTranslationTxt(SecondFolder)
	}	
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CheckFolderCreateTranslationTxt(folder)
{
	global	;assume-global mode of operation
	ExitValue := 0

	if (!InStr(FileExist(folder), "D", A_StringCaseSense))				; if  there is no "Languages" subfolder 
	{
		V1_FileCreateDir(folder)
		if (V1_ErrorLevel)
		{
			ExitValue := 9
			V1_MsgBox(c_MB_I_Error, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["error"], TransA[ "The following folder wasn't created for some reason"] . ":" . "`n`n" . folder . "`n" . TransA["Exiting"] . "." . "`n`n" . TransA["Error no."] . A_Space . ExitValue . ".")
			ExitApp(ExitValue) ; subfolder wasn't created for some reason.
		}	
		F_LoadCreateTranslationTxt("create", folder)
	}	
	if (InStr(FileExist(folder), "D", A_StringCaseSense))				; if  there is no "Languages" subfolder 	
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

	V1_Process("Exist", ScriptNoExt . ".exe")
	if (V1_ErrorLevel != 0) and (V1_ErrorLevel != PID)	;name of the process is returned in V1_ErrorLevel variable if it is different than 0
		IfExistSF_exe := true
	V1_Process("Exist", ScriptNoExt . ".ahk")
	if (V1_ErrorLevel != 0) and (V1_ErrorLevel != PID)	;name of the process is returned in V1_ErrorLevel variable if it is different than 0
		IfExistSF_ahk := true

	if (IfExistSF_exe) or (IfExistSF_ahk)
	{
		V1_MsgBox(c_MB_I_Exclamation, A_ScriptName, "Second running instance of " . A_Space . ScriptNoExt . " detected:" . "`n" . (IfExistSF_exe ? ScriptNoExt . ".exe" : ScriptNoExt . ".ahk"))
	}	
	; OutputDebug, % "IfExistSF_exe:" . IfExistSF_exe . A_Space . "IfExistSF_ahk:" . IfExistSF_ahk . "`n"
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
