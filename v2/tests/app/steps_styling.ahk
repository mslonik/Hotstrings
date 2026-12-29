;Buttons and lists of the window Styling are used by messages, see steps_windows.ahk
Step("main window", F_GUIInit)
Styling(Tab, P, Defaults*)
{
	global
	local Id := "Id" P "styling_", Section := "EvStyle_" P, Names := ["BackgroundColor", "TypefaceColor", "TypefaceFont", "TypefaceSize"], Other := Tab = 1 ? 2 : 1, i, Name, Values := [], Error := "Incorrect value"
	F_EventsStyling("x", 1, "Configuration"), ChooseTab("EventsStyling", "EventsStylingTab3", Tab)
	loop 2
	{
		ControlChooseString("custom", %Id "DDL" A_Index%), Sleep(60), Expect(V1_GuiControlGet("Enabled", %Id "E" A_Index%), 1, "custom color")
		V1_GuiControl("", %Id "E" A_Index%, "wrong"), T_Messages := "", Press(%Id "B5"%), Expect(InStr(T_Messages, Error) > 0, 1, "wrong color " A_Index)
		V1_GuiControl("", %Id "E" A_Index%, "00FF0" A_Index), T_Messages := "", Press(%Id "B5"%), Expect(InStr(T_Messages, Error), 0, "right color " A_Index)
	}
	T_Messages := "", Press(%Id "B6"%), Expect(T_Messages, ""), Expect(Saved(Section, P "BackgroundColorCustom"), "00FF01"), Expect(Saved(Section, P "TypefaceColorCustom"), "00FF02")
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

