;Colors in the window "Events: styling", written from the description of the user
SetControlDelay(-1), Step("main window", F_GUIInit)
RealCode(Name)	;RGB value which AutoHotkey really uses for the name of a color
{
	static Codes := Map()
	local G
	if (!Codes.Has(Name))
		G := Gui(), G.BackColor := Name, Codes[Name] := G.BackColor, G.Destroy()
	return Codes[Name]
}
FieldClick(Hwnd) => (PostMessage(0x201, 1, 8 << 16 | 12, Hwnd), PostMessage(0x202, 0, 8 << 16 | 12, Hwnd), Sleep(60))	;click with the mouse
FieldKeys(Hwnd, Text)	;keys through the queue of messages
{
	loop parse, Text
		PostMessage(0x102, Ord(A_LoopField), 1, Hwnd)
	Sleep(30)
	return ControlGetText(Hwnd)
}
AsUser(Tab, P)	;words of the user: a color is chosen in the list, the field shows its RGB value, and the value can be changed by hand
{
	global
	local Id := "Id" P "styling_", Section := "EvStyle_" P, n, Name, List, Field, Key, Demo := P = "TT" ? "TTDemo" : P = "HM" ? "HMDemo" : P "Demo"
	F_EventsStyling("x", 1, "Configuration"), ChooseTab("EventsStyling", "EventsStylingTab3", Tab)
	for n, Key in ["BackgroundColor", "TypefaceColor"]
	{
		List := %Id "DDL" n%, Field := %Id "E" n%
		Expect(ControlGetText(Field), RealCode(ControlGetText(List)), "field " n " just after opening, color " ControlGetText(List)), Expect(V1_GuiControlGet("Enabled", Field), 1, "field " n " can be used just after opening")
		for Name in ["black", "silver", "gray", "white", "maroon", "red", "purple", "fuchsia", "green", "lime", "olive", "yellow", "navy", "blue", "teal", "aqua"]
			ControlChooseIndex(A_Index, List), Sleep(10), Expect(ControlGetText(List), Name), Expect(ControlGetText(Field), RealCode(Name), "field " n ", color " Name), Expect(V1_GuiControlGet("Enabled", Field), 1, "field can be used, color " Name)
		ControlChooseIndex(9, List), Sleep(20), FieldClick(Field), Expect(FieldKeys(Field, "1a2B3c"), "1a2B3c", "click and typing instead of green"), Expect(ControlGetText(List), "custom", "list after typing")
		ControlChooseIndex(2, List), Sleep(20), SendMessage(0xB1, 6, 6, Field), Expect(FieldKeys(Field, "`b1"), "C0C0C1", "only the last digit of silver is changed"), Expect(ControlGetText(List), "custom", "list after a changed digit")
		ControlChooseIndex(1, List), Sleep(20), SendMessage(0xB1, 1, 2, Field), Expect(FieldKeys(Field, "E"), "0E0000", "black is changed"), Expect(ControlGetText(List), "custom", "0E0000 is a text, not the number 0")
		ControlFocus(List), SendMessage(0xB1, 0, -1, Field), Expect(FieldKeys(Field, "#0A0B0" n), "0A0B0" n, "with #, as on web pages")
	}
	T_Messages := "", Press(%Id "B5"%), Expect(T_Messages, "", "Test styling"), Expect(T_V1.Guis.Has(Demo) and T_V1.Guis[Demo].ControlColor = "0A0B01", 1, "preview has the typed background")
	Press(%Id "B6"%), Expect(T_Messages, "", "Apply"), Expect(Saved(Section, P "BackgroundColor") " " Saved(Section, P "BackgroundColorCustom") " " Saved(Section, P "TypefaceColor") " " Saved(Section, P "TypefaceColorCustom"), "custom 0A0B01 custom 0A0B02", "saved")
	Press(%Id "B8"%), F_EventsStyling("x", 1, "Configuration"), ChooseTab("EventsStyling", "EventsStylingTab3", Tab), Expect(ControlGetText(%Id "DDL1"%) " " ControlGetText(%Id "E1"%) " " ControlGetText(%Id "DDL2"%) " " ControlGetText(%Id "E2"%), "custom 0A0B01 custom 0A0B02", "opened again")
	SendMessage(0xB1, 0, -1, %Id "E1"%), FieldKeys(%Id "E1"%, "0A0B09"), T_Answer := "No", Told("have not applied", () => ChooseTab("EventsStyling", "EventsStylingTab3", Tab = 1 ? 2 : 1)), T_Answer := "Yes"
	ChooseTab("EventsStyling", "EventsStylingTab3", Tab), Expect(ControlGetText(%Id "E1"%), "0A0B01", "answer No")
	SendMessage(0xB1, 0, -1, %Id "E2"%), FieldKeys(%Id "E2"%, "0E0001"), Press(%Id "B6"%), SendMessage(0xB1, 0, -1, %Id "E2"%), FieldKeys(%Id "E2"%, "0E0002"), T_Answer := "No", Told("have not applied", () => ChooseTab("EventsStyling", "EventsStylingTab3", Tab = 1 ? 2 : 1)), T_Answer := "Yes", ChooseTab("EventsStyling", "EventsStylingTab3", Tab), Expect(ControlGetText(%Id "E2"%), "0E0001", "answer No, both look like the number 0")
	SendMessage(0xB1, 0, -1, %Id "E1"%), FieldKeys(%Id "E1"%, "0A0"), Told("Incorrect value", () => Press(%Id "B7"%)), Expect(IsShown(EvStylingHwnd), 1, "Close with a wrong color: the window stays"), Expect(Saved(Section, P "BackgroundColorCustom"), "0A0B01")
	Press(%Id "B1"%), Press(%Id "B2"%), Expect(ControlGetText(%Id "E1"%) " " ControlGetText(%Id "E2"%), RealCode(ControlGetText(%Id "DDL1"%)) " " RealCode(ControlGetText(%Id "DDL2"%)), "Restore default")
	Press(%Id "B7"%), Expect(IsShown(EvStylingHwnd), 0, "Close"), Expect(DllCall("IsWindowEnabled", "Ptr", HS3GuiHwnd), 1, "main window")
}
Labels()	;words of the user: 'Preview' -> 'Test styling preview'; over the fields with RGB value: 'HTML RGB hex values'
{
	global
	local P, n, Label, Field, F := {}, L := {}, i
	F_EventsStyling("x", 1, "Configuration")
	for i, P in ["TT", "HM", "AT", "HT", "UH"]
	{
		ChooseTab("EventsStyling", "EventsStylingTab3", i), Expect(ControlGetText(Id%P%styling_T9), "Test styling preview:", P)
		for n in [1, 2]
		{
			Label := Id%P%styling_T%10 + n%, Field := Id%P%styling_E%n%, WinGetPos(&x1, &y1, &w1, &h1, Label), WinGetPos(&x2, &y2, &w2, &h2, Field)
			Expect(ControlGetText(Label), "HTML RGB hex values:", P n), Expect(IsShown(Label), 1, P n " visible"), Expect(x1, x2, P n " the same left side"), Expect(y1 + h1 < y2 and y2 - y1 - h1 < 12, 1, P n " just over the field, without touching it: " y1 "+" h1 " " y2)
		}
	}
	EventsStylingGuiClose()
}
Step("labels", Labels)
LabelsInConsolas()	;font from the screenshot of the user: a label is higher, and it must not cover the edge of its field
{
	global
	local Before := c_FontType, Height := c_HofText
	c_FontType := "Consolas", c_HofText := 15	;height of a text in this font
	try
		Labels()
	finally
		c_FontType := Before, c_HofText := Height
}
Step("labels, Consolas", LabelsInConsolas)
for T_Item in [["tips", 1, "TT"], ["menu", 2, "HM"], ["active tips", 3, "AT"], ["hotstring was triggered", 4, "HT"], ["undid the last hotstring", 5, "UH"]]
	Step("colors as a user sees them: " T_Item[1], ((a, b) => AsUser(a, b)).Bind(T_Item[2], T_Item[3]))
