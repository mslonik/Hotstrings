; Connection of Hotstrings with InputHookManager; Layer 1 -> Layer 2 -> Layer 3. Their window: LayersGui.ahk. Design: docs\InputHookManager.md
; InputHookManager is a separate program: it reads the keyboard, holds keys back and writes. This application only decides what has to be written.
; A new Config.ini switches it on. If ini_UseManager = false (also if Config.ini from an older version has no such setting), triggerstrings are recognized by AutoHotkey, and nothing from this file is used except of the menu.
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadLayers()
{
	global	;assume-global mode of operation
	local	i := 0

	F_RenameIniSection("Sequences", "Layers")	;name used before 4.1.0
	ini_UseManager := V1_IniRead(ini_HADConfig, "Layers", "UseInputHookManager", "0") = "1"
,	o_Layers := T_Layers(3), o_Layers.Writer := F_WriteHotstring, a_LayerTips := []
	for i in [1, 2, 3]
		o_Layers.List[i].Name := Format(F_Text("Layer {1}"), i)
	,	o_Layers.List[i].On := V1_IniRead(ini_HADConfig, "Layers", "Active" . i, "1") = "1"
	,	a_LayerTips.Push(i = 1 or V1_IniRead(ini_HADConfig, "Layers", "Tips" . i, "0") = "1")	;tips of Layer 1 are switched in the menu Libraries
	F_ReadLayersOfLibraries()
	if (ini_UseManager)
	{
		o_Client := T_InputHookClient("Hotstrings", 2, {Char: F_OnManagerChar, KeyDown: F_OnManagerKeyDown, KeyUp: (Vk, Sc) => F_BackspaceProcessing("", Vk, Sc), Forget: F_ForgetText, Lost: F_OnManagerLost, HookChanged: F_OnManagerHook, Problem: F_OnManagerProblem}, F_InputLevel())
		o_Client.Prepare(), OnExit((*) => (o_Client.Close(), 0))
	}
}

F_RenameIniSection(OldName, NewName)
{
	global	ini_HADConfig
	local	Content := ""
	try	;IniRead reports an error if there is no such section
	{
		Content := IniRead(ini_HADConfig, OldName)
		if (Content != "") and (IniRead(ini_HADConfig, NewName, , "") = "")
			IniWrite(Content, ini_HADConfig, NewName)
		IniDelete(ini_HADConfig, OldName)
	}
}

F_ConnectManager()	;when all definitions are loaded
{
	global	ini_UseManager, o_Client
	if (ini_UseManager)
		o_Client.Connect()
}
; - - - - - - - - - - - - - - events from InputHookManager - - - - - - - - - - - - - -
F_OnManagerChar(Char, IsMenu)
{
	global	v_InputH
	if (IsMenu)
		F_MenuChar(Char)
	else
		F_OneCharPressed(v_InputH, Char)
	F_CatchKeys()
}

F_MenuChar(Char)	;the manager blocks characters when a menu is displayed; the same keys as the hotkeys of the menu
{
	local	Code := DllCall("VkKeyScanW", "UShort", Ord(Char), "Short")
	if (Code >> 8 = 1) and ((Code & 0xFF) >= 0x31) and ((Code & 0xFF) <= 0x37)	;Shift is still pressed, e.g. after "->": "!" is the key 1
		Char := Chr(Code & 0xFF)
	Switch Char, false
	{
		Case "1", "2", "3", "4", "5", "6", "7":	HK15__7(Char)
		Case "`t":	HK15__7(GetKeyState("Shift") ? "+Tab" : "Tab")
		Case "`n", "`r":	HK16_Enter("Enter")
		Case Chr(27):	HK1_Esc()
		Case "?":	SetTimer(HK18_, -1)	;its window would stop the next events
	}
}

F_OnManagerKeyDown(Vk, Sc, IsPhysical)
{
	global	o_Layers
	Critical("On")
	if (Vk = 0x08) and (!o_Layers.IsWaiting())
		o_Layers.Backspace()
	if (Vk = 0x08 or Vk = 0xA0 or Vk = 0xA1)
	{
		if (IsPhysical)
			F_PhysicalKeyDown(GetKeyName(Format("vk{:x}sc{:x}", Vk, Sc)))
	}
	else if (!F_IsTriggerKey(Vk))	;arrows, Home, End, PgUp, PgDn, Insert, Delete, Esc
		F_ForgetText()
	F_CatchKeys()
	Critical("Off")
}

F_CatchKeys()	;Tab and Enter wait for this program only if they would end a triggerstring now
{
	global	ini_UseManager, o_Client, o_Layers, f_HotstringsSuspended
	if (ini_UseManager)
		o_Client.CatchKeys(!f_HotstringsSuspended and !A_IsSuspended and !o_Client.IsPaused and o_Layers.IsKeyNeeded())
}

F_OnManagerLost()	;the manager was closed, it will be started again
{
	global	o_Layers, v_InputString, v_Qinput
	if (!o_Layers.IsWaiting())
		o_Layers.Reset(), v_InputString := "", v_Qinput := ""
}

F_OnManagerHook()	;ShiftFunctions has to be started after the manager
{
	global	f_IsLoaded
	if (f_IsLoaded)
		SetTimer(F_CheckShiftFunctions, -300)
}

F_OnManagerProblem(Text) => SetTimer(() => V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . "InputHookManager", Text . "`n`n" . F_Text("You can switch it off: menu Configuration, Use InputHookManager and layers.")), -10)
; - - - - - - - - - - - - - - keyboard: own InputHook or the manager - - - - - - - - - - - - - -
F_StartInput()
{
	global	ini_UseManager, o_Client, v_InputH
	if (ini_UseManager)
		o_Client.IsPaused := false
	else
	{
		v_InputH.Start()
	}
}

F_StopInput()	;F10
{
	global	ini_UseManager, o_Client, v_InputH
	if (ini_UseManager)
		o_Client.IsPaused := true, F_CatchKeys()
	else
		v_InputH.Stop()
}

F_BlockText(IsBlocked, IsPicture := false)	;a menu is displayed: characters choose its position. The menu of pictures reads its keys on its own
{
	global	ini_UseManager, o_Client, o_Layers, v_InputH
	if (!ini_UseManager)
		v_InputH.VisibleText := !IsBlocked
	else if (IsPicture)
		o_Client.IsPaused := IsBlocked
	else if (IsBlocked)
		o_Client.Menu(() => o_Layers.IsWaiting())
}

F_Send(Text, Mode := "Input")	;everything what a hotstring writes
{
	global	ini_UseManager, o_Client
	if (ini_UseManager) and (o_Client.Write(Text, Mode, A_SendLevel) = 1)
		return
	Switch Mode, false	;without the manager, or if it was just closed
	{
		Case "Event":		SendEvent(Text)
		Case "Play":		SendPlay(Text)
		Case "CapsLock":	SetStoreCapsLockMode(false), Send(Text)
		Default:			SendInput(Text)
	}
}

F_ReadLayersOfLibraries()
{
	global	o_Store, o_LibraryLayer
	local	Row := []
	o_LibraryLayer := V1_Assoc()
	for Row in o_Store.Layers()
		o_LibraryLayer[Row[1]] := Row[2]
}

F_LayerOf(Library)	;number of the layer; name of the library with or without .csv
{
	global	o_LibraryLayer
	local	Number := o_LibraryLayer[RegExReplace(Library, "i)\.csv\b.*$")]
	return Number = 2 or Number = 3 ? Number : 1
}
; - - - - - - - - - - - - - - recognition and output - - - - - - - - - - - - - -
F_ThisHotkey()	;name of the recognized hotstring, e.g. ":*Z:btw/"
{
	global	ini_UseManager, v_OwnHotkey
	return ini_UseManager ? v_OwnHotkey : A_ThisHotkey
}

F_LastEndChar()
{
	global	ini_UseManager, v_OwnEndChar
	return ini_UseManager ? v_OwnEndChar : A_EndChar
}

F_RecognizeHotstring(Char)	;the character is already on the screen; returns true if a hotstring was written or a menu is displayed
{
	global	;assume-global mode of operation
	if (f_HotstringsSuspended) or (A_IsSuspended)	;F10, search window
		return false
	if (!o_Layers.Type(Char))
		return false
	F_EndWriting()
	F_RememberForTips()	;at the end, so keys pressed in the meantime do not have to wait for tips
	return true
}

F_RememberForTips()	;a hotstring empties the memory of tips, but what it wrote may begin a triggerstring of another layer: ". a" -> ". A" -> "Api". So tips continue with the same text as the recognition
{
	global	;assume-global mode of operation
	if (o_Layers.IsWaiting())	;the menu needs the triggerstring
		return
	v_Qinput := "", v_InputString := o_Layers.Unfinished(a_LayerTips)
	if (v_InputString != "") and (ini_TTTtEn)
	{
		a_Tips := [], F_PTTT(v_InputString)
		if (a_Tips.Length)
			F_ShowTipsLater()
	}
}

F_WriteHotstring(M, Back, EndChar, Tail)	;the same functions as called by AutoHotkey; it erases the triggerstring itself, here it has to be done first
{
	global	;assume-global mode of operation
	local	Def := M.Def, Oflag := Def.Opt.OmitEnd ? true : false, IsRWin := f_EndChar and ini_RWin_EndChar, Out := ""

	Critical("On")
	Switch o_Client.Begin(Back)	;the triggerstring is erased; what is typed from now on is written after the hotstring
	{
		Case 0:	;the manager is not running
			if (Back)
				SendInput("{BackSpace " . Back . "}")
		Case 2:	return {Back: 0, Text: "", Known: false}	;too late, the next characters are already on the screen
	}
	v_OwnHotkey := ":" . StrReplace(Def.Options, "C2") . ":" . Def.Trigger, v_OwnEndChar := M.EndChar, v_InputString := M.Typed . M.EndChar, v_Written := ""
	F_DestroyTriggerstringTips(ini_TTCn)
	Switch Def.Fun, false
	{
		Case "MSI", "MCL":
			F_HMenu_Output(Def.Hotstring, Oflag, Def.Fun, v_OwnHotkey)
			return {Pending: true}
		Case "P":
			SetTimer(F_PictureShow.Bind(Def.Hotstring, Oflag, Def.Fun, v_OwnHotkey), -1)	;it waits for the user, and the manager must not wait
			return {Back: 0, Text: "", Known: false}
		Case "R":
			SetTimer(F_RunApplication.Bind(Def.Hotstring, Oflag, Def.Fun, v_OwnHotkey), -1)
			return {Back: 0, Text: "", Known: false}
		Default:
			F_SimpleOutput(Def.Hotstring, Oflag, Def.Fun, v_OwnHotkey)
	}
	if (Tail != "")
		F_Send("{Raw}" . Tail)
	Out := T_Layer.Render(v_Written, Def.Fun)
	if (IsRWin)	;EndChar was erased by F_RWinEndChar
		Out.Known := false
	if (Out.Known and EndChar = "" and Tail = "")
		F_TellShiftFunctions(Out.Text, M.Typed . M.EndChar)
	return Out
}

F_TellShiftFunctions(Text, Typed := "")	;Text: written by a hotstring. Its last character is on the screen now, so Shift has to change this one into a diacritic, not the one which was typed
{
	global	c_ShiftFunctions
	static	Message := DllCall("RegisterWindowMessage", "Str", "ShiftFunctions_LastCharacter", "UInt")	;the same name in ShiftFunctions, version 2.1.1 or later
	local	Script := Text = "" ? "" : F_FindShiftFunctions()
	if (Script)
		DllCall("PostMessage", "Ptr", Script.Hwnd, "UInt", Message, "Ptr", Ord(SubStr(Text, -1)), "Ptr", Typed = "" ? 0 : Ord(SubStr(Typed, -1)))
}

F_EndWriting()	;keys pressed during the replacement come now, one after another
{
	global	ini_UseManager, o_Layers, o_Client
	if (ini_UseManager) and (!o_Layers.IsWaiting())
		o_Client.End()
}

F_MenuWritten(Text, SendFun)	;position of the menu was chosen and written
{
	global	;assume-global mode of operation
	local	Out := ""
	F_CountMenuUse(v_UndoHotstring)
	if (!ini_UseManager) or (!o_Layers.IsWaiting())
	{
		F_EndWriting()
		return
	}
	if (o_Layers.Waiting.Tail != "")
		F_Send("{Raw}" . o_Layers.Waiting.Tail)
	Out := T_Layer.Render(Text, SendFun)
	if (Out.Known and o_Layers.Waiting.EndChar = "" and o_Layers.Waiting.Tail = "")
		F_TellShiftFunctions(Out.Text)
	o_Layers.MenuWritten(Out.Text, Out.Known)
	F_EndWriting()
}

F_MenuCancelled(Text)
{
	global	ini_UseManager, o_Layers
	if (ini_UseManager)
		o_Layers.MenuCancelled(Text), F_EndWriting()
}

F_BeginOutput()	;what is sent by the application must not be read again
{
	global	ini_UseManager, o_Client, v_InputH
	if (ini_UseManager)
		o_Client.Begin()	;until F_EndWriting
	else
		v_InputH.Stop()
}

F_EndOutput()
{
	global	ini_UseManager, v_InputH
	if (!ini_UseManager)
	{
		v_InputH.Start()
	}
}

F_OutputLevel()	;SendLevel of special functions S1, S2: next layers are informed directly, so it is not necessary to send them the text
{
	global	ini_UseManager, ini_SendLevel
	return ini_UseManager ? 0 : ini_SendLevel
}

F_InputLevel()	;MinSendLevel: with InputHookManager always 1, the setting from the menu is not used (and cannot be chosen) then
{
	global	ini_UseManager, ini_MinSendLevel
	return ini_UseManager ? 1 : ini_MinSendLevel
}

F_ForgetText()	;mouse click, change of the window, arrows...
{
	global	;assume-global mode of operation
	if (ini_UseManager) and (!o_Layers.IsWaiting())
		o_Layers.Reset(), v_InputString := "", v_Qinput := ""
}

F_ResetRecognition()
{
	global	ini_UseManager, o_Layers
	Hotstring("Reset")
	if (ini_UseManager)
		o_Layers.Reset()
}

F_RebuildLayers()	;after a library was assigned to another layer
{
	global	;assume-global mode of operation
	local	Item := "", key := 0, value := ""
	if (!ini_UseManager)
		return
	for Item in o_Layers.List
		Item.Clear()
	for key, value in a_EnableDisable
		if (value = "En")
			F_ModifyHDef(a_Triggerstring[key], a_Options[key], a_Hotstring[key], a_OutputFunction[key], true, a_Library[key])
	o_Layers.Reset()
}
; - - - - - - - - - - - - - - menu Configuration, Use InputHookManager and layers - - - - - - - - - - - - - -
F_ToggleManager()
{
	global	;assume-global mode of operation
	V1_MsgBox("36", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["question"], (ini_UseManager ? F_Text("Triggerstrings will be recognized by AutoHotkey, as before. Layers will not be used.") : F_Text("InputHookManager will read the keyboard, and triggerstrings will be recognized in layers. It can be switched off here at any time. Before you use it, exit version 1 of Hotstrings, Hotstrings2 and Hotstrings3.")) . "`n`n" . F_Text("The application has to be reloaded to apply the change.") . "`n" . TransA["(Current configuration will be saved befor reload takes place)."] . "`n`n" . TransA["Do you want to reload application now?"])
	if (V1_MsgResult = "Yes")
	{
		V1_IniWrite(ini_UseManager ? 0 : 1, ini_HADConfig, "Layers", "UseInputHookManager")
		F_SaveGUIPos()
		ini_GuiReload := true
		V1_IniWrite(ini_GuiReload, ini_HADConfig, "GraphicalUserInterface", "GuiReload")
		Reload()
	}
}
