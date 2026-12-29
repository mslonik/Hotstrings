; Connection of Hotstrings with InputHookManager; sequences Hotstrings1 -> Hotstrings2 -> Hotstrings3 and their menu. Design: docs\InputHookManager.md
; If ini_UseManager = false, triggerstrings are recognized by AutoHotkey as before, and nothing from this file is used except of the menu.
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadSequences()
{
	global	;assume-global mode of operation
	local	i := 0

	ini_UseManager := V1_IniRead(ini_HADConfig, "Sequences", "UseInputHookManager", "0") = "1"
,	o_Sequences := T_Sequences(3), o_Sequences.Writer := F_WriteHotstring, a_SequenceTips := []
,	o_Manager := T_InputHookManager(F_ForgetText), o_Manager.MinSendLevel := ini_MinSendLevel
	for i in [1, 2, 3]
		o_Sequences.List[i].Name := V1_IniRead(ini_HADConfig, "Sequences", "Name" . i, "Hotstrings" . i)
	,	o_Sequences.List[i].On := V1_IniRead(ini_HADConfig, "Sequences", "Active" . i, "1") = "1"
	,	a_SequenceTips.Push(V1_IniRead(ini_HADConfig, "Sequences", "Tips" . i, i = 1 ? "1" : "0") = "1")
	F_ReadSequencesOfLibraries()
	if (ini_UseManager)
		o_Manager.WatchMouse()
}

F_ReadSequencesOfLibraries()
{
	global	o_Store, o_LibrarySequence
	local	Row := []
	o_LibrarySequence := V1_Assoc()
	for Row in o_Store.Layers()
		o_LibrarySequence[Row[1]] := Row[2]
}

F_SequenceOf(Library)	;number of the sequence; name of the library with or without .csv
{
	global	o_LibrarySequence
	local	Number := o_LibrarySequence[RegExReplace(Library, "i)\.csv\b.*$")]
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
	o_Manager.CheckWindow()
	if (!o_Sequences.Type(Char))
		return false
	F_WriteHeldKeys()
	return true
}

F_WriteHotstring(M, Back, EndChar, Tail)	;the same functions as called by AutoHotkey; it erases the triggerstring itself, here it has to be done first
{
	global	;assume-global mode of operation
	local	Def := M.Def, Oflag := Def.Opt.OmitEnd ? true : false, IsRWin := f_EndChar and ini_RWin_EndChar, Out := ""

	Critical("On")
	o_Manager.Hold()	;what is typed from now on is written after the hotstring
	v_OwnHotkey := ":" . StrReplace(Def.Options, "C2") . ":" . Def.Trigger, v_OwnEndChar := M.EndChar, v_InputString := M.Typed . M.EndChar, v_Written := ""
	F_DestroyTriggerstringTips(ini_TTCn)
	Back += T_Sequence.CharCount(o_Manager.CollectVisible())
	o_Manager.WaitForKey()
	if (Back)
		SendInput("{BackSpace " . Back . "}")
	Switch Def.Fun, false
	{
		Case "MSI", "MCL":
			F_HMenu_Output(Def.Hotstring, Oflag, Def.Fun, v_OwnHotkey)
			return {Pending: true}
		Case "P":
			F_PictureShow(Def.Hotstring, Oflag, Def.Fun, v_OwnHotkey)
			return {Back: 0, Text: "", Known: false}
		Case "R":
			F_RunApplication(Def.Hotstring, Oflag, Def.Fun, v_OwnHotkey)
			return {Back: 0, Text: "", Known: false}
		Default:
			F_SimpleOutput(Def.Hotstring, Oflag, Def.Fun, v_OwnHotkey)
	}
	if (Tail != "")
		Send("{Raw}" . Tail)
	Out := T_Sequence.Render(v_Written, Def.Fun)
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

F_WriteHeldKeys()	;keys pressed during the replacement
{
	global	;assume-global mode of operation
	static	IsRunning := false
	local	Text := "", IsLast := false

	if (IsRunning)	;a key which was held back triggered the next hotstring
		return
	IsRunning := true
	loop
	{
		Text := o_Manager.Drain()
		if (Text = "")
			Text := o_Manager.Release(), IsLast := true
		Loop Parse, Text
		{
			if (o_Sequences.IsWaiting())	;menu is displayed: keys 1 to 7 choose its position
			{
				if (InStr("1234567", A_LoopField))
					F_HMenu_Keyboard(o_Sequences.Waiting.Fun, A_LoopField)
				Continue
			}
			Send("{Raw}" . A_LoopField)
			F_OneCharPressed(v_InputH, A_LoopField)
		}
	} until (IsLast)
	IsRunning := false
}

F_MenuWritten(Text, SendFun)	;position of the menu was chosen and written
{
	global	;assume-global mode of operation
	local	Out := ""
	if (!ini_UseManager) or (!o_Sequences.IsWaiting())
		return
	if (o_Sequences.Waiting.Tail != "")
		Send("{Raw}" . o_Sequences.Waiting.Tail)
	Out := T_Sequence.Render(Text, SendFun)
	if (Out.Known and o_Sequences.Waiting.EndChar = "" and o_Sequences.Waiting.Tail = "")
		F_TellShiftFunctions(Out.Text)
	o_Sequences.MenuWritten(Out.Text, Out.Known)
	F_WriteHeldKeys()
}

F_MenuCancelled(Text)
{
	global	ini_UseManager, o_Sequences
	if (ini_UseManager)
		o_Sequences.MenuCancelled(Text)
}

F_BeginOutput()	;what is sent by the application must not be read again
{
	global	ini_UseManager, o_Manager, v_InputH
	if (ini_UseManager)
		o_Manager.Hold()	;texts are sent with SendLevel 0, so InputHook ignores them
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

F_OutputLevel()	;SendLevel of special functions S1, S2: next sequences are informed directly, so it is not necessary to send them the text
{
	global	ini_UseManager, ini_SendLevel
	return ini_UseManager ? 0 : ini_SendLevel
}

F_ForgetText()	;mouse click, change of the window, arrows...
{
	global	;assume-global mode of operation
	if (ini_UseManager) and (!o_Sequences.IsWaiting())
		o_Sequences.Reset(), v_InputString := "", v_Qinput := ""
}

F_ResetRecognition()
{
	global	ini_UseManager, o_Sequences
	Hotstring("Reset")
	if (ini_UseManager)
		o_Sequences.Reset()
}

F_ManagerKeyDown(Key)	;keys which are not characters
{
	global	ini_UseManager, o_Sequences
	if (!ini_UseManager) or (o_Sequences.IsWaiting())
		return
	Switch Key, false
	{
		Case "Backspace":	o_Sequences.Backspace()
		Case "Left", "Right", "Up", "Down", "Home", "End", "PgUp", "PgDn", "Delete", "Insert", "Escape":	F_ForgetText()
	}
}

F_RebuildSequences()	;after a library was assigned to another sequence
{
	global	;assume-global mode of operation
	local	Item := "", key := 0, value := ""
	if (!ini_UseManager)
		return
	for Item in o_Sequences.List
		Item.Clear()
	for key, value in a_EnableDisable
		if (value = "En")
			F_ModifyHDef(a_Triggerstring[key], a_Options[key], a_Hotstring[key], a_OutputFunction[key], true, a_Library[key])
	o_Sequences.Reset()
}
; - - - - - - - - - - - - - - menu Configuration, Sequences - - - - - - - - - - - - - -
F_RefreshSequences()
{
	global	;assume-global mode of operation
	local	i := 0, key := "", value := "", Name := "", Sequence := ""

	V1_Menu("SequencesSubmenu", "Delete")	;only its content
	V1_Menu("SequencesSubmenu", "Add", F_Text("Use InputHookManager"), "F_ToggleManager")
	if (ini_UseManager)
		V1_Menu("SequencesSubmenu", "Check", F_Text("Use InputHookManager"))
	V1_Menu("SequencesSubmenu", "Add")	;line separator
	for i, Sequence in o_Sequences.List
	{
		Name := "Sequence" . i
		V1_Menu(Name, "Delete")
		V1_Menu(Name, "Add", F_Text("Active"), "F_ToggleSequence")
		V1_Menu(Name, Sequence.On ? "Check" : "UnCheck", F_Text("Active"))
		V1_Menu(Name, "Add", TransA["Triggerstring tips"], "F_ToggleSequenceTips")
		V1_Menu(Name, a_SequenceTips[i] ? "Check" : "UnCheck", TransA["Triggerstring tips"])
		V1_Menu(Name, "Add")
		for key, value in ini_LoadLib
		{
			V1_Menu(Name, "Add", key, "F_LibraryToSequence")
			if (F_SequenceOf(key) = i)
				V1_Menu(Name, "Check", key)
		}
		V1_Menu("SequencesSubmenu", "Add", i . ". " . Sequence.Name, ":" . Name)
		if (!ini_UseManager)
			V1_Menu("SequencesSubmenu", "Disable", i . ". " . Sequence.Name)
	}
}

F_ToggleManager()
{
	global	;assume-global mode of operation
	V1_MsgBox("36", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["question"], (ini_UseManager ? F_Text("Triggerstrings will be recognized by AutoHotkey, as before. Sequences will not be used.") : F_Text("InputHookManager will recognize triggerstrings in sequences. This function is being tested, and it can be switched off here at any time. Before you use it, exit version 1 of Hotstrings, Hotstrings2 and Hotstrings3.")) . "`n`n" . F_Text("The application has to be reloaded to apply the change.") . "`n" . TransA["(Current configuration will be saved befor reload takes place)."] . "`n`n" . TransA["Do you want to reload application now?"])
	if (V1_MsgResult = "Yes")
	{
		V1_IniWrite(ini_UseManager ? 0 : 1, ini_HADConfig, "Sequences", "UseInputHookManager")
		F_SaveGUIPos()
		ini_GuiReload := true
		V1_IniWrite(ini_GuiReload, ini_HADConfig, "GraphicalUserInterface", "GuiReload")
		Reload()
	}
}

F_ToggleSequence()	;V1_A_ThisMenu = "Sequence1", "Sequence2", "Sequence3"
{
	global	;assume-global mode of operation
	local	i := Integer(SubStr(V1_A_ThisMenu, -1))
	o_Sequences.List[i].On := !o_Sequences.List[i].On
	V1_IniWrite(o_Sequences.List[i].On ? 1 : 0, ini_HADConfig, "Sequences", "Active" . i)
	V1_Menu(V1_A_ThisMenu, o_Sequences.List[i].On ? "Check" : "UnCheck", F_Text("Active"))
	F_RefreshTips()
}

F_ToggleSequenceTips()
{
	global	;assume-global mode of operation
	local	i := Integer(SubStr(V1_A_ThisMenu, -1))
	a_SequenceTips[i] := !a_SequenceTips[i]
	V1_IniWrite(a_SequenceTips[i] ? 1 : 0, ini_HADConfig, "Sequences", "Tips" . i)
	V1_Menu(V1_A_ThisMenu, a_SequenceTips[i] ? "Check" : "UnCheck", TransA["Triggerstring tips"])
	F_RefreshTips()
}

F_LibraryToSequence()
{
	global	;assume-global mode of operation
	local	i := Integer(SubStr(V1_A_ThisMenu, -1)), Library := V1_A_ThisMenuItem
	if (F_SequenceOf(Library) = i)	;to remove it from here, it has to be chosen in the menu of another sequence
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], F_Text("This library already belongs to this sequence. To move it, choose it in the menu of another sequence."))
		return
	}
	o_Store.SetLayer(SubStr(Library, 1, -4), i)
	F_ReadSequencesOfLibraries(), F_RebuildSequences(), F_RefreshSequences(), F_RefreshTips()
	F_Confirm(Format(F_Text("The library {1} now belongs to the sequence {2}."), Library, o_Sequences.List[i].Name), , , , , true)
}
