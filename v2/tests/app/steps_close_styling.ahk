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
StylingWindow(Tab, P, Control, Key, Use)
{
	global
	local Id := "Id" P "styling_", Go := (t) => ChooseTab("EventsStyling", "EventsStylingTab3", t), Start := ""
	return {Open: (*) => (F_EventsStyling("x", 1, "Configuration"), Go(Tab)), IsOpen: (*) => IsShown(EvStylingHwnd), Apply: (*) => %Id "B6"%, Close: (*) => %Id "B7"%, Cancel: (*) => %Id "B8"%, X: (*) => EventsStylingGuiClose()
		, Change: (*) => (ControlChooseIndex(SendMessage(0x147, 0, 0, %Id Control%) = 5 ? OldIndex[P Control] : (OldIndex[P Control] := SendMessage(0x147, 0, 0, %Id Control%) + 1, 6), %Id Control%), Sleep(20))
		, Shown: (*) => ControlGetText(%Id Control%), Stored: (*) => Saved("EvStyle_" P, P Key), InUse: (*) => ini_%P Use%, Leave: (*) => Go(Tab = 1 ? 2 : 1), Return: (*) => Go(Tab)}
}
global OldIndex := Map()
for T_Item in [[1, "TT", "DDL1", "BackgroundColor", "BgrCol"], [2, "HM", "DDL4", "TypefaceSize", "TySize"], [3, "AT", "DDL1", "BackgroundColor", "BgrCol"], [4, "HT", "DDL3", "TypefaceFont", "TyFaceFont"], [5, "UH", "DDL4", "TypefaceSize", "TySize"]]	;the other lists: steps_close.ahk
	Step("Events: styling, " T_Item[2] " " T_Item[4], ((p) => Rules(StylingWindow(p*))).Bind(T_Item))
