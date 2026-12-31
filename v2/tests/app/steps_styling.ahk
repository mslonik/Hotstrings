;Buttons and lists of the window Styling are used by messages, see steps_windows.ahk
Step("main window", F_GUIInit)
TypeIn(Hwnd, Text)	;character by character, as from the keyboard: the limit of the field matters
{
	loop parse, Text
		SendMessage(0x102, Ord(A_LoopField), 1, Hwnd)	;WM_CHAR
	return ControlGetText(Hwnd)
}
Hint(Hwnd)	;grey text which disappears when something is typed
{
	local T := Buffer(200, 0)
	SendMessage(0x1502, T, 100, Hwnd)	;EM_GETCUEBANNER
	return StrGet(T)
}
Styling(Tab, P, Defaults*)
{
	global
	local Id := "Id" P "styling_", Section := "EvStyle_" P, Names := ["BackgroundColor", "TypefaceColor", "TypefaceFont", "TypefaceSize"], Other := Tab = 1 ? 2 : 1, i, Name, Values := [], Error := "Incorrect value"
	F_EventsStyling("x", 1, "Configuration"), ChooseTab("EventsStyling", "EventsStylingTab3", Tab)
	loop 2
	{
		ControlChooseString("custom", %Id "DDL" A_Index%), Sleep(60), Expect(V1_GuiControlGet("Enabled", %Id "E" A_Index%), 1, "custom color")
		Expect(ControlGetText(%Id "E" A_Index%), "", "the hint must not be a part of the text"), Expect(InStr(Hint(%Id "E" A_Index%), "00FF00") > 0, 1, "hint"), Expect(TypeIn(%Id "E" A_Index%, "12AB34"), "12AB34", "typed color")
		V1_GuiControl("", %Id "E" A_Index%, "wrong"), T_Messages := "", Press(%Id "B5"%), Expect(InStr(T_Messages, Error) > 0, 1, "wrong color " A_Index)
		V1_GuiControl("", %Id "E" A_Index%, "00FF0" A_Index), T_Messages := "", Press(%Id "B5"%), Expect(InStr(T_Messages, Error), 0, "right color " A_Index)
	}
	T_Messages := "", Press(%Id "B6"%), Expect(T_Messages, ""), Expect(Saved(Section, P "BackgroundColorCustom"), "00FF01"), Expect(Saved(Section, P "TypefaceColorCustom"), "00FF02")
	Choose(%Id "DDL1"%, 4), Expect(InStr(ControlGetText(%Id "E1"%), "00FF00") > 0, 1, "hint in the field which is not active"), Expect(V1_GuiControlGet("Enabled", %Id "E1"%), 0), ControlChooseString("custom", %Id "DDL1"%), Sleep(60), Expect(ControlGetText(%Id "E1"%), ""), V1_GuiControl("", %Id "E1"%, "00FF01")
	Press(%Id "B8"%), F_EventsStyling("x", 1, "Configuration"), ChooseTab("EventsStyling", "EventsStylingTab3", Tab), Expect(V1_GuiControlGet("", %Id "E1"%) " " V1_GuiControlGet("", %Id "E2"%), "00FF01 00FF02", "custom colors after opening")
	T_Answer := "No", Choose(%Id "DDL1"%, 4), Choose(%Id "DDL2"%, 5), T_Messages := "", ChooseTab("EventsStyling", "EventsStylingTab3", Other), Expect(InStr(T_Messages, "have not applied") > 0, 1, "question"), T_Answer := "Yes"
	ChooseTab("EventsStyling", "EventsStylingTab3", Tab), Expect(V1_GuiControlGet("", %Id "DDL1"%) " " V1_GuiControlGet("", %Id "E1"%) " " V1_GuiControlGet("", %Id "DDL2"%) " " V1_GuiControlGet("", %Id "E2"%), "custom 00FF01 custom 00FF02", "answer No")
	for i, Name in Names
		Choose(%Id "DDL" i%, i + 2), Values.Push(V1_GuiControlGet("", %Id "DDL" i%))
	Press(%Id "B5"%), Press(%Id "B6"%)
	for i, Name in Names
		Expect(Saved(Section, P Name), Values[i], "Apply, " Name)
	loop 4
		Press(%Id "B" A_Index%)
	ChooseTab("EventsStyling", "EventsStylingTab3", Other)	;question, answer Yes
	for i, Name in Names
		Expect(Saved(Section, P Name), Defaults[i], "default " Name)
	ChooseTab("EventsStyling", "EventsStylingTab3", Tab), Choose(%Id "DDL4"%, 7), Press(%Id "B7"%), Expect(Saved(Section, P "TypefaceSize"), V1_GuiControlGet("", %Id "DDL4"%), "Close"), Expect(IsShown(EvStylingHwnd), 0, "Close")
	F_EventsStyling("x", 1, "Configuration"), ChooseTab("EventsStyling", "EventsStylingTab3", Tab), Press(%Id "B4"%), Press(%Id "B6"%), Press(%Id "B8"%), Expect(IsShown(EvStylingHwnd), 0, "Cancel"), Expect(Saved(Section, P "TypefaceSize"), Defaults[4])
	Expect(DllCall("IsWindowEnabled", "Ptr", HS3GuiHwnd), 1, "main window")
}
Step("styling: tips", () => Styling(1, "TT", "white", "black", "Consolas", 10))
Step("styling: menu", () => Styling(2, "HM", "white", "black", "Consolas", 10))
Step("styling: active tips", () => Styling(3, "AT", "green", "black", "Consolas", 10))
Step("styling: hotstring was triggered", () => Styling(4, "HT", "yellow", "black", "Courier", 10))
Step("styling: undid the last hotstring", () => Styling(5, "UH", "yellow", "black", "Courier", 10))

