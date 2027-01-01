/* 
 	Author:      	Maciej Słojewski (mslonik, http://mslonik.pl)
 	Purpose:     	Facilitate maintenance of (triggerstring, hotstring) concept.
 	Description: 	Hotstrings AutoHotkey concept expanded, editable with GUI and many more options.
 	License:     	MIT License
	Year:		2022 / 2023
*/
; -----------Beginning of auto-execute section of the script, directives and general settings -------------------------------------------------
; After the script has been loaded, it begins executing at the top line, continuing until a Return, Exit, hotkey/hotstring label, or the physical end of the script is encountered (whichever comes first). 
#Requires Autohotkey v2.0 		; Displays an error and quits if a version requirement is not met.    
#SingleInstance force		; Only one instance of this script may run at a time!
#Warn All, Off
KeyHistory(10)			; KeyHistory is necessary for A_PriorKey
A_HotkeyInterval := 1000			; Specifies the rate of hotkey activations beyond which a warning dialog will be displayed. Default value = 2000 ms.
A_MaxHotkeysPerInterval := 200			; Specifies the rate of hotkey activations beyond which a warning dialog will be displayed. Default value = 70.
A_MenuMaskKey := "vkE8"  		; vkE8 is something unassigned; this is important for F_Undo if triggerstring contained "l" and #z (Win + z) is applied as undo character
ListLines(false)			; ListLines is disabled to make it harder to determine how script works.
SendMode("Input")		; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir(A_ScriptDir)	; Ensures a consistent starting directory.
FileEncoding("UTF-16")		; Sets the default encoding for FileRead, FileReadLine, Loop Read, FileAppend, and FileOpen(). Unicode UTF-16, little endian byte order (BMP of ISO 10646). Useful for .ini files which by default are coded as UTF-16. https://docs.microsoft.com/pl-pl/windows/win32/intl/code-page-identifiers?redirectedfrom=MSDN Warning! UTF-16 is not recognized by Notepad++ editor (2021), which recognizes correctly UCS-2 (defined by the International Standard ISO/IEC 10646). BMP = Basic Multilingual Plane.
CoordMode("Caret", "Screen")		; Only Screen makes sense for functiofirmadd/ns prepared in this script to handle position of on screen GUIs. 
CoordMode("ToolTip", "Screen")		; Only Screen makes sense for functions prepared in this script to handle position of on screen GUIs. 
CoordMode("Mouse", "Screen")		; Only Screen makes sense for functions prepared in this script to handle position of on screen GUIs.
; - - - - - - - - - - - - - - - - - - - - - - - E X E  CONVERSION  - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
;Parameters in this section can be used to prepare executable file of ahk2exe.exe without GUI interface. All options are set within this file. The executable is made as little as possible by exchanging .exe with .bin file. Also other tricks are applied. 
global AppIcon			:= "hotstrings.ico" ; Imagemagick: convert hotstrings.svg -alpha off -resize 96x96 -define icon:auto-resize="96,64,48,32,16" hotstrings.ico
;@Ahk2Exe-Let 			U_AppIcon=%A_PriorLine~U)^(.+"){1}(.+)".*$~$2% 	; Keep this line and the previous one together
;@Ahk2Exe-SetMainIcon  	%U_AppIcon%
global AppVersion		:= "4.1.0"	;AutoHotkey 2, definitions in a database
;@Ahk2Exe-Let 			U_AppVersion=%A_PriorLine~U)^(.+"){1}(.+)".*$~$2% ; Keep this line and the previous one together

;The compiler will be run at least once for each Base directive line. Only for .exe  Base it is possible to encrypt content!
; @Ahk2Exe-Base 			Unicode 64-bit.bin,, 65001 
;@Ahk2Exe-Base 			..\v2\AutoHotkey64.exe 

;EXE file header, settings common for commercial and free releases
;@Ahk2Exe-SetFileVersion 	%U_AppVersion% 
;@Ahk2Exe-SetInternalName 	Hotstrings
;@Ahk2Exe-SetLanguage 		0x0409
;@Ahk2Exe-SetLegalTrademarks 	Damian Damaszke Dam IT
;@Ahk2Exe-SetVersion 		%U_AppVersion% 
;@Ahk2Exe-SetDescription 	Advanced tool for text replacement management.
; @Ahk2Exe-Let	 			U_BinExe=%A_BasePath~.*[\.]%		;only extension
; @Ahk2Exe-Obey 			U_bits, = %A_PtrSize% * 8
; @Ahk2Exe-Obey 			U_type, = "%A_IsUnicode%" ? "Unicode" : "ANSI"
;@Ahk2Exe-ExeName 			%A_ScriptName~\.[^\.]+$%.exe

;U_bin: bin → Cont, EXE → Nop
;The next lines comes from here: https://github.com/AutoHotkey/Ahk2Exe/blob/master/BinMod.ahk
; @Ahk2Exe-Debug 			A_BasePath: %A_BasePath%
; @Ahk2Exe-Obey 			U_Bin, = "%A_BasePath~^.+\.%" = "bin" ? "Cont" : "Nop" ; .bin?
; @Ahk2Exe-Debug 			U_Bin: %U_Bin%
; @Ahk2Exe-Obey 			U_au, = "%A_IsUnicode%" ? 2 : 1 ; Base file ANSI or Unicode?
;Encryption and compression (BinMod, UPX) are switched off: this release is open source and such files cause virus warnings
; @Ahk2Exe-PostExec 			"BinMod.exe" "%A_WorkFileName%"
; @Ahk2Exe-%U_Bin%  			"1%U_au%2.>AUTOHOTKEY SCRIPT<. RANDOM"
; @Ahk2Exe-Cont  			"%U_au%.AutoHotkeyGUI.RANDOM"
; @Ahk2Exe-Cont  			/ScriptGuard2
;Now compression
; @Ahk2Exe-PostExec 			"UPX.exe" "%A_WorkFileName%"
; @Ahk2Exe-Cont  			-q --all-methods --compress-icons=0, 0,, 1
;Now securing compressed file against decompression
; @Ahk2Exe-PostExec 			"BinMod.exe" "%A_WorkFileName%" "11.UPX." "1.UPX!.", 2
;EXE mainfest cleanup
;@Ahk2Exe-UpdateManifest 0 ,.

;@Ahk2Exe-SetCompanyName 	http://mslonik.pl Maciej Słojewski
;@Ahk2Exe-SetCopyright 		MIT License
;@Ahk2Exe-SetName 			%A_ScriptName~\.[^\.]+$%
;@Ahk2Exe-SetOrigFilename 	Free release
;@Ahk2Exe-SetProductName 	%A_ScriptName~\.[^\.]+$%
;@Ahk2Exe-SetProductVersion 	%U_AppVersion%

; @Ahk2Exe-Debug 			End of processing: %A_ScriptName~\.[^\.]+$%_%U_type%_%U_bits%_%U_BinExe%

#Include lib\GuiV1.ahk
#Include lib\CmdV1.ahk
#Include lib\Processes.ahk
#Include lib\HotstringStore.ahk
#Include lib\AhkScript.ahk
#Include lib\Layers.ahk
#Include lib\WAVlib.ahk
#Include lib\PianoNotes.ahk
#Include lib\Sounds.ahk
#Include InputHookManager\InputHookClient.ahk
;@Ahk2Exe-AddResource InputHookManager\InputHookManager.ahk, INPUTHOOKMANAGER.AHK
#Include src\Globals.ahk
; - - - - - - - - - - - - - - - - - - - - - - - S E C T I O N    O F    G L O B A L     V A R I A B L E S - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
global	v_SilentMode 			:= ""	 	; the only one parameter of Hotstrings app available to user: l like "siLent mode"
,		v_LogCounter 			:= 0
,		v_CntCumGain			:= 0			;for logging, Counter Cumulative Gain
,		f_MainGUIresizing 		:= true 		;when Hotstrings Gui is displayed for the very first time; f_ stands for "flag"
,		TT_C1Hwnd 			:= 0 		;Triggerstring Tips Composition no. 1: triggestring tips only; must be declared explicitly because is used in #if directives (pre processed).
,		TT_C2Hwnd 			:= 0			;Triggerstring Tips Composition no. 2: triggestring tips + triggers (2 columns); must be declared explicitly because is used in #if directives (pre processed).
,		TT_C3Hwnd 			:= 0			;Triggerstring Tips Composition no. 3: triggestring tips + triggers + hotstrings (3 columns); must be declared explicitly because is used in #if directives (pre processed).
,		TT_C4Hwnd 			:= 0 		;Triggerstring Tips Composition no. 3: static window; must be declared explicitly because is used in #if directive (pre processed)
,		HMenuCLIHwnd 			:= 0 
,		HMenuAHKHwnd			:= 0 
,		HS3GuiHwnd 			:= 0 
,		HS3SearchHwnd			:= 0
,		HS4GuiHwnd 			:= 0 
,		MoveLibsHwnd			:= 0
,		TDemoHwnd 			:= 0 
,		HDemoHwnd 			:= 0 		;This is a trick to initialize global variables in order to not get warning (#Warn) message
,		ATDemoHwnd			:= 0
,		HotstringDelay			:= 0
,		WhichMenu 			:= "" 		;available values: CLI or MSI
,		v_EndChar 			:= "" 		;initialization of this variable is important in case user would like to hit "Esc" and GUI TT_C4 exists.
,		AppStartTime			:= "" 		;When application got started, this parameter is used for performance statistics
,		v_EnDis				:= true
, 		v_TotalHotstringCnt 	:= 0
,		v_LibHotstringCnt		:= 0 		;no of (triggerstring, hotstring) definitions in single library
,		ini_TTCn				:= 0 		;this variable could be triggered by left mouse click when script is initialized.
,		v_Qinput				:= "" 		; to store substring of v_InputString related to possible question mark (inside) option
,		c_MB_I_Error			:= 16		;constant, MsgBox icon hand (stop/error)
,		c_MB_I_Question		:= 32		;constant, MsgBox icon question
,		c_MB_I_Exclamation		:= 48		;constant, MsgBox icon exclamation
,		c_MB_I_Info			:= 64		;constant, MsgBox icon asterisk (info)
,		c_MB_B_OK				:= 0			;constant, MsgBox button, OK
,		c_MB_B_YesNo			:= 4			;constant, MsgBox buttons, Yes/No
,		c_MB_M_AonTop			:= 4096		;constant, MsgBox modality, System Modal (always on top)
,		c_MB_DB_2nd			:= 256		;constant, MsgBox default button, second
,		v_Triggerstring		:= ""		;to store d(t, o, h) -> t entered by user in GUI.
,		ini_ShowWhiteChars		:= false		;future: show white characters (e.g. space) within GUI in form of special characters. For example <space> = U+2423 (open box ␣)
,		v_LicenseType			:= "free"		;"pro" or "free"
,		v_LicenseName			:= "MIT license"
,		c_xmarg 				:= 10				;pixels, default value (it can be changed by user)
,		c_ymarg 				:= 10				;pixels, default value (it can be changed by user)
,		c_FontColor			:= "Black"
,		c_FontColorHighlighted	:= "Blue"
,		c_WindowColor			:= "Default"
,		c_ControlColor 		:= "Default"
,		c_FontSize 			:= 10 ;points
,		c_FontType 			:= "Consolas"
,		f_100msRun 			:= false				;global flag: timer is running, 100 ms, for concurrent press of Shift keys
,		f_WasReset			:= false				;global flag: Shift key memory reset (to reset hotstring recognizer)
,		c_MHDelimiter			:= "¦"				;global constant: unique character applied as delimiter for menu hotstrings
,		c_TextDelimiter		:= "‖"				;global constant: unique character applied as delimiter for text
,		c_dHK_UndoLH			:= "~#z"				;global constant: default (d) hotkey (HK) for Undo
,		c_dHK_CopyClip			:= "~^#c"				;global constant: default (d) hotkey (HK) for Copy to clipboard future hotstring content
,		c_dHK_CallGUI 			:= "#^h"				;global constant: default (d) hotkey (HK) for calling main application GUI
,		c_dHK_ToggleTt			:= "none"				;global constant: default (d) hotkey (HK) for toggling the triggestring tips
,		c_AppDataLocal			:= SubStr(A_Desktop, 1, -7) . "AppData\Local"	;default location for folders of Hotstrings application: ;C:\Users\<User>\AppData\Local\. The same location is used in the NSIS installer.
,		IdTT_C4_LB1			:= 0					;in order to get rid of warnings in specific situation: file BOM is incorrect and user clicked somethint
,		IdTT_C4_LB2			:= 0					;in order to get rid of warnings in specific situation: file BOM is incorrect and user clicked somethint
,		IdTT_C4_LB3			:= 0					;in order to get rid of warnings in specific situation: file BOM is incorrect and user clicked somethint
,		f_RShiftDown 			:= false
,		f_LShiftDown 			:= false
,		v_SendFun				:= ""				;last used output function; important for F_Undo
,		f_EndChar				:= false				;global flag, set when RWin key is pressed and if user configured RWin to trigger EndChar
,		ini_LicenseKey			:= ""				;global variable
,		v_ScriptDir			:= c_AppDataLocal 	. "\" . SubStr(A_ScriptName, 1, -4)	;default value
,		ini_HADConfig			:= v_ScriptDir 	. "\" . "Config.ini"				;default value
,		ini_HADL				:= v_ScriptDir 	. "\" . "Libraries"  				;default value
,		ini_THLog				:= ""
,		ini_Language			:= "English.txt"		;default value
,		ini_GuiReload			:= false				;default value, if true, application will be reloaded
,		ini_CheckRepo			:= false				;default value, if true GitHub server is asked for presence of new application version
,		ini_DownloadRepo		:= false				;default value, if true new version should be downloaded
,		ini_RWin_EndChar		:= false				;default value, if true RWin key acts as EndChar
; #Include, %A_ScriptDir%\includes\Gdip_Part.ahk		;output function "P (Picture)"
; #Include, %A_ScriptDir%\includes\ScriptGuard1.ahk 	;https://www.autohotkey.com/boards/viewtopic.php?f=6&t=80229 to encrypt content
; - - - - - - - - - - - - - - - - - - - - - - - B E G I N N I N G    O F    I N I T I A L I Z A T I O N - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
Critical("On")
F_LoadCreateTranslationTxt() 			;Initially this function is run without arguments and then it loads default (English) text strings into memory, so they can be used at any moment when necessary. If run with arguments (later in the code flow) it loads definition from localization file defined in Config.ini. Until localization file is loaded, all the messages are displayed in English.
F_CheckFileEncoding(A_ScriptFullPath)	;Checks, as early as possible, if script is utf-8 compliant. it has plenty to do wiith github download etc. If it's not compliant, it tries to change encoding. If it is not successful, it exits. 
F_CheckDuplicates()					;Checks if second instance of script or executable isn't running
F_CheckCreateConfigIni() 			;Try to load up configuration file. If this file do not exists, create it. If it isn't possible, script exits.

F_Validate_IniParam(&ini_Language, ini_HADConfig, "GraphicalUserInterface", "Language")
F_CheckCreateLanguageTxt(ini_Language)	; -> F_LoadCreateTranslationTxt. This is not only about the file creation, but also about loading of content. If everything is fine since this moment all messagges and GUIs are localized.

F_Validate_IniParam(&ini_GuiReload, ini_HADConfig, "GraphicalUserInterface", "GuiReload")
F_Validate_IniParam(&ini_CheckRepo, ini_HADConfig, "Configuration", "CheckRepo")
F_Validate_IniParam(&ini_DownloadRepo, ini_HADConfig, "Configuration", "DownloadRepo")

if (ini_CheckRepo)					;if user selected tick "Check if update is availabe on startup" then information about version is displayed.
	F_VerUpdCheckServ("OnStartUp")	;param[1] := {"OnStartUp", "ReturnResult" or by default just show server version}
if (ini_DownloadRepo) 				;if user selected tick "Download if update is available on startup" then application is restarted (.ahk or .exe)
	and (F_VerUpdCheckServ("ReturnResult"))	;param[1] := {"OnStartUp", "ReturnResult" or by default just show server version}
{
	ini_GuiReload := true
	F_Validate_IniParam(&ini_GuiReload, ini_HADConfig, "GraphicalUserInterface", "GuiReload")
	F_VerUpdDownload()				;-> F_ReloadApplication. Downloads, overwrites with new version and restarts script or executable.
}
if (ini_GuiReload) and (FileExist(A_ScriptDir . "\" . "temp.exe"))	;flag ini_GuiReload is set also if Update function is run with Hostrings.exe. So after restart temp.exe is removed.
{
	try
		V1_FileDelete(A_ScriptDir . "\" . "temp.exe")
	Catch Error as e
	{
		V1_MsgBox("16", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["error"], "temp.exe" . A_Space . TransA["file couldn't be deleted for some reason."] . "`n`n" . e.Message)	;16 = Icon Hand (stop/error) ;183 : Cannot create a file when that file already exists.
	}
}

F_Validate_IniParam(&ini_HADL, ini_HADConfig, "Configuration", "HADL")
F_Validate_IniParam(&ini_RWin_EndChar, ini_HADConfig, "Configuration", "RWin_EndChar")
F_CheckCreateLibraryFolder()
F_OpenStore()						;database with definitions; new and changed .csv files are imported
F_ValidateIniLibSections() 			;fills in ini_LoadLib[] and ini_ShowTipsLib[]
F_CheckCreateLogFolder()

F_LoadSignalingParams()				;tu jestem
F_LoadSounds()
; 3. Load content of configuration file into configuration variables. The configuration variable names start with "ini_" prefix.
;Read all variables from specified language .ini file. In order to distinguish GUI text from any other string or variable used in this script, the GUI strings are defined with prefix "t_".
F_LoadGUIPos()
F_LoadGUIstyle()
F_LoadFontSize()
F_LoadSizeOfMargin()
F_LoadFontType()
F_LoadTTStyling()
F_LoadHMStyling()
F_LoadATStyling()
F_LoadHTStyling()
F_LoadUHStyling()
F_LoadConfiguration()
F_LoadLayers()					;InputHookManager
F_LoadEndChars() ; Read from Config.ini values of EndChars. Modifies the set of characters used as ending characters by the hotstring recognizer.

F_InitiateTrayMenus(v_SilentMode)

F_GuiHS3_Create()
F_HS3_DefineConstants()
F_GuiHS3_DetermineConstraints()
F_GuiHS4_Create()
F_GuiHS4_DetermineConstraints()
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

F_UpdateSelHotLibDDL()

if (ini_HK_IntoEdit != "none")
{
	V1_Hotkey("IfWinExist", "ahk_id" HS3GuiHwnd)
	V1_Hotkey(ini_HK_IntoEdit, "F_PasteFromClipboard", "On")
	V1_Hotkey("IfWinExist", "ahk_id" HS4GuiHwnd)
	V1_Hotkey(ini_HK_IntoEdit, "F_PasteFromClipboard", "On")
	V1_Hotkey("IfWinExist")	;To turn off context sensitivity (that is, to make subsequently-created hotkeys work in all windows)
}

; 4. Load definitions of (triggerstring, hotstring) from Library subfolder.
V1_Gui("1: Default")	;this line is necessary to not show too many Guis on time of loading hotstrings from library
F_LoadHotstringsFromLibraries()	;→ F_LoadDefinitionsFromFile() -> F_CreateHotstring
F_RefreshTips()
F_InitiateInputHook()

V1_TrayTip(A_ScriptName, TransA["Hotstrings have been loaded"], "", "1")	;1 = Info icon
SetTimer(HideTrayTip,-5000)				;more general approach; for details see https://www.autohotkey.com/docs/commands/TrayTip.htm#Remarks

Loop Files, v_ScriptDir . "\Languages\*.txt"
	V1_Menu("SubmenuLanguage", "Add", A_LoopFileName, "F_ChangeLanguage")
F_ChangeLanguage()

V1_Menu("Tray", "UseErrorLevel")	;This line is necessary for both Menus to make future use of UseErrorLevel parameter.
V1_Menu("StyleGUIsubm", "Add", TransA["Light (default)"], "F_StyleOfGUI")
V1_Menu("StyleGUIsubm", "Add", TransA["Dark"], "F_StyleOfGUI")
F_StyleOfGUI()

V1_Menu("ConfGUI", "Add", TransA["Save position of application window"] . "`tCtrl + S", "F_SaveGUIPos")
V1_Menu("ConfGUI", "Add", TransA["Change language"], ":SubmenuLanguage")
V1_Menu("ConfGUI", "Add")	;To add a menu separator line, omit all three parameters.
V1_Menu("ConfGUI", "Add", TransA["Show Sandbox"] . "`tCtrl + F6", "F_ToggleSandbox")
if (ini_Sandbox)
	V1_Menu("ConfGUI", "Check", TransA["Show Sandbox"] . "`tCtrl + F6")
else
	V1_Menu("ConfGUI", "UnCheck", TransA["Show Sandbox"] . "`tCtrl + F6")

V1_Menu("ConfGUI", "Add", TransA["Toggle main GUI"] . "`tF4", "F_ToggleRightColumn")
if (ini_WhichGui = "HS3")
	V1_Menu("ConfGUI", "Check", TransA["Toggle main GUI"] . "`tF4")
else
	V1_Menu("ConfGUI", "UnCheck", TransA["Toggle main GUI"] . "`tF4")

V1_Menu("ConfGUI", "Add")	;To add a menu separator line, omit all three parameters.
V1_Menu("ConfGUI", "Add", TransA["Style of GUI"], ":StyleGUIsubm")

F_CreateMenu_SizeOfMargin()

V1_Menu("ConfGUI", "Add", TransA["Size of margin:"] . A_Space . "x" . A_Space . TransA["pixels"], ":SizeOfMX")
V1_Menu("ConfGUI", "Add", TransA["Size of margin:"] . A_Space . "y" . A_Space . TransA["pixels"], ":SizeOfMY")

V1_Menu("SizeOfFont", "Add", "8", "F_SizeOfFont")
V1_Menu("SizeOfFont", "Add", "9", "F_SizeOfFont")
V1_Menu("SizeOfFont", "Add", "10", "F_SizeOfFont")
V1_Menu("SizeOfFont", "Add", "11", "F_SizeOfFont")
V1_Menu("SizeOfFont", "Add", "12", "F_SizeOfFont")
V1_Menu("SizeOfFont", "Check", c_FontSize)
V1_Menu("ConfGUI", "Add", TransA["Size of font"], ":SizeOfFont")

V1_Menu("FontTypeMenu", "Add", "Arial", "F_FontType")
V1_Menu("FontTypeMenu", "Add", "Calibri", "F_FontType")
V1_Menu("FontTypeMenu", "Add", "Consolas", "F_FontType")
V1_Menu("FontTypeMenu", "Add", "Courier", "F_FontType")
V1_Menu("FontTypeMenu", "Add", "Verdana", "F_FontType")
V1_Menu("FontTypeMenu", "Check", c_FontType)
V1_Menu("ConfGUI", "Add", TransA["Font type"], ":FontTypeMenu")

V1_Menu("Submenu1Shortcuts", "Add", TransA["Call Graphical User Interface"] 				. "`t" . F_ParseHotkey(ini_HK_Main, 	"space"), "F_GuiShortDef")
V1_Menu("Submenu1Shortcuts", "Add", TransA["Copy clipboard content into `"Enter hotstring`""] . "`t" . F_ParseHotkey(ini_HK_IntoEdit, "space"), "F_GuiShortDef")
V1_Menu("Submenu1Shortcuts", "Add", TransA["Undo the last hotstring"] 					. "`t" . F_ParseHotkey(ini_HK_UndoLH, 	"space"), "F_GuiShortDef")
V1_Menu("Submenu1Shortcuts", "Add", TransA["Toggle triggerstring tips"] 					. "`t" . F_ParseHotkey(ini_HK_ToggleTt, "space"), "F_GuiShortDef")
V1_Menu("Configuration", "Add", TransA["Shortcut (hotkey) definitions"], ":Submenu1Shortcuts")

;Warning: order of SubmenuEndChars have to be alphabetical. Keep an eye on it. This is because after change of language specific menu items are related with associative array which also keeps to alphabetical order.
V1_Menu("SubmenuEndChars", "Add", TransA["Apostrophe '"], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Backslash \"], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Closing Curly Bracket }"], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Closing Round Bracket )"], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Closing Square Bracket ]"], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Colon :"], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Comma ,"], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Dot ."], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Enter"], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Exclamation Mark !"], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Minus -"], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Opening Curly Bracket {"], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Opening Round Bracket ("], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Opening Square Bracket ["], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Question Mark ?"], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Quote `""], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Semicolon `;"], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Slash /"], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Space"], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Tab"], "F_ToggleEndChars")
V1_Menu("SubmenuEndChars", "Add", TransA["Underscore _"], "F_ToggleEndChars")
F_ToggleEndChars()
V1_Menu("Configuration", "Add", TransA["Events: signalling"], "F_GuiEvents")
Func_GuiStylingMenu		:= F_EventsStyling
V1_Menu("Configuration", "Add", TransA["Events: styling"], "F_EventsStyling")
F_EventsStyling(true)	;prepare the window
V1_Menu("Configuration", "Add", TransA["Graphical User Interface"], ":ConfGUI")
V1_Menu("Configuration", "Add")
V1_Menu("Configuration", "Add", TransA["Toggle trigger characters (↓ or EndChars)"], ":SubmenuEndChars")
V1_Menu("Configuration", "Add")
V1_Menu("Configuration", "Add", TransA["Restore default configuration"], "F_RestoreDefaultConfig")
V1_Menu("Configuration", "Add", TransA["Open Config.ini folder in Windows Explorer"], "F_OpenConfigIniLocation")
V1_Menu("Configuration", "Add", TransA["Open Config.ini in your default editor"], "F_OpenConfigIniInEditor")
V1_Menu("Configuration", "Add", TransA["Copy Config.ini folder path to Clipboard"], "F_PathtoClipboard")
V1_Menu("Configuration", "Add")	;line separator
V1_Menu("SendLevelSumbmenu", "Add", "0", "F_SetSendLevel")
V1_Menu("SendLevelSumbmenu", "Add", "1", "F_SetSendLevel")
V1_Menu("SendLevelSumbmenu", "Add", "2", "F_SetSendLevel")
V1_Menu("SendLevelSumbmenu", "Add", "3", "F_SetSendLevel")
V1_Menu("Configuration", "Add", TransA["Output (SendLevel) value"], ":SendLevelSumbmenu")
V1_Menu("SendLevelSumbmenu", "Check", ini_SendLevel)
V1_Menu("MinSendLevelSubm", "Add", "0", "F_SetMinSendLevel")
V1_Menu("MinSendLevelSubm", "Add", "1", "F_SetMinSendLevel")
V1_Menu("MinSendLevelSubm", "Add", "2", "F_SetMinSendLevel")
V1_Menu("MinSendLevelSubm", "Add", "3", "F_SetMinSendLevel")
V1_Menu("Configuration", "Add", TransA["Input (MinSendLevel) value"], ":MinSendLevelSubm")
V1_Menu("MinSendLevelSubm", "Check", ini_MinSendLevel)
V1_Menu("Configuration", "Add")
V1_Menu("Configuration", "Add", TransA["Key to trigger definition"] . "`t" . TransA["Right Windows Key"], "F_MenuTriggerRWin")
V1_Menu("Configuration", "Add")	;line separator
V1_Menu("Configuration", "Add", F_Text("Use InputHookManager and layers"), "F_ToggleManager")
V1_Menu("Configuration", "Add", F_Text("Layers configuration"), "F_GuiLayers")
V1_Menu("Configuration", ini_UseManager ? "Check" : "UnCheck", F_Text("Use InputHookManager and layers"))
V1_Menu("Configuration", ini_UseManager ? "Enable" : "Disable", F_Text("Layers configuration"))
V1_Menu("HSMenu", "Add", TransA["Configuration"], ":Configuration")
V1_Menu("HSMenu", "Add", TransA["Search (F3)"], "F_Searching")
V1_Menu("LibrariesSubmenu", "Add", TransA["Enable/disable libraries"], "F_RefreshListOfLibraries")
V1_Menu("LibrariesSubmenu", "Add", TransA["Enable/disable triggerstring tips"], "F_RefreshListOfLibraryTips")
F_RefreshListOfLibraries()	; this function calls F_RefreshListOfLibraryTips() as both options are interrelated
V1_Menu("LibrariesSubmenu", "Add")	;To add a menu separator line, omit all three parameters.
V1_Menu("LibrariesSubmenu", "Add", TransA["Visit public libraries webpage"], "F_PublicLibraries")
V1_Menu("LibrariesSubmenu", "Add", TransA["Open libraries folder in Windows Explorer"], "F_OpenLibrariesFolderInExplorer")
V1_Menu("LibrariesSubmenu", "Add", TransA["Download public libraries"], "F_DownloadPublicLibraries")
V1_Menu("LibrariesSubmenu", "Add")	;line separator
V1_Menu("LibrariesSubmenu", "Add", F_Text("Load new and changed .csv files"), "F_ImportChangedLibraries")
V1_Menu("LibrariesSubmenu", "Add", F_Text("Save changed libraries to .csv files"), "F_ExportChangedLibraries")
V1_Menu("LibrariesSubmenu", "Add")	;To add a menu separator line, omit all three parameters.
V1_Menu("LibrariesSubmenu", "Add", TransA["Import from .ahk to .csv"], "F_ImportLibrary")
V1_Menu("ExportSubmenu", "Add", TransA["Static hotstrings"], "F_ExportLibraryStatic")
V1_Menu("ExportSubmenu", "Add", TransA["Dynamic hotstrings"], "F_ExportLibraryDynamic")
V1_Menu("LibrariesSubmenu", "Add", TransA["Export from .csv to .ahk"], ":ExportSubmenu")
V1_Menu("LibrariesSubmenu", "Add")	;line separator
V1_Menu("LibrariesSubmenu", "Add", TransA["Add new library file"], "F_GuiAddLibrary")
V1_Menu("LibrariesSubmenu", "Add", TransA["Rename selected library filename"], "F_RenameLibrary")
V1_Menu("LibrariesSubmenu", "Add", TransA["Delete selected library file"], "F_DeleteLibrary")
V1_Menu("LibrariesSubmenu", "Add", TransA["Copy Libraries folder path to Clipboard"], "F_PathtoClipboard")
V1_Menu("LibrariesSubmenu", "Add")	;line separator
V1_Menu("LibrariesSubmenu", "Add", TransA["Edit library header"], "F_EditLibHeader")
V1_Menu("LibrariesSubmenu", "Add", TransA["Show library header"], "F_ShowLibHeader")

V1_Menu("HSMenu", "Add", TransA["Libraries"], ":LibrariesSubmenu")
V1_Menu("HSMenu", "Add", TransA["Clipboard Delay (F7)"], "F_GuiHSdelay")

V1_Menu("SubmenuReload", "Add", TransA["Reload in default mode"] . "`tShift + Ctrl + R", "F_ReloadApplication")
V1_Menu("SubmenuReload", "Add", TransA["Reload in silent mode"], "F_ReloadApplication")
V1_Menu("AppSubmenu", "Add", TransA["Reload"], ":SubmenuReload")

V1_Menu("AppSubmenu", "Add", TransA["Hotstrings active"] . "`tF10", "F_SuspendTipsAndHotkeys")
V1_Menu("AppSubmenu", "Add", TransA["Triggerstring tips active"] . "`tF11", "F_SuspendAllTips")
F_ShowTicks()
V1_Menu("AppSubmenu", "Add", TransA["Exit"], "F_Exit")
V1_Menu("AppSubmenu", "Add")	;To add a menu separator line, omit all three parameters.
V1_Menu("AppSubmenu", "Add", TransA["Application hotstrings && hotkeys"], "F_InternalHot")
V1_Menu("AppSubmenu", "Add")	;To add a menu separator line, omit all three parameters.
V1_Menu("AutoStartSub", "Add", TransA["Default mode"], "F_AddToAutostart")
V1_Menu("AutoStartSub", "Add", TransA["Silent mode"], "F_AddToAutostart")
V1_Menu("AppSubmenu", "Add", TransA["Add to Autostart"], ":AutoStartSub")

; F_CompileSubmenu()	;no longer used
V1_Menu("AppSubmenu", "Add", TransA["Version / Update"], "F_GuiVersionUpdate")
V1_Menu("AppSubmenu", "Add")
V1_Menu("SubmenuLog", "Add", TransA["enable"], "F_MenuLogEnDis")
V1_Menu("SubmenuLog", "Add", TransA["disable"], "F_MenuLogEnDis")
V1_Menu("AppSubmenu", "Add", TransA["Log triggered hotstrings"], ":SubmenuLog")
V1_Menu("AppSubmenu", "Add", TransA["Open log folder in Windows Explorer"], "F_OpenLogFolder")
V1_Menu("AppSubmenu", "Add", TransA["Open current log (view only)"], "F_ViewCurrentLog")
V1_Menu("AppSubmenu", "Add", TransA["Copy Log folder path to Clipboard"], "F_PathtoClipboard")
V1_Menu("AppSubmenu", "Add")
V1_Menu("AppSubmenu", "Add", TransA["Application statistics"] . "`tShift + Ctrl + S", "F_AppStats")
V1_Menu("AboutHelpSub", "Add", TransA["Help: Hotstrings application"] . "`tF1", "F_GuiAboutLink1")
V1_Menu("AboutHelpSub", "Add", TransA["Help: AutoHotkey Hotstrings reference guide"] . "`tCtrl+F1", "F_GuiAboutLink2")
V1_Menu("AboutHelpSub", "Add")

V1_Menu("AboutHelpSub", "Add", TransA["About this application..."], "F_GuiAbout")
V1_Menu("AboutHelpSub", "Add")
V1_Menu("AboutHelpSub", "Add", TransA["Show intro"], "F_GuiShowIntro")
V1_Menu("HSMenu", "Add", TransA["Application"], ":AppSubmenu")
V1_Menu("HSMenu", "Add", TransA["About / Help"], ":AboutHelpSub")
V1_Gui("HS3: Menu", "HSMenu")
V1_Gui("HS4: Menu", "HSMenu")

; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - Menu / Context menus - - - - - - - - - - - - - - - - - -
V1_Menu("ListView1_ContextMenu", "Add", TransA["Show library header"], "F_ShowLibHeader")
V1_Menu("ListView1_ContextMenu", "Add", TransA["Edit library header"], "F_EditLibHeader")
V1_Menu("ListView1_ContextMenu", "Add")
V1_Menu("ListView1_ContextMenu", "Add", TransA["Move definition to another library"], "F_MoveList")
V1_Menu("ListView1_ContextMenu", "Add", TransA["Delete selected definition"] . A_Space . "(F8 / Del)", "F_DeleteHotstring")
V1_Menu("ListView1_ContextMenu", "Add", TransA["Enable/disable selected definition"], "F_LV1_EnDisDefinition")
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - Menu / Context menus - - - - - - - - - - - - - - - - - -
F_MenuTriggerRWin()
if (ini_RWin_EndChar)
	V1_Hotkey("~RWin", "F_ProcessRWin", "On")

F_MenuLogEnDis()	;Position in Menu about loging
F_GuiAbout_CreateObjects()
F_GuiAbout_DetermineConstraints()
F_GuiVersionUpdate_CreateObjects()
F_GuiVersionUpdate_DetermineConstraints()

if (ini_ShowIntro)
	F_GuiShowIntro()
if (ini_OHTtEn)	;Ordinary Hostring Tooltip Enable
	F_Tt_HWT()	;prepare Gui → Tooltip (HWT = Hotstring Was Triggered)
if (ini_UHTtEn)	;Undid Hotstring Tooltip Enable
	F_Tt_ULH()	;prepare Gui → Tooltip (ULH = Undid the Last Hotstring)

F_LoadGUIstatic()
if (ini_TTCn = 4)	;static triggerstring / hotstring GUI 
	F_GuiTrigTipsMenuDefC4()
if (ini_GuiReload) and (v_SilentMode != "l")
	F_GUIInit()

;block for handling GuiEvents
F_GuiEvents_CreateObjects()
F_GuiEvents_DetermineConstraints()
F_GuiEvents_LoadValues()	;load values to guicontrols
F_EvBH_R1R2()
F_EvBH_R3R4()
F_EvBH_R7R8()
F_EvBH_S1()
F_EvBH_S3()
F_EvMH_R3R4()
F_EvMH_S2()
F_EvUH_R1R2()
F_EvUH_R3R4()
F_EvUH_R7R8()
F_EvUH_S1()
F_EvUH_S3()
F_EvTt_R1R2()
F_EvTt_R3R4()
F_EvTt_S1()
F_EvTt_S2()
F_EvSM_R1R2()
F_EvAT_R1R2()

AppStartTime := A_Now	;Date and time math can be performed with EnvAdd and EnvSub. Also, FormatTime can format the date and/or time according to your locale or preferences.
Critical("Off")
F_ConnectManager()
F_CheckShiftFunctions()	;at the end, when hotstrings are already active
f_IsLoaded := true

#Include src\Config.ahk
#Include src\SysTray.ahk
#Include src\Engine.ahk
#Include src\Manager.ahk
#Include src\LayersGui.ahk
#Include src\ApplyClose.ahk
#Include src\Data.ahk
#Include src\Gui.ahk
