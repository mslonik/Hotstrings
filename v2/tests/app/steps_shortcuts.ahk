;Window Shortcut (hotkey) definition: four shortcuts, two boxes for Windows keys
SetControlDelay(-1), Step("main window", F_GUIInit)
; - - - - - - - - - - - - - - Shortcut (hotkey) definition - - - - - - - - - - - - - -
Names := Map("Main", "Call Graphical User Interface", "IntoEdit", "Copy the content of the clipboard into `"Enter hotstring`"", "UndoLH", "Undo the last hotstring", "TriggerDef", "Key to trigger definition")
OpenWindow(Which) => (V1_SetVar("V1_A_ThisMenuItem", Names[Which] "`t" F_ParseHotkey(ini_HK_%Which%, "space")), V1_SetVar("V1_A_Gui", "HS3"), F_GuiShortDef(V1_A_ThisMenuItem), T_Settle())
Named(Hwnd, Text)	;control with this text
{
	local c
	for c in WinGetControlsHwnd(Hwnd)
		if (ControlGetText(c) == Text and IsShown(c))
			return c
	return 0
}
;Words of the user of 2027-01-02: "delete Windows key modifier", "Left Windows key modifier -> Left Win key modifier", "remove from the bottom row Right Windows Key"
c_Left := "Left Win key modifier", c_Right := "Right Win key modifier"
Layout(Which, Font, Size)
{
	global
	local What := Which ", " Font " " Size, Text, Field, c
	OpenWindow(Which), WinMove(300, 100, , , ShortDefHwnd), Sleep(50)
	for Text in [c_Left, c_Right]
		Expect(Named(ShortDefHwnd, Text) > 0, 1, What ": " Text)
	for Text in ["Windows key modifier", "Left Windows key modifier", "Right Windows key modifier", "Right Windows Key", "Right Win key"]
		Expect((c := Named(ShortDefHwnd, Text)) and WinGetClass(c) = "Button" ? 1 : 0, 0, What ": removed box: " Text)
	Overlaps(ShortDefHwnd, What, 0), Inside(ShortDefHwnd, What), Field := Box(IdShortDefH1), Expect(Field.L, Box(Named(ShortDefHwnd, c_Left)).L, What ": the field begins at the left edge"), Expect(Box(IdShortDefB1).T > Field.B, 1, What ": buttons")
	AllSigns(ShortDefHwnd, 3, What)
	ShortDefGuiEscape()
}
IsOn(Text) => SendMessage(0xF0, 0, 0, Named(ShortDefHwnd, Text))	;BM_GETCHECK
Tick(Left, Right)	;the user clicks the boxes until they are as they should be
{
	if (IsOn(c_Left) != Left)
		Press(Named(ShortDefHwnd, c_Left))
	if (IsOn(c_Right) != Right)
		Press(Named(ShortDefHwnd, c_Right))
	Expect(IsOn(c_Left) IsOn(c_Right), Left Right, "boxes do not change each other")
}
Modifier(Which, Left, Right, Sign, Shown)	;chosen by the user, saved, active, displayed again, back to the default one
{
	global
	local Default := ini_HK_%Which%, Key := Sign "+F8"
	OpenWindow(Which), V1_GuiControl("", IdShortDefCB2, 0), V1_GuiControl("", IdShortDefH1, "+F8"), F_ShortcutChosen(IdShortDefH1), Tick(Left, Right)
	Press(IdShortDefB1), Expect(ini_HK_%Which%, Key), Expect(Saved("Configuration", "HK_" Which), Key), Expect(T_Keys.Get(Key, 0), 1, "the new one is active"), Expect(F_HotkeyName(Key), Shown)
	Expect(Item(T_V1.Menus["Submenu1Shortcuts"].Handle, Names[Which] "`t" StrReplace(Shown, " + ", "+")) != 0, 1, "menu"), OpenWindow(Which), Expect(IsOn(c_Left) IsOn(c_Right), Left Right, "displayed again"), Expect(V1_GuiControlGet("", IdShortDefH1), "+F8", "the field"), Expect(InStr(ControlGetText(IdShortDefT3), StrReplace(Shown, " + ", "+")) > 0, 1, "present shortcut: " ControlGetText(IdShortDefT3))
	Press(IdShortDefB1), Expect(ini_HK_%Which%, Key, "Apply without a change"), F_UseShortcut(Which, Default), Expect(T_Keys[Key], 0, "not active any more")
}
for T_Which in ["Main", "IntoEdit", "UndoLH", "TriggerDef"]
	for T_Mod in [[1, 1, "#", "Win + Shift + F8"], [1, 0, "<#", "Left Win + Shift + F8"], [0, 1, ">#", "Right Win + Shift + F8"], [0, 0, "", "Shift + F8"]]
		Step("shortcut: " T_Which ", " T_Mod[4], Modifier.Bind(T_Which, T_Mod*))
Defaults()	;what the user sees after opening: second picture of the user, Win + Ctrl + H
{
	global
	local Which, Expected
	for Which, Expected in Map("Main", "11", "IntoEdit", "11", "UndoLH", "11")
		OpenWindow(Which), Expect(IsOn(c_Left) IsOn(c_Right), Expected, Which ": any Windows key"), Press(IdShortDefB1), Expect(ini_HK_%Which%, StrReplace(F_ShortcutList()[Which].Default, "^#", "#^"), Which ": Apply changes nothing"), F_UseShortcut(Which, F_ShortcutList()[Which].Default)
}
Step("shortcut: default ones", Defaults)
AloneKey(Key, Left, Right, Shown)	;first picture of the user: the right Windows key alone triggers a definition
{
	F_UseShortcut("TriggerDef", "none"), OpenWindow("TriggerDef"), Expect(IsOn(c_Left) IsOn(c_Right), "00"), Tick(Left, Right), Press(IdShortDefB1), Expect(ini_HK_TriggerDef, Key), Expect(T_Keys.Get(StrReplace(Key, "~"), 0), 1, "active"), Expect(ini_RWin_EndChar, 1)
	OpenWindow("TriggerDef"), Expect(IsOn(c_Left) IsOn(c_Right), Left Right, "displayed again"), Expect(V1_GuiControlGet("", IdShortDefH1), "", "the field is empty"), Expect(V1_GuiControlGet("", IdShortDefCB2), 0), Expect(ControlGetText(IdShortDefT3), Shown), Press(IdShortDefB1), Expect(ini_HK_TriggerDef, Key, "Apply without a change")
	OpenWindow("TriggerDef"), Tick(0, 0), Press(IdShortDefB1), Expect(ini_HK_TriggerDef, "none", "switched off")
}
Step("trigger key: right Windows key alone", () => AloneKey("~RWin", 0, 1, "Right Win key")), Step("trigger key: left Windows key alone", () => AloneKey("~LWin", 1, 0, "Left Win key"))
Refused()
{
	global
	local Old := ini_HK_Main
	OpenWindow("TriggerDef"), Tick(1, 1), Told("only one of them", () => Press(IdShortDefB1)), Expect(IsShown(ShortDefHwnd), 1, "it can be corrected"), Expect(ini_HK_TriggerDef, "none"), ShortDefGuiEscape()
	OpenWindow("Main"), V1_GuiControl("", IdShortDefH1, ""), Tick(0, 1), Told("another key", () => Press(IdShortDefB1)), Expect(ini_HK_Main, Old, "Win alone is not enough here"), Expect(IsShown(ShortDefHwnd), 1), ShortDefGuiEscape()
	OpenWindow("TriggerDef"), V1_GuiControl("", IdShortDefH1, "F8"), F_ShortcutChosen(IdShortDefH1), Press(IdShortDefCB3), Expect(V1_GuiControlGet("", IdShortDefH1), "", "Scroll Lock cancels the field"), Press(IdShortDefCB4), Expect(V1_GuiControlGet("", IdShortDefCB3), 0, "Caps Lock cancels Scroll Lock"), ShortDefGuiEscape()
}
Step("shortcut: impossible combinations", Refused)
Conflicts()	;the same key for two functions
{
	global
	local Old := ini_HK_UndoLH, Pair
	for Pair in [["#z", "<#z", 1], ["#z", ">#z", 1], ["<#z", "#z", 1], ["<#z", ">#z", 0], ["~<#z", "<#z", 1], ["^#c", "#^c", 1], ["~#z", "#z", 1], ["+#F8", "#+F8", 1], ["#z", "+#z", 0], ["z", "x", 0], ["~RWin", "RWin", 1]]
		Expect(F_SameShortcut(Pair[1], Pair[2]) ? 1 : 0, Pair[3], Pair[1] " and " Pair[2])
	F_UseShortcut("UndoLH", "~#z"), OpenWindow("TriggerDef"), V1_GuiControl("", IdShortDefH1, "z"), F_ShortcutChosen(IdShortDefH1), Tick(1, 0), Told("already used", () => Press(IdShortDefB1)), Expect(IsShown(ShortDefHwnd), 1), ShortDefGuiEscape(), F_UseShortcut("UndoLH", Old)
}
Step("shortcut: already used", Conflicts)
for T_Font in [["Consolas", 10], ["Calibri", 10], ["Verdana", 12]]	;at the end: the main window is built again with each font
{
	Step("font " T_Font[1], Build.Bind(T_Font*))
	for T_Which in ["Main", "IntoEdit", "UndoLH", "TriggerDef"]
		Step("shortcut window: " T_Which ", " T_Font[1], Layout.Bind(T_Which, T_Font*))
}
