;Words of the user of 2027-01-01: 'enable' and 'disable' with ticks in menus; SendLevel under the manager; ⓘ: the first click displays the description, the next one hides it; window Shortcut (hotkey) definition; version 4.1.1
SetControlDelay(-1), Step("main window", F_GUIInit)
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
	V1_IniWrite(ini_UseManager ? 1 : 0, ini_HADConfig, "Layers", "UseInputHookManager")	;the copy for tests never uses the manager, although the new Config.ini switches it on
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
