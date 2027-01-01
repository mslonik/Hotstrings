;Buttons Apply, Close and Cancel. Words of the user: "in all Events and Styling tabs the Apply buttons and Close buttons should work in the same manner":
;Apply is dimmed when it was applied; Close asks if changed values should be rejected or saved; Cancel brings back the saved values.
;The same list of rules is used for each tab of each window.
SetControlDelay(-1), Step("main window", F_GUIInit)
Rules(W)	;W: Open, IsOpen, ToTab(Number or ""), Apply, Close, Cancel, X, Change, Shown, Stored, InUse
{
	global
	local Old, New, Ask := "have not applied", Is1 := (What) => Expect(DllCall("IsWindowEnabled", "Ptr", W.Apply()), 1, What), Is0 := (What) => Expect(DllCall("IsWindowEnabled", "Ptr", W.Apply()), 0, What)
		, Asked := (Fn) => (T_Messages := "", Fn(), InStr(T_Messages, "have not applied") ? 1 : 0), Closed := (What) => (Expect(W.IsOpen(), 0, What), Expect(DllCall("IsWindowEnabled", "Ptr", HS3GuiHwnd), 1, What ": main window"))
	W.Open(), Old := W.Shown(), Expect(W.Stored(), Old, "saved value is displayed"), Is0("just opened")
	Expect(Asked(() => Press(W.Close())), 0, "Close without changes: no question"), Closed("Close without changes")
	W.Open(), W.Change(), New := W.Shown(), Expect(New != Old, 1, "test has changed something"), Is1("after a change"), Expect(W.Stored(), Old, "not saved yet"), Press(W.Apply()), Is0("after Apply"), Expect(W.Stored(), New, "Apply")
	T_Answer := "No", W.Change(), Is1("after the second change"), Expect(Asked(() => Press(W.Close())), 1, "Close: question"), Expect(InStr(T_Messages, "Yes: save them.`nNo: reject them.") > 0 and !InStr(T_Messages, "``n"), 1, "text of the question: " T_Messages), Closed("Close, rejected"), Expect(W.Stored(), New, "rejected: not saved"), Expect(W.InUse(), New, "rejected: not used")
	W.Open(), Expect(W.Shown(), New, "rejected: the saved value is displayed"), Is0("opened after rejecting")
	T_Answer := "Yes", W.Change(), Expect(Asked(() => Press(W.Close())), 1, "Close: question"), Closed("Close, saved"), Expect(W.Stored(), Old, "saved by Close"), Expect(W.InUse(), Old, "used after Close")
	W.Open(), Expect(W.Shown(), Old, "opened after saving"), Is0("opened after saving")
	W.Change(), Expect(Asked(() => Press(W.Cancel())), 0, "Cancel: no question"), Closed("Cancel"), Expect(W.Stored() " " W.InUse(), Old " " Old, "Cancel: nothing was saved")
	W.Open(), Expect(W.Shown(), Old, "after Cancel the saved value is displayed"), Is0("opened after Cancel")
	T_Answer := "No", W.Change(), Expect(Asked(W.X), 1, "x of the window: question"), Closed("x"), Expect(W.Stored(), Old, "x, rejected"), W.Open(), Expect(W.Shown(), Old, "opened after x"), Is0("opened after x")
	if (W.HasProp("Leave"))
		W.Change(), Expect(Asked(W.Leave), 1, "another tab: question"), W.Return(), Expect(W.Shown(), Old, "another tab, rejected"), Is0("another tab, rejected")
		, T_Answer := "Yes", W.Change(), Expect(Asked(W.Leave), 1, "another tab: question"), W.Return(), Expect(W.Shown() " " W.Stored(), New " " New, "another tab, saved"), Is0("another tab, saved"), W.Change(), Press(W.Apply())
	T_Answer := "Yes", Expect(Asked(() => Press(W.Close())), 0, "nothing to be saved"), Closed("the end"), Expect(W.Stored(), Old, "the end")
}
SignalingWindow(Tab, P, Apply, First, Second, Section, Key, Value1, Value2, Use)	;First, Second: two radio buttons
{
	global
	local Id := "IdEv" P "_", N := SubStr(Apply, 2), Go := (t) => ChooseTab("GuiEvents", "EvTab3", t)
	return {Open: (*) => (F_GuiEvents(), Go(Tab)), IsOpen: (*) => IsShown(GuiEventsHwnd), Apply: (*) => %Id Apply%, Close: (*) => %Id "B" N + 1%, Cancel: (*) => %Id "B" N + 2%, X: (*) => GuiEventsGuiClose()
		, Change: (*) => Press(V1_GuiControlGet("", %Id First%) ? %Id Second% : %Id First%), Shown: (*) => V1_GuiControlGet("", %Id First%) ? Value1 : Value2, Stored: (*) => Saved(Section, Key), InUse: (*) => %Use% + 0
		, Leave: (*) => Go(Tab = 1 ? 2 : 1), Return: (*) => Go(Tab)}
}
for T_Item in [[1, "BH", "B3", "R5", "R6", "Event_BasicHotstring", "OHTP", 1, 2, "ini_OHTP"], [2, "MH", "B2", "R1", "R2", "Event_MenuHotstring", "MHMP", 1, 2, "ini_MHMP"], [3, "UH", "B3", "R5", "R6", "Event_UndoHotstring", "UHTP", 1, 2, "ini_UHTP"]
	, [4, "Tt", "B2", "R5", "R6", "Event_TriggerstringTips", "TTTP", 1, 2, "ini_TTTP"], [5, "AT", "B2", "R1", "R2", "Event_ActiveTriggerstringTips", "ATEn", 1, 0, "ini_ATEn"], [6, "SM", "B2", "R1", "R2", "Event_TriggerstringTips", "TTCn", 4, 2, "ini_TTCn"]]
	Step("Events: signaling, " T_Item[2], ((p) => Rules(SignalingWindow(p*))).Bind(T_Item))
TwoTabs()	;changes of each tab are asked for when it is left, so Close never forgets any
{
	global
	local Old := ini_MHMP
	F_GuiEvents(), ChooseTab("GuiEvents", "EvTab3", 2), Press(Old = 1 ? IdEvMH_R2 : IdEvMH_R1), T_Answer := "Yes", ChooseTab("GuiEvents", "EvTab3", 1), Expect(ini_MHMP != Old, 1, "saved when the tab was left"), T_Messages := "", Press(IdEvBH_B4), Expect(T_Messages, ""), Expect(IsShown(GuiEventsHwnd), 0)
	F_GuiEvents(), ChooseTab("GuiEvents", "EvTab3", 2), Press(Old = 1 ? IdEvMH_R1 : IdEvMH_R2), Press(IdEvMH_B2), Press(IdEvMH_B3), Expect(ini_MHMP, Old)
}
Step("two tabs", TwoTabs)
LayersWindow()	;the third window with these buttons
{
	global
	F_LoadLayers(), V1_IniWrite(1, ini_HADConfig, "Layers", "Active2")
	return {Open: (*) => F_GuiLayers(), IsOpen: (*) => IsObject(o_LayersWindow), Apply: (*) => o_LayersWindow.Apply.Hwnd, Close: (*) => o_LayersWindow.Close.Hwnd, Cancel: (*) => o_LayersWindow.Cancel.Hwnd
		, X: (*) => (SendMessage(0x10, 0, 0, o_LayersWindow.Gui.Hwnd), Sleep(60)), Change: (*) => Press(o_LayersWindow.On[2].Hwnd), Shown: (*) => o_LayersWindow.On[2].Value, Stored: (*) => Saved("Layers", "Active2"), InUse: (*) => o_Layers.List[2].On ? 1 : 0}
}
Step("Layers configuration", () => Rules(LayersWindow()))
ClickBox(List)	;click of the mouse on the box in the first row
{
	local R := Buffer(16, 0), y
	SendMessage(0x100E, 0, R, List), y := (NumGet(R, 4, "Int") + NumGet(R, 12, "Int")) // 2	;LVM_GETITEMRECT
	PostMessage(0x201, 1, 8 | y << 16, List), PostMessage(0x202, 0, 8 | y << 16, List), T_Settle(), Sleep(60)
}
ExcludedWindow()	;the fourth one
{
	o_Excluded.Rules := [T_ExcludedPrograms.Rule("game.exe"), T_ExcludedPrograms.Rule("other.exe")], T_ExcludedPrograms.Save(o_Excluded.Rules, ini_HADConfig, "ExcludedPrograms")
	return {Open: (*) => F_GuiExcluded(), IsOpen: (*) => IsObject(o_ExcludedWindow), Apply: (*) => o_ExcludedWindow.Apply.Hwnd, Close: (*) => o_ExcludedWindow.Close.Hwnd, Cancel: (*) => o_ExcludedWindow.Cancel.Hwnd
		, X: (*) => (SendMessage(0x10, 0, 0, o_ExcludedWindow.Gui.Hwnd), Sleep(60)), Change: (*) => ClickBox(o_ExcludedWindow.List), Shown: (*) => o_ExcludedWindow.List.GetNext(0, "Checked") = 1 ? 1 : 0, Stored: (*) => Saved("ExcludedPrograms", "On1"), InUse: (*) => o_Excluded.Rules[1].On ? 1 : 0}
}
Step("Excluded programs", () => Rules(ExcludedWindow()))
EachControl(P, Tab)	;each list, each field and Restore default
{
	global
	local Id := "Id" P "styling_", n, Lit := (What, Value) => Expect(V1_GuiControlGet("Enabled", %Id "B6"%), Value, What), Was, Before := ini_%P%BgrCol " " ini_%P%TyFaceCol " " ini_%P%TyFaceFont " " ini_%P%TySize
	F_EventsStyling("x", 1, "Configuration"), ChooseTab("EventsStyling", "EventsStylingTab3", Tab)
	for n in [1, 2, 3, 4]
		Was := SendMessage(0x147, 0, 0, %Id "DDL" n%) + 1, Choose(%Id "DDL" n%, Was = 7 ? 8 : 7), Lit("list " n, 1), Choose(%Id "DDL" n%, Was), Lit("list " n " back", 0)
	for n in [1, 2]
		Was := ControlGetText(%Id "E" n%), SendMessage(0xB1, 0, -1, %Id "E" n%), PostMessage(0x102, Ord("1"), 1, %Id "E" n%), Sleep(40), Lit("typed in field " n, 1), ControlChooseString(ControlGetText(%Id "DDL" n%), %Id "DDL" n%), ControlSetText(Was, %Id "E" n%), Sleep(40), ControlChooseString(ini_%P (n = 1 ? "BgrCol" : "TyFaceCol")%, %Id "DDL" n%), Sleep(40), Lit("field " n " back", 0)
	for n in [1, 2, 3, 4]
		Choose(%Id "DDL" n%, 7)
	Lit("four lists", 1), Press(%Id "B6"%), Lit("applied", 0)
	for n in [1, 2, 3, 4]
		Press(%Id "B" n%), Lit("Restore default " n, 1)
	T_Messages := "", Press(%Id "B8"%), Expect(T_Messages, "", "Cancel"), Expect(ini_%P%BgrCol ini_%P%TyFaceCol ini_%P%TyFaceFont ini_%P%TySize = Saved("EvStyle_" P, P "BackgroundColor") Saved("EvStyle_" P, P "TypefaceColor") Saved("EvStyle_" P, P "TypefaceFont") Saved("EvStyle_" P, P "TypefaceSize"), 1, "Restore default was cancelled: the saved values stay in use")
	F_EventsStyling("x", 1, "Configuration"), ChooseTab("EventsStyling", "EventsStylingTab3", Tab), Press(%Id "B1"%), Press(%Id "B2"%), Press(%Id "B3"%), Press(%Id "B4"%), T_Answer := "Yes", Press(%Id "B7"%), Expect(IsShown(EvStylingHwnd), 0)
	F_EventsStyling("x", 1, "Configuration"), ChooseTab("EventsStyling", "EventsStylingTab3", Tab), ControlChooseString("custom", %Id "DDL1"%), ControlSetText("12", %Id "E1"%), Sleep(40), Told("Incorrect value", () => Press(%Id "B7"%)), Expect(IsShown(EvStylingHwnd), 1, "Close, Yes, wrong color: the window stays"), Lit("wrong color", 1)
	Told("Incorrect value", () => ChooseTab("EventsStyling", "EventsStylingTab3", Tab = 1 ? 2 : 1)), Expect(V1_GuiControlGet("EventsStyling:", "EventsStylingTab3"), StylingTabs[Tab], "wrong color: the tab stays"), T_Answer := "No", Press(%Id "B7"%), Expect(IsShown(EvStylingHwnd), 0), T_Answer := "Yes"
}
global StylingTabs := [TransA["Triggerstring tips styling"], TransA["Hotstring menu styling"], TransA["Active triggerstring tips styling"], TransA["Tooltip: `"Hotstring was triggered`""], TransA["Tooltip: `"Undid the last hotstring`""]]
for T_Item in [["TT", 1], ["HM", 2], ["AT", 3], ["HT", 4], ["UH", 5]]
	Step("Events: styling, each control: " T_Item[1], ((p) => EachControl(p*)).Bind(T_Item))
