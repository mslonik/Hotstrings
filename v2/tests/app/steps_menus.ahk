;Words of the user of 2027-01-01: 'enable' and 'disable' with ticks in menus; SendLevel under the manager; ⓘ: the first click displays the description, the next one hides it; window Shortcut (hotkey) definition; version 4.1.1
SetControlDelay(-1), Step("main window", F_GUIInit)
Item(MenuHandle, Text)	;{Pos, Sub, Ticked, Grey} of a position, 0 if there is none
{
	local Name := Buffer(1024), State
	loop DllCall("GetMenuItemCount", "Ptr", MenuHandle)
	{
		DllCall("GetMenuStringW", "Ptr", MenuHandle, "UInt", A_Index - 1, "Ptr", Name, "Int", 500, "UInt", 0x400)
		if (StrGet(Name, "UTF-16") == Text)
			return (State := DllCall("GetMenuState", "Ptr", MenuHandle, "UInt", A_Index - 1, "UInt", 0x400, "UInt"), {Pos: A_Index, Sub: DllCall("GetSubMenu", "Ptr", MenuHandle, "Int", A_Index - 1, "Ptr"), Ticked: State & 8 ? 1 : 0, Grey: State & 3 ? 1 : 0, Id: DllCall("GetMenuItemID", "Ptr", MenuHandle, "Int", A_Index - 1, "UInt")})
	}
	return 0
}
Ticks(Name, Text)	;"parent enable disable", e.g. "1 1 0"
{
	local P := Item(T_V1.Menus[Name].Handle, Text), E, D
	if (!P or !P.Sub)
		return P ? "no submenu" : "no position"
	E := Item(P.Sub, "enable"), D := Item(P.Sub, "disable")
	return E and D ? P.Ticked " " E.Ticked " " D.Ticked : "no enable or disable"
}
Pick(Name, Text, Option) => (SendMessage(0x111, Item(Item(T_V1.Menus[Name].Handle, Text).Sub, Option).Id, 0, HS3GuiHwnd), T_Settle())	;as a click of the user
EnableDisable(Name, Text, IsOn, Other := "")	;IsOn: the state in the program itself. Other: the same switched in another way, e.g. F10
{
	global
	local n
	Expect(Ticks(Name, Text), IsOn() ? "1 1 0" : "0 0 1", "after start")
	if (!IsOn())
		Pick(Name, Text, "enable")
	loop 2
	{
		Pick(Name, Text, "disable"), Expect(IsOn() ? 1 : 0, 0, "disable"), Expect(Ticks(Name, Text), "0 0 1", "disable"), T_Messages := ""
		Pick(Name, Text, "disable"), Expect(IsOn() ? 1 : 0, 0, "disable once more"), Expect(Ticks(Name, Text), "0 0 1", "disable once more"), Expect(T_Messages, "", "it was already disabled")
		Pick(Name, Text, "enable"), Expect(IsOn() ? 1 : 0, 1, "enable"), Expect(Ticks(Name, Text), "1 1 0", "enable"), T_Messages := ""
		Pick(Name, Text, "enable"), Expect(IsOn() ? 1 : 0, 1, "enable once more"), Expect(Ticks(Name, Text), "1 1 0", "enable once more"), Expect(T_Messages, "", "it was already enabled")
	}
	if (Other)
		Other(), Expect(Ticks(Name, Text), "0 0 1", "switched off in another way"), Other(), Expect(Ticks(Name, Text), "1 1 0", "switched on in another way")
}
Step("menu: Hotstrings active", () => EnableDisable("AppSubmenu", "Hotstrings active`tF10", () => !f_HotstringsSuspended, () => F_SuspendTipsAndHotkeys("F10")))
Step("menu: Triggerstring tips active", () => EnableDisable("AppSubmenu", "Triggerstring tips active`tF11", () => ini_TTTtEn, () => F_SuspendAllTips("F11", true)))
Step("menu: Log triggered hotstrings", () => EnableDisable("AppSubmenu", "Log triggered hotstrings", () => ini_THLog))
Manager()	;it works only after the application was reloaded
{
	global
	local Text := "Use InputHookManager and layers"
	Expect(Ticks("Configuration", Text), ini_UseManager ? "1 1 0" : "0 0 1"), T_Messages := "", Pick("Configuration", Text, ini_UseManager ? "enable" : "disable"), Expect(T_Messages, "", "nothing has to be changed")
	T_Answer := "No", Pick("Configuration", Text, ini_UseManager ? "disable" : "enable"), T_Answer := "Yes", Expect(InStr(T_Messages, "has to be reloaded") > 0, 1, "question: " T_Messages), Expect(V1_IniRead(ini_HADConfig, "Layers", "UseInputHookManager", 0), ini_UseManager ? 1 : 0, "answer No"), Expect(Ticks("Configuration", Text), ini_UseManager ? "1 1 0" : "0 0 1", "answer No")
	Pick("Configuration", Text, ini_UseManager ? "disable" : "enable"), Expect(Saved("Layers", "UseInputHookManager"), ini_UseManager ? 0 : 1, "answer Yes"), V1_IniWrite(ini_UseManager ? 1 : 0, ini_HADConfig, "Layers", "UseInputHookManager")
}
Step("menu: Use InputHookManager and layers", Manager)
Levels()	;"the same menu section ... but below", "grayed out" if InputHookManager is used
{
	global
	local M := T_V1.Menus["Configuration"].Handle, a := Item(M, "Use InputHookManager and layers").Pos, Text
	Expect(Item(M, "Layers configuration").Pos, a + 1), Expect(Item(M, "Output (SendLevel) value").Pos, a + 2), Expect(Item(M, "Input (MinSendLevel) value").Pos, a + 3)
	for Text in ["Output (SendLevel) value", "Input (MinSendLevel) value"]
		Expect(Item(M, Text).Grey, ini_UseManager ? 1 : 0, Text)
	Expect(Item(M, "Layers configuration").Grey, ini_UseManager ? 0 : 1)
}
Step("menu: SendLevel and MinSendLevel", Levels)
AboutVersion()
{
	F_GuiAbout(), Expect(InStr(WinGetText(MyAboutGuiHwnd), "4.3.0") > 0, 1, WinGetText(MyAboutGuiHwnd)), MyAboutGuiClose()
}
Step("About: version 4.3.0", AboutVersion)
Convert()	;'Bring back Convert to executable (.exe) in the menu of Hotstrings'. The conversion itself: Test_ConvertToExe.ahk
{
	global
	local M := T_V1.Menus["AppSubmenu"].Handle, P := Item(M, "Convert to executable (.exe)"), Old := T_ConvertToExe.GetOwnPropDesc("Convert"), Exe := ""
	Expect(P != 0, 1, "position of the menu"), Expect(P.Grey, 0), T_ConvertToExe.DefineProp("Convert", {Call: (This, Script, File, *) => (Exe := File, "")}), T_Messages := ""
	SendMessage(0x111, P.Id, 0, HS3GuiHwnd), T_Settle(), Expect(Exe, A_ScriptDir "\HotstringsV2.exe"), Expect(InStr(T_Messages, "Do you want to continue?") > 0 and InStr(T_Messages, "has been created") > 0, 1, T_Messages)
	T_Answer := "No", Exe := "", SendMessage(0x111, P.Id, 0, HS3GuiHwnd), T_Settle(), T_Answer := "Yes", Expect(Exe, "", "answer No"), T_ConvertToExe.DefineProp("Convert", Old)
}
Step("menu: Convert to executable (.exe)", Convert)
; - - - - - - - - - - - - - - ⓘ - - - - - - - - - - - - - -
Tip()	;visible tooltips of this program: number|text
{
	local h, n := 0, Text := ""
	for h in WinGetList("ahk_class tooltips_class32 ahk_pid " DllCall("GetCurrentProcessId"))
		if (IsShown(h))
			n++, Text .= WinGetTitle(h) WinGetText(h)
	return n "|" Text
}
TipWindow() => WinExist("ahk_class tooltips_class32 ahk_pid " DllCall("GetCurrentProcessId"))
Click(Sign, IsSecond := false) => (PostMessage(IsSecond ? 0x203 : 0x201, 1, 3 | 3 << 16, Sign), PostMessage(0x202, 0, 3 | 3 << 16, Sign), T_Settle())	;the second click of a quick pair is another message for a program
Signs(Hwnd)
{
	local c, Out := []
	for c in WinGetControlsHwnd(Hwnd)
		if (WinGetClass(c) = "Static" and IsShown(c) and Trim(ControlGetText(c)) = "ⓘ")
			Out.Push(c)
	return Out
}
AllSigns(Hwnd, Number, What)
{
	local List := Signs(Hwnd), i, Sign, Text, Previous := "", T, B, L, Top, R, Bottom, c, Texts := Map()
	WinMove(300, 100, , , Hwnd), Sleep(60), MonitorGetWorkArea(MonitorGetPrimary(), &L, &Top, &R, &Bottom), Expect(List.Length, Number, What ": number of signs")
	for i, Sign in List
	{
		c := What ", sign " i
		Click(Sign), Text := Tip(), Expect(SubStr(Text, 1, 2), "1|", c ": first click"), Expect(StrLen(Text) > 12, 1, c ": [" Text "]"), Texts[Text] := 1
		T := Box(TipWindow()), B := Box(Sign), Expect(T.L < B.R and T.R > B.L and T.T < B.B and T.B > B.T, 0, c ": the sign is covered, it could not be clicked again"), Expect(T.L >= L and T.T >= Top and T.R <= R and T.B <= Bottom, 1, c ": outside of the screen " T.L "," T.T " - " T.R "," T.B)
		Click(Sign), Expect(Tip(), "0|", c ": second click")
		Click(Sign), Expect(Tip(), Text, c ": third click"), Click(Sign, true), Expect(Tip(), "0|", c ": two quick clicks")
		if (Previous)
			Click(Previous), Click(Sign), Expect(Tip(), Text, c ": after another sign"), Click(Sign), Expect(Tip(), "0|", c ": and again")
		Previous := Sign
	}
	return List.Length " signs, " Texts.Count " texts"
}
Gone(What)	;tip disappears together with its window
{
	local End := A_TickCount + 1500
	while (Tip() != "0|" and A_TickCount < End)
		Sleep(20)
	Expect(Tip(), "0|", What)
}
Step("ⓘ: large main window", () => AllSigns(HS3GuiHwnd, 17, "large window"))
Step("ⓘ: small main window", () => (F_ToggleRightColumn(), Sleep(60), r := AllSigns(HS4GuiHwnd, 16, "small window"), Click(Signs(HS4GuiHwnd)[1]), F_ToggleRightColumn(), Gone("F4"), r))
EventSigns()
{
	local i, n, Out := ""
	F_GuiEvents()
	for i, n in [4, 2, 4, 7, 1, 1]
		ChooseTab("GuiEvents", "EvTab3", i), Out .= AllSigns(GuiEventsHwnd, n, "signaling, tab " i) "; "
	Click(Signs(GuiEventsHwnd)[1]), Expect(SubStr(Tip(), 1, 1), 1), ChooseTab("GuiEvents", "EvTab3", 1), Gone("another tab"), Click(Signs(GuiEventsHwnd)[1]), Expect(SubStr(Tip(), 1, 1), 1), GuiEventsGuiClose(), Gone("window closed")
	return Out
}
Step("ⓘ: Events: signaling", EventSigns)
StylingSigns()
{
	F_EventsStyling("x", 1, "Configuration")
	loop 5
		ChooseTab("EventsStyling", "EventsStylingTab3", A_Index), AllSigns(EvStylingHwnd, 5, "styling, tab " A_Index)
	Click(Signs(EvStylingHwnd)[1]), EventsStylingGuiClose(), Gone("window closed")
}
Step("ⓘ: Events: styling", StylingSigns)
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
c_Any := "Windows key modifier", c_Left := "Left Windows key modifier", c_Right := "Right Windows key modifier"
Layout(Which, Font, Size)
{
	global
	local What := Which ", " Font " " Size, Text, Field, c
	OpenWindow(Which), WinMove(300, 100, , , ShortDefHwnd), Sleep(50)
	for Text in [c_Any, c_Left, c_Right]
		Expect(Named(ShortDefHwnd, Text) > 0, 1, What ": " Text)
	Overlaps(ShortDefHwnd, What, 0), Inside(ShortDefHwnd, What), Field := Box(IdShortDefH1), Expect(Field.L, Box(Named(ShortDefHwnd, c_Any)).L, What ": the field begins at the left edge"), Expect(Box(IdShortDefB1).T > Field.B, 1, What ": buttons")
	AllSigns(ShortDefHwnd, 3, What)
	ShortDefGuiEscape()
}
Modifier(Which, Text, Sign, Shown)	;chosen by the user, saved, active, displayed again, back to the default one
{
	global
	local Default := ini_HK_%Which%, Key := Sign "+F8", Other
	OpenWindow(Which), V1_GuiControl("", IdShortDefCB2, 0), V1_GuiControl("", IdShortDefH1, "+F8"), F_ShortcutChosen(IdShortDefH1)
	for Other in [c_Any, c_Left, c_Right]
		if (!SendMessage(0xF0, 0, 0, Named(ShortDefHwnd, Other)))	;BM_GETCHECK
			Press(Named(ShortDefHwnd, Other))
	Press(Named(ShortDefHwnd, Text))
	if (!SendMessage(0xF0, 0, 0, Named(ShortDefHwnd, Text)))
		Press(Named(ShortDefHwnd, Text))
	Chosen(Which, Text), Press(IdShortDefB1), Expect(ini_HK_%Which%, Key), Expect(Saved("Configuration", "HK_" Which), Key), Expect(T_Keys.Get(Key, 0), 1, "the new one is active"), Expect(F_HotkeyName(Key), Shown)
	Expect(Item(T_V1.Menus["Submenu1Shortcuts"].Handle, Names[Which] "`t" StrReplace(Shown, " + ", "+")) != 0, 1, "menu"), OpenWindow(Which), Chosen(Which, Text), Expect(V1_GuiControlGet("", IdShortDefH1), "+F8", "the field"), Expect(InStr(ControlGetText(IdShortDefT3), StrReplace(Shown, " + ", "+")) > 0, 1, "present shortcut: " ControlGetText(IdShortDefT3))
	ShortDefGuiEscape(), F_UseShortcut(Which, Default), Expect(T_Keys[Key], 0, "not active any more")
}
Chosen(Which, Text)	;only one of the three boxes
{
	local Other
	for Other in [c_Any, c_Left, c_Right]
		Expect(SendMessage(0xF0, 0, 0, Named(ShortDefHwnd, Other)), Other = Text ? 1 : 0, Which ": " Other)
}
for T_Which in ["Main", "IntoEdit", "UndoLH", "TriggerDef"]
	for T_Mod in [["Windows key modifier", "#", "Win + Shift + F8"], ["Left Windows key modifier", "<#", "Left Win + Shift + F8"], ["Right Windows key modifier", ">#", "Right Win + Shift + F8"]]
		Step("shortcut: " T_Which ", " T_Mod[1], Modifier.Bind(T_Which, T_Mod*))
Conflicts()	;the same key for two functions
{
	global
	local Old := ini_HK_UndoLH, Pair
	for Pair in [["#z", "<#z", 1], ["#z", ">#z", 1], ["<#z", "#z", 1], ["<#z", ">#z", 0], ["~<#z", "<#z", 1], ["^#c", "#^c", 1], ["~#z", "#z", 1], ["+#F8", "#+F8", 1], ["#z", "+#z", 0], ["z", "x", 0], ["~RWin", "RWin", 1]]
		Expect(F_SameShortcut(Pair[1], Pair[2]) ? 1 : 0, Pair[3], Pair[1] " and " Pair[2])
	F_UseShortcut("UndoLH", "~#z"), OpenWindow("TriggerDef"), V1_GuiControl("", IdShortDefH1, "z"), F_ShortcutChosen(IdShortDefH1), Press(Named(ShortDefHwnd, c_Left)), Told("already used", () => Press(IdShortDefB1)), Expect(IsShown(ShortDefHwnd), 1), ShortDefGuiEscape(), F_UseShortcut("UndoLH", Old)
}
Step("shortcut: already used", Conflicts)
for T_Font in [["Consolas", 10], ["Calibri", 10], ["Verdana", 12]]	;at the end: the main window is built again with each font
{
	Step("font " T_Font[1], Build.Bind(T_Font*))
	for T_Which in ["Main", "IntoEdit", "UndoLH", "TriggerDef"]
		Step("shortcut window: " T_Which ", " T_Font[1], Layout.Bind(T_Which, T_Font*))
}
