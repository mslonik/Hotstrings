; Shortcuts which can be changed by the user: menu Configuration, Shortcut (hotkey) definitions. Each of them is described only here.
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShortcutList()	;name of the setting in Config.ini without HK_ -> text in the menu, default shortcut, text of the information
{
	static	List := Map("Main", {Text: "Call Graphical User Interface", Default: c_dHK_CallGUI, Info: "F_HK_CallGUIInfo"}
		, "IntoEdit", {Text: "Copy clipboard content into `"Enter hotstring`"", Default: c_dHK_CopyClip, Info: "F_HK_ClipCopyInfo"}
		, "UndoLH", {Text: "Undo the last hotstring", Default: c_dHK_UndoLH, Info: "F_HK_UndoInfo"}
		, "TriggerDef", {Text: "Key to trigger definition", Default: c_dHK_TriggerDef, Info: "F_HK_TriggerDefInfo"})
	return List
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShortcutLabel(Which)	;item of the menu
{
	global	;assume-global mode of operation
	return TransA[F_ShortcutList()[Which].Text] . "`t" . F_ParseHotkey(ini_HK_%Which%, "space")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShortcutMenu()
{
	local	Which := ""
	for Which in ["Main", "IntoEdit", "UndoLH", "TriggerDef"]
		V1_Menu("Submenu1Shortcuts", "Add", F_ShortcutLabel(Which), "F_GuiShortDef")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShortcutOf(ItemName)	;item of the menu -> name of the setting
{
	global	TransA
	local	Which := "", Item := ""
	for Which, Item in F_ShortcutList()
		if (InStr(ItemName, TransA[Item.Text]))
			return Which
	return ""
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadTriggerKey()
{
	global	;assume-global mode of operation
	ini_HK_TriggerDef := V1_IniRead(ini_HADConfig, "Configuration", "HK_TriggerDef", A_Space)
	if (ini_HK_TriggerDef = "")	;up to version 4.1.0 it was only possible to switch the right Windows key on or off
	{
		ini_HK_TriggerDef := ini_RWin_EndChar ? "~RWin" : "none"
		V1_IniWrite(ini_HK_TriggerDef, ini_HADConfig, "Configuration", "HK_TriggerDef")
	}
	ini_RWin_EndChar := ini_HK_TriggerDef != "none"
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_IsTriggerKey(Vk)	;e.g. Insert is the key which triggers a definition: then it does nothing else, so the cursor is not moved
{
	global	ini_HK_TriggerDef
	return ini_HK_TriggerDef != "none" and !InStr(ini_HK_TriggerDef, "~") and GetKeyVK(RegExReplace(ini_HK_TriggerDef, "^[#!+<>]+(?=.)")) = Vk
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SwitchShortcut(Which, Key, IsOn)
{
	global	HS3GuiHwnd, HS4GuiHwnd
	local	State := IsOn ? "On" : "Off", Hwnd := 0
	Switch Which, false
	{
		Case "Main":
			V1_HotkeyIf(V1_NotSilent)
			V1_Hotkey(Key, "F_GUIInit", State)
			V1_HotkeyIf()	;the next ones work in all windows
		Case "IntoEdit":
			for Hwnd in [HS3GuiHwnd, HS4GuiHwnd]
			{
				V1_Hotkey("IfWinExist", "ahk_id" . Hwnd)
				V1_Hotkey(Key, "F_PasteFromClipboard", State)
			}
			V1_Hotkey("IfWinExist")
		Case "UndoLH":		V1_Hotkey(Key, "F_Undo", State)
		Case "TriggerDef":	V1_Hotkey(Key, "F_ProcessRWin", State)
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_UseShortcut(Which, New)
{
	global	;assume-global mode of operation
	local	Old := ini_HK_%Which%, Label := F_ShortcutLabel(Which)
	if (Old != "none")
		F_SwitchShortcut(Which, Old, false)
	if (New != "none")
		F_SwitchShortcut(Which, New, true)
	ini_HK_%Which% := New
	V1_IniWrite(New, ini_HADConfig, "Configuration", "HK_" . Which)
	if (Which = "TriggerDef")
	{
		ini_RWin_EndChar := New != "none"
		V1_IniWrite(ini_RWin_EndChar, ini_HADConfig, "Configuration", "RWin_EndChar")	;for older versions
	}
	if (F_ShortcutLabel(Which) != Label)
		V1_Menu("Submenu1Shortcuts", "Rename", Label, F_ShortcutLabel(Which))
	if (Which = "Main")
		F_ChangeMainWindowTitle()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShortcutEvents()	;only one key can be used: a new choice cancels the previous one
{
	global	;assume-global mode of operation
	local	Box := 0
	GuiCtrlFromHwnd(IdShortDefH1).OnEvent("Change", (*) => F_ShortcutChosen(IdShortDefH1))
	for Box in [IdShortDefCB3, IdShortDefCB4, IdShortDefCB5, IdShortDefCB6]
		GuiCtrlFromHwnd(Box).OnEvent("Click", (Ctrl, *) => F_ShortcutChosen(Ctrl.Hwnd))
	for Box in [IdShortDefCB1, IdShortDefCB7, IdShortDefCB8]
		GuiCtrlFromHwnd(Box).OnEvent("Click", (Ctrl, *) => F_WinModifierChosen(Ctrl.Hwnd))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_WinModifierChosen(Hwnd)	;any Windows key, only the left one or only the right one: a new choice cancels the previous one
{
	global	;assume-global mode of operation
	local	Box := 0
	if (V1_GuiControlGet("", Hwnd))
		for Box in [IdShortDefCB1, IdShortDefCB7, IdShortDefCB8]
			if (Box != Hwnd)
				V1_GuiControl("", Box, "0")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShortcutChosen(Hwnd)	;the field for hotkeys or one of the boxes
{
	global	;assume-global mode of operation
	local	Box := 0
	if (V1_GuiControlGet("", Hwnd) = "") or (V1_GuiControlGet("", Hwnd) = "0")	;it was cleared
		return
	for Box in [IdShortDefCB3, IdShortDefCB4, IdShortDefCB5, IdShortDefCB6]
		if (Box != Hwnd)
			V1_GuiControl("", Box, "0")
	if (Hwnd != IdShortDefH1)
		V1_GuiControl("", IdShortDefH1, "")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ReadShortcut(Which)	;from the window. "none" = nothing was entered, "" = it cannot be used, the user already knows why
{
	global	;assume-global mode of operation
	local	Key := V1_GuiControlGet("", IdShortDefH1), Boxes := [], Name := "", Hwnd := 0, Other := "", New := ""

	for Name, Hwnd in Map("CapsLock", IdShortDefCB4, "NumLock", IdShortDefCB5, "RWin", IdShortDefCB6, "ScrollLock", IdShortDefCB3)
		if (V1_GuiControlGet("", Hwnd))
			Boxes.Push(Name)
	if (Key != "") and (Boxes.Length)
		return F_ShortcutProblem(TransA["Sorry, it's not allowed to use ordinary hotkey combined with Caps Lock or Scroll Lock or Num Lock."])
	if (Boxes.Length > 1)
		return F_ShortcutProblem(TransA["Sorry, it's not allowed to use combination of Caps Lock, Scroll Lock and Num Lock for the same purpose."])
	if (Boxes.Length)
		Key := Boxes[1]
	if (Key = "")
		return "none"
	if (Which = "TriggerDef") and (InStr(Key, "^"))
		return F_ShortcutProblem(F_Text("Ctrl cannot be used here, because the typed text is forgotten when Ctrl is pressed."))
	New := Key = "RWin" ? "~RWin" : (V1_GuiControlGet("", IdShortDefCB2) ? "~" : "") . (V1_GuiControlGet("", IdShortDefCB1) ? "#" : V1_GuiControlGet("", IdShortDefCB7) ? "<#" : V1_GuiControlGet("", IdShortDefCB8) ? ">#" : "") . Key	;the right Windows key still opens the menu Start
	for Other in F_ShortcutList()
		if (Other != Which) and (F_SameShortcut(ini_HK_%Other%, New))
			return F_ShortcutProblem(F_Text("This shortcut is already used:") . A_Space . TransA[F_ShortcutList()[Other].Text] . ".")
	return New
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SameShortcut(A, B)	;would both react to the same keys? Order of modifiers does not matter; # is any Windows key, so it includes <# and >#
{
	local	Parts := [], Key := "", M := ""
	for Key in [A, B]
		RegExMatch(StrReplace(Key, "~"), "^([<>#^!+]*)(.+)$", &M), Parts.Push({Key: M[2], Side: InStr(M[1], "<") ? "<" : InStr(M[1], ">") ? ">" : "", Mod: (InStr(M[1], "#") ? "#" : "") . (InStr(M[1], "^") ? "^" : "") . (InStr(M[1], "!") ? "!" : "") . (InStr(M[1], "+") ? "+" : "")})
	return Parts[1].Key = Parts[2].Key and Parts[1].Mod = Parts[2].Mod and (Parts[1].Side = Parts[2].Side or Parts[1].Side = "" or Parts[2].Side = "")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShortcutProblem(Text)
{
	global	TransA
	V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], Text . "`n`n" . TransA["Please try again."])
	return ""
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShortDefB1_SaveHotkey()	;button Apply new hotkey
{
	global	V1_A_ThisMenuItem
	local	Which := F_ShortcutOf(V1_A_ThisMenuItem), New := F_ReadShortcut(Which)
	if (New = "")	;another one may be chosen
		return
	F_UseShortcut(Which, New)
	ShortDefGuiEscape()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShortDefB2_RestoreHotkey()	;button Restore default hotkey
{
	global	V1_A_ThisMenuItem
	local	Which := F_ShortcutOf(V1_A_ThisMenuItem)
	F_UseShortcut(Which, F_ShortcutList()[Which].Default)
	ShortDefGuiEscape()
}
