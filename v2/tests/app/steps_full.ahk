CsvFile := ini_HADL "\AcademicDegrees.csv"
Step("numbers of definitions", () => (Expect(a_Triggerstring.Length, v_TotalHotstringCnt), Expect(a_Library.Length, v_TotalHotstringCnt), v_TotalHotstringCnt))
Step("first start: no complaints about Config.ini", () => (Expect(InStr(T_Messages, "Problem with"), 0), Expect(InStr(T_Messages, "Default value of"), 0)))
Step("first start: Config.ini in the default location", () => (Expect(V1_IniRead(ini_HADConfig, "Configuration", "HADL"), ini_HADL), Expect(InStr(ini_HADConfig, "\AppData\HotstringsV2\Config.ini") > 0, 1)))
OldTips(Text, Inside)	;search used before F_TipsIndex: all definitions one by one
{
	local Out := "", Item, n := 0, Parts
	for Item in a_Combined
	{
		Parts := StrSplit(Item, c_TextDelimiter, , 4)
		if (InStr(Item, Text) = 1 and (!Inside or InStr(Parts[1] Parts[2], "?")) and ++n <= ini_MNTT)
			Out .= Parts[1] "|" Parts[2] "|" Parts[3] "|" Parts[4] "`n"
	}
	return Out
}
NewTips(Text, Inside)
{
	local Out := "", i
	F_CollectTips(Text, F_TipsIndex(Text, Inside))
	for i, _ in a_Tips
		Out .= a_Tips[i] "|" a_TipsOpt[i] "|" a_TipsEnDis[i] "|" a_TipsHS[i] "`n"
	return Out
}
CompareTips()
{
	local Item, Length, Count := 0, Inside
	for Item in a_Combined
		for Length in [1, 2, 4]
			for Inside in [false, true]
				if (Mod(A_Index + Length, 2) or Length < 3)
					Expect(NewTips(SubStr(Item, 1, Length), Inside), OldTips(SubStr(Item, 1, Length), Inside), SubStr(Item, 1, Length)), Count++
	Expect(NewTips("~~", false), "")
	return Count " comparisons"
}
Step("tips: the same as before", CompareTips)
Typing(Text)
{
	global
	v_InputString := "", v_Qinput := ""
	loop parse, Text
		F_OneCharPressed(v_InputH, A_LoopField)
	return WinExist("ahk_id" TT_C2Hwnd) ? 1 : 0
}
TipsWindow()
{
	global
	F_DestroyTriggerstringTips(2)
	Expect(Typing("ak"), 0, "window has to wait for a break in typing"), Sleep(120)
	Expect(T_Hidden(() => WinExist("ahk_id" TT_C2Hwnd)) ? 1 : 0, 1, "window after the break")
	Typing("ak"), F_DestroyTriggerstringTips(2), Sleep(120)
	Expect(T_V1.Guis.Has("TT_C2"), 0, "cancelled by hotstring")
}
Step("tips window appears after a break", TipsWindow)
Step("main window", F_GUIInit)
Step("select library", () => (V1_GuiControl("ChooseString", IdDDL2, "AcademicDegrees.csv"), F_SelectLibrary(), V1_Gui("HS3: Default"), V1_LV_GetCount()))
Step("copy row to fields", () => (V1_Gui("HS3: Default"), V1_LV_Modify(1, "+Select +Focus"), F_LV1_CopyContentToHS3(), V1_GuiControlGet("", IdEdit1) "|" V1_GuiControlGet("", IdEdit2)))
Step("clear", F_Clear)
Step("select again", () => (V1_GuiControl("ChooseString", IdDDL2, "AcademicDegrees.csv"), F_SelectLibrary(), V1_LV_GetCount()))
AddOne(Trigger, Text, Comment := "")
{
	global
	V1_GuiControl("", IdEdit1, Trigger), V1_GuiControl("", IdEdit2, Text), V1_GuiControl("HS3:", "v_Comment", Comment)
	V1_GuiControl("", IdCheckBox1, 1)
	F_AddHotstring()
}
Set(Pairs*)	;global variables cannot be changed inside of a short function
{
	loop Pairs.Length // 2
		V1_SetVar(Pairs[A_Index * 2 - 1], Pairs[A_Index * 2])
}
Line(Trigger)
{
	loop parse, FileRead(CsvFile, "UTF-8"), "`n", "`r"
		if (InStr(A_LoopField, Trigger))
			return A_LoopField
}
Before := FileRead(CsvFile, "UTF-8")
Step("add definition", () => (AddOne("zztest/", "Zażółć gęślą", "note"), Expect(Line("zztest/"), "*‖zztest/‖SI‖En‖Zażółć gęślą‖note"), V1_LV_GetCount()))
Step("header is kept", () => Expect(SubStr(FileRead(CsvFile, "UTF-8"), 1, 60), SubStr(Before, 1, 60)))
Step("arrays after add", () => (Expect(a_Triggerstring[a_Triggerstring.Length], "zztest/"), Expect(a_Combined.Length, a_Triggerstring.Length)))
Step("change definition", () => (AddOne("zztest/", "changed", "note"), Expect(Line("zztest/"), "*‖zztest/‖SI‖En‖changed‖note")))
SelectRow(Trigger)
{
	V1_Gui("HS3: Default")
	loop V1_LV_GetCount()
		if (V1_LV_GetText(A_Index, 2) = Trigger)
			return V1_LV_Modify(A_Index, "+Select +Focus")
	throw Error("row not found", -1, Trigger)
}
Step("disable definition", () => (SelectRow("zztest/"), F_LV1_EnDisDefinition(), Expect(InStr(FileRead(CsvFile, "UTF-8"), "‖zztest/‖SI‖Dis‖changed") > 0, 1, "in file")))
Step("enable definition", () => (SelectRow("zztest/"), F_LV1_EnDisDefinition(), Expect(InStr(FileRead(CsvFile, "UTF-8"), "‖zztest/‖SI‖En‖changed") > 0, 1, "in file")))
Step("delete definition", () => (SelectRow("zztest/"), F_DeleteHotstring(), Expect(InStr(FileRead(CsvFile, "UTF-8"), "zztest"), 0)))
Step("tips data", () => (Set("v_InputString", "ak"), F_PTTT("ak"), a_Tips.Length " " a_Tips[1]))
loop 4
{
	n := A_Index
	Step("tips window " n, () => (Set("ini_TTCn", n), F_PTTT("ak"), n = 4 ? F_GuiTrigTipsMenuDefC4() : 0, F_ShowTriggerstringTips2(a_Tips, a_TipsOpt, a_TipsEnDis, a_TipsHS, n), F_DestroyTriggerstringTips(n)))
}
ini_TTCn := 2
Step("search window", F_Searching)
Step("search phrase", () => (V1_GuiControl("", IdSearchE1, "dr"), F_SearchPhrase()))
Step("search close", HS3SearchGuiEscape)
Step("about", F_GuiAbout), Step("about close", MyAboutGuiClose)
Step("version window", F_GuiVersionUpdate), Step("version close", VersionUpdateGuiEscape)
Step("events", F_GuiEvents), Step("events close", GuiEventsGuiClose)
Step("styling", () => F_EventsStyling("x", 1, "Configuration")), Step("styling close", EventsStylingGuiClose)
Step("clipboard delay", F_GuiHSdelay), Step("clipboard delay close", HSDelGuiEscape)
Step("add library window", F_GuiAddLibrary), Step("add library close", ALibGuiEscape)
Step("move window", F_MoveList), Step("move close", MoveLibsGuiCancel)
Step("intro", F_GuiShowIntro), Step("intro close", ShowIntroGuiClose)
Step("header edit", F_EditLibHeader), Step("header close", LibHeaderGuiEscape)
Step("header show", F_ShowLibHeader)
Step("statistics", F_AppStats)
Step("built-in list", F_InternalHot)
Step("small window", F_ToggleRightColumn), Step("full window", F_ToggleRightColumn)
Step("sandbox", F_ToggleSandbox), Step("sandbox back", F_ToggleSandbox)
Step("save position", F_SaveGUIPos)

Fire(Name, Text, Fun, Typed, EndChar := "")	;calls the same function as AutoHotkey does if hotstring is recognized
{
	global
	T_Sent := "", v_InputString := Typed
	F_SimpleOutput.Bind(Text, false, Fun)(Name)
	return T_Sent
}
Step("output: options", () => (Expect(F_DetermineOptions("no such one"), ""), Expect(F_DetermineOptions("AKPIA"), "Z"), Expect(F_DetermineOptions("akpia/"), "*Z"), Expect(F_DetermineOptions("akpia"), "Z")))
Step("output: case", () => (Expect(F_FollowCaseConformity("abc def", "Akpia/", "*Z"), "Abc def"), Expect(F_FollowCaseConformity("abc def", "AKPIA/", "*Z"), "ABC DEF"), Expect(F_FollowCaseConformity("abc def", "akpia/", "*Z"), "abc def")))
Step("output: escapes", () => Expect(F_ConvertEscapeSequences("a``nb``tc"), "a`nb`tc"))
Step("output: constants", () => Expect(F_ReplaceAHKconstants("A_YYYY-A_MM"), A_YYYY "-" A_MM))
Step("output: SI", () => Fire(":*Z:akpia/", "tekst", "SI", "akpia/"))
Step("output: S2", () => Fire(":*Z:akpia/", "tekst", "S2", "akpia/"))
Step("output: S1", () => Fire(":*Z:akpia/", "tekst", "S1", "akpia/"))
Step("output: SE", () => Fire(":*Z:akpia/", "tekst", "SE", "akpia/"))
Step("output: SR", () => Fire(":*Z:akpia/", "a{b}", "SR", "akpia/"))
Step("undo", () => (Set("T_Sent", "", "v_UndoTriggerstring", "akpia/", "v_UndoHotstring", "tekst{Enter}", "v_Options", "*Z"), F_Undo(), Expect(T_Sent, "<0>{BackSpace 6}<0>a<0>k<0>p<0>i<0>a<0>/")))
Step("menu output", () => (Set("T_Sent", "", "v_InputString", "x/"), F_HMenu_Output.Bind("one¦two¦three", false, "MSI")(":*Z:x/"), V1_ControlGet("List", "", "", "ahk_id" Id_LB_HMenu)))
Step("menu choice", () => (V1_GuiControl("Choose", Id_LB_HMenu, 2), F_HMenu_Mouse("MSI"), T_Sent))
Step("typing 'ak'", () => (Set("v_InputString", ""), F_OneCharPressed(v_InputH, "a"), F_OneCharPressed(v_InputH, "k"), v_InputString " " a_Tips.Length))
Step("backspace", () => (F_BackspaceProcessing(v_InputH, 8, 14), v_InputString))
Count(Name := "AcademicDegrees")
{
	n := 0
	for k, v in a_Library
		n += v = Name
	return n "/" a_Library.Length "/" v_TotalHotstringCnt
}
Step("count before menus", Count)
Step("menus: size of font", () => (Set("V1_A_ThisMenuItem", "11"), F_SizeOfFont(), c_FontSize))
Step("menus: end chars", () => (Set("V1_A_ThisMenuItem", TransA["Comma ,"], "V1_A_ThisMenuItemPos", 7), F_ToggleEndChars(), HotstringEndChars))
Step("menus: tips of library", () => (Set("V1_A_ThisMenuItem", "AcademicDegrees.csv"), F_ToggleLibraryTips(), a_Combined.Length " count " Count()))
Step("menus: library off", () => (Set("V1_A_ThisMenuItem", "AcademicDegrees.csv"), F_ToggleLibrary(), Count()))
Step("menus: library on", () => (Set("V1_A_ThisMenuItem", "AcademicDegrees.csv"), F_ToggleLibrary(), Count()))
Step("suspend tips", () => (F_SuspendAllTips("toggle", true), F_SuspendAllTips("toggle", true)))
Step("suspend all", () => (F_SuspendTipsAndHotkeys("disable"), F_SuspendTipsAndHotkeys("enable")))
Step("log", () => (Set("V1_A_ThisMenuItem", TransA["enable"]), F_MenuLogEnDis(), Fire(":*Z:akpia/", "tekst", "SI", "akpia/"), F_ViewCurrentLog()))
Step("export static", () => (Set("T_File", ini_HADL "\AcademicDegrees.csv"), F_ExportLibraryStatic()))
Step("export dynamic", F_ExportLibraryDynamic)
Step("default configuration text", () => FileExist(ini_HADConfig) != "")
