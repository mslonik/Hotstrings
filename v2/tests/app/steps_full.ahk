CsvFile := ini_HADL "\AcademicDegrees.csv"
Step("numbers of definitions", () => (Expect(a_Triggerstring.Length, v_TotalHotstringCnt), Expect(a_Library.Length, v_TotalHotstringCnt), v_TotalHotstringCnt))
Step("first start: no complaints about Config.ini", () => (Expect(InStr(T_Messages, "There was a problem"), 0), Expect(InStr(T_Messages, "The default value of"), 0)))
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
CounterRule()	;definitions in the selected library (rows of the table) / all definitions / all definitions + positions of all menus
{
	local key, Fun, Positions := 0, Id, Rows := ""
	T_V1.Default := "HS3", Rows := V1_LV_GetCount()
	for key, Fun in a_OutputFunction
		if (Fun = "MSI" or Fun = "MCL")
			Positions += StrSplit(a_Hotstring[key], "¦").Length
	for Id in [IdText12, IdText12b]
		Expect(Trim(V1_GuiControlGet("", Id)), Rows " / " a_Id.Length " / " a_Id.Length + Positions, "counter")
	if (InStr(V1_GuiControlGet("", F_WhichGui() = "HS3" ? IdDDL2 : IdDDL2b), "↓"))
		Expect(Rows, 0, "no library is selected")
}
Step("main window", F_GUIInit)
T_Always := CounterRule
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
Line(Trigger, Library := "AcademicDegrees")	;content of the database in format of .csv
{
	loop parse, o_Store.LibraryToCsv(Library), "`n", "`r"
		if (InStr(A_LoopField, "‖" Trigger "‖"))
			return A_LoopField
}
Diff(Old, New)	;lines which are only in one of texts
{
	local Out := "", L, A := Map(), B := Map()
	for L in StrSplit(Old, "`n", "`r")
		A[L] := true
	for L in StrSplit(New, "`n", "`r")
		B[L] := true
	for L in A
		Out .= B.Has(L) ? "" : "-" L " "
	for L in B
		Out .= A.Has(L) ? "" : "+" L " "
	return Trim(Out)
}
Before := FileRead(CsvFile, "UTF-8")
Step("first start: libraries are imported", () => (Expect(o_Store.Count(), v_TotalHotstringCnt), Expect(o_Store.Libraries().Length, 3), Expect(o_Store.Changed().Length, 0), Expect(a_Id.Length, a_Library.Length)))
Step("add definition", () => (AddOne("jd2/", "Zażółć gęślą", "note"), Expect(Line("jd2/"), "*‖jd2/‖SI‖En‖Zażółć gęślą‖note"), V1_LV_GetCount()))
Step("new row is selected", () => (V1_Gui("HS3: Default"), Expect(V1_LV_GetText(V1_LV_GetNext(), 2), "jd2/")))
Step(".csv file is not touched", () => Expect(FileRead(CsvFile, "UTF-8"), Before))
Step("tables after add", () => (Expect(a_Triggerstring[a_Triggerstring.Length], "jd2/"), Expect(a_Combined.Length, a_Triggerstring.Length), Expect(a_Id.Length, v_TotalHotstringCnt), Expect(a_Id[a_Id.Length], o_Store.Find("jd2/")[1].Id)))
Step("save to .csv: one line more, in alphabetical order", () => (F_ExportChangedLibraries("menu"), Expect(Diff(Before, FileRead(CsvFile, "UTF-8")), "+*‖jd2/‖SI‖En‖Zażółć gęślą‖note"), Expect(InStr(FileRead(CsvFile, "UTF-8"), "‖JD/‖") < InStr(FileRead(CsvFile, "UTF-8"), "‖jd2/‖"), 1), Expect(o_Store.Changed().Length, 0)))
Step("change definition", () => (AddOne("jd2/", "changed", "note"), Expect(Line("jd2/"), "*‖jd2/‖SI‖En‖changed‖note"), Expect(o_Store.Find("jd2/").Length, 1), Expect(a_Hotstring[F_KeyOfId(o_Store.Find("jd2/")[1].Id)], "changed"), Expect(V1_LV_GetText(F_RowOfId(o_Store.Find("jd2/")[1].Id), 5), "changed")))
SelectLibrary(Name)
{
	V1_GuiControl("ChooseString", IdDDL2, Name ".csv"), F_SelectLibrary()
	return V1_LV_GetCount()
}
SameInTwoLibraries()	;in v1 a change created the second copy if the triggerstring existed also in another library
{
	SelectLibrary("CircledNumbers"), AddOne("jd2/", "second")
	SelectLibrary("AcademicDegrees"), AddOne("jd2/", "changed again", "note")
	Expect(o_Store.Find("jd2/").Length, 2), Expect(Line("jd2/"), "*‖jd2/‖SI‖En‖changed again‖note"), Expect(Line("jd2/", "CircledNumbers"), "*‖jd2/‖SI‖En‖second‖")
}
Counters() => StrSplit(Trim(V1_GuiControlGet("", IdText12)), " / ")
MenuCounter()	;as requested: menu with 5 positions adds 1 to the first and the second number, and 1 + 5 to the third one
{
	global
	local Old := Counters(), New, i, Id
	V1_GuiControl("ChooseString", IdDDL1, "Menu & SendInput (MSI)"), F_SelectFunction()
	for i, Id in [IdEdit3, IdEdit4, IdEdit5, IdEdit6]
		V1_GuiControl("", Id, "position " i + 1)
	AddOne("zzmenu/", "position 1"), Expect(Line("zzmenu/"), "*‖zzmenu/‖MSI‖En‖position 1¦position 2¦position 3¦position 4¦position 5‖"), New := Counters()
	Expect(New[1] - Old[1], 1), Expect(New[2] - Old[2], 1), Expect(New[3] - Old[3], 6), CounterRule()
	V1_GuiControl("", IdEdit7, "position 6"), AddOne("zzmenu/", "position 1"), Expect(Counters()[3] - Old[3], 7, "position added"), Expect(Counters()[2], New[2])
	V1_GuiControl("ChooseString", IdDDL1, "SendInput (SI)"), F_SelectFunction(), AddOne("zzmenu/", "text"), Expect(Counters()[3] - Old[3], 1, "menu changed into a text"), CounterRule()
	SelectRow("zzmenu/"), F_DeleteHotstring(), Expect(Trim(V1_GuiControlGet("", IdText12)), Old[1] " / " Old[2] " / " Old[3], "deleted")
}
Step("counter of menu positions", MenuCounter)
Step("the same triggerstring in two libraries", SameInTwoLibraries)
CaseVariants()
{
	local Id
	o_Store.Add("AcademicDegrees", "CZ", "zzv", "SI", "lower"), Id := o_Store.Add("AcademicDegrees", "CZ", "ZZV", "SI", "upper")
	F_UnloadHotstringsFromFile("AcademicDegrees.csv"), F_LoadDefinitionsFromFile("AcademicDegrees.csv"), SelectLibrary("AcademicDegrees")
	V1_LV_Modify(F_RowOfId(Id), "+Select +Focus"), F_LV1_EnDisDefinition()
	Expect(InStr(o_Store.LibraryToCsv("AcademicDegrees"), "CZ‖zzv‖SI‖En‖lower‖", true) > 0, 1, "zzv"), Expect(InStr(o_Store.LibraryToCsv("AcademicDegrees"), "CZ‖ZZV‖SI‖Dis‖upper‖", true) > 0, 1, "ZZV")
	F_DeleteHotstring(), Expect(o_Store.Find("zzv").Length, 1), Expect(o_Store.Find("zzv")[1].Trigger, "zzv")
	V1_LV_Modify(F_RowOfId(o_Store.Find("zzv")[1].Id), "+Select +Focus"), F_DeleteHotstring(), Expect(o_Store.Find("zzv").Length, 0)
}
Step("only the right one of zzv / ZZV is changed", CaseVariants)
SelectRow(Trigger)
{
	V1_Gui("HS3: Default")
	loop V1_LV_GetCount()
		if (V1_LV_GetText(A_Index, 2) = Trigger)
			return V1_LV_Modify(A_Index, "+Select +Focus")
	throw Error("row not found", -1, Trigger)
}
Step("disable definition", () => (SelectRow("jd2/"), F_LV1_EnDisDefinition(), Expect(Line("jd2/"), "*‖jd2/‖SI‖Dis‖changed again‖note"), Expect(V1_LV_GetText(V1_LV_GetNext(), 1), "Dis")))
Step("enable definition", () => (SelectRow("jd2/"), F_LV1_EnDisDefinition(), Expect(Line("jd2/"), "*‖jd2/‖SI‖En‖changed again‖note")))
MoveIt()	;the same triggerstring exists in the destination, so it is replaced
{
	local Item, Id := 0
	for Item in o_Store.Definitions("AcademicDegrees")
		if (Item.Trigger = "jd2/")
			Id := Item.Id
	SelectRow("jd2/"), F_MoveList(), V1_Gui("MoveLibs: Default")
	loop V1_LV_GetCount()
		if (V1_LV_GetText(A_Index) = "CircledNumbers.csv")
			V1_LV_Modify(A_Index, "+Select +Focus")
	F_Move()
	Expect(Line("jd2/"), ""), Expect(Line("jd2/", "CircledNumbers"), "*‖jd2/‖SI‖En‖changed again‖note"), Expect(o_Store.Find("jd2/")[1].Id, Id), Expect(o_Store.Find("jd2/").Length, 1)
	Expect(a_Library[F_KeyOfId(Id)], "CircledNumbers"), Expect(V1_GuiControlGet("", IdDDL2), "CircledNumbers.csv"), Expect(V1_LV_GetText(V1_LV_GetNext(), 2), "jd2/"), Expect(a_Id.Length, v_TotalHotstringCnt)
}
Step("move definition", MoveIt)
MoveTo(Trigger, Name)
{
	SelectRow(Trigger), F_MoveList(), V1_Gui("MoveLibs: Default")
	loop V1_LV_GetCount()
		if (V1_LV_GetText(A_Index) = Name ".csv")
			V1_LV_Modify(A_Index, "+Select +Focus")
	F_Move()
}
Confirmations()	;as in v1, and information about the same triggerstring in other libraries
{
	local Out := ""
	SelectLibrary("AcademicDegrees")
	Out .= Told("The new definition has been added", () => AddOne("zzm/", "first text"), "zzm/", "first text", "AcademicDegrees.csv", "!also exists", "[closes after 5 s]") "  ##  "
	Out .= Told("The new settings have been applied.", () => AddOne("zzm/", "changed text"), "[closes after 5 s]") "  ##  "
	SelectLibrary("CircledNumbers")
	Out .= Told("The new definition has been added", () => AddOne("ZZM/", "second text"), "CircledNumbers.csv", "also exists", "AcademicDegrees.csv", "changed text", "!closes after") "  ##  "
	Out .= Told("has been moved", () => MoveTo("ZZM/", "AbbreviationsPolish"), "second text", "CircledNumbers.csv", "AbbreviationsPolish.csv", "also exists", "AcademicDegrees.csv") "  ##  "
	Out .= Told("The new settings have been applied.", () => (SelectRow("ZZM/"), F_LV1_EnDisDefinition()), "[closes after 5 s]") "  ##  "
	SelectLibrary("AcademicDegrees")
	Out .= Told("has been moved", () => MoveTo("zzm/", "CircledNumbers"), "also exists", "AbbreviationsPolish.csv", "switched off", "!closes after") "  ##  "
	Out .= Told("The following definition has been deleted", () => (SelectRow("zzm/"), F_DeleteHotstring()), "zzm/", "changed text", "CircledNumbers.csv", "!closes after") "  ##  "
	SelectLibrary("AbbreviationsPolish"), Told("The following definition has been deleted", () => (SelectRow("ZZM/"), F_DeleteHotstring()), "!Found another")
	Expect(o_Store.Find("zzm/").Length, 0), Expect(o_Store.Count(), a_Id.Length), SelectLibrary("CircledNumbers")
	return Out
}
Step("confirmations", Confirmations)
Step("delete definition", () => (SelectRow("jd2/"), F_DeleteHotstring(), Expect(o_Store.Find("jd2/").Length, 0), Expect(a_Id.Length, v_TotalHotstringCnt), Expect(o_Store.Count(), v_TotalHotstringCnt)))
ManageLibraries()
{
	F_GuiAddLibrary(), V1_GuiControl("", IdALibEdit1, "New/wrong"), F_ALibOK(), Expect(o_Store.Libraries().Length, 3, "wrong name")
	V1_GuiControl("", IdALibEdit1, "New one"), F_ALibOK(), Expect(o_Store.Has("New one"), 1), Expect(ini_LoadLib["New one.csv"], 1)
	SelectLibrary("New one"), AddOne("zznew/", "x"), Expect(Line("zznew/", "New one"), "*‖zznew/‖SI‖En‖x‖")
	F_ExportChangedLibraries("menu"), Expect(FileRead(ini_HADL "\New one.csv", "UTF-8"), "*‖zznew/‖SI‖En‖x‖`r`n")
	F_RenameLibrary(), V1_GuiControl("", IdALibEdit1, "Renamed"), F_ChangeLibNameOK()
	Expect(o_Store.Has("New one"), 0), Expect(o_Store.Has("Renamed"), 1), Expect(FileExist(ini_HADL "\New one.csv"), ""), Expect(FileExist(ini_HADL "\Renamed.csv") != "", 1), Expect(a_Library[a_Library.Length], "Renamed")
	SelectLibrary("Renamed"), F_DelLibByButton()
	Expect(o_Store.Has("Renamed"), 0), Expect(FileExist(ini_HADL "\Renamed.csv"), ""), Expect(o_Store.Find("zznew/").Length, 0), Expect(a_Id.Length, v_TotalHotstringCnt), Expect(o_Store.Count(), a_Id.Length)
}
Step("libraries: new, rename, delete", ManageLibraries)
WriteCsv(Text)
{
	local F := FileOpen(CsvFile, "w", "UTF-8")
	F.Write(Text), F.Close()
}
Outside()	;file changed by an editor or Git
{
	global T_Messages
	local Text := FileRead(CsvFile, "UTF-8")
	WriteCsv(Text "*Z‖zzout/‖SI‖En‖outside‖`r`n"), F_ImportChangedLibraries("menu")
	Expect(Line("zzout/"), "*Z‖zzout/‖SI‖En‖outside‖"), Expect(a_Id.Length, v_TotalHotstringCnt), Expect(o_Store.Count(), a_Id.Length), Expect(F_IsInList("zzout/", a_Triggerstring), 1)
	WriteCsv(Text "broken line`r`n"), F_ImportChangedLibraries("menu")
	Expect(Line("zzout/"), "*Z‖zzout/‖SI‖En‖outside‖", "library stays if the file has errors"), Expect(InStr(T_Messages, "Malformed line") > 0, 1), Expect(F_IsInList("zzout/", a_Triggerstring), 1)
	WriteCsv(Text), F_ImportChangedLibraries("menu"), Expect(o_Store.Find("zzout/").Length, 0), Expect(o_Store.Count(), a_Id.Length)
	T_Messages := "", F_ImportChangedLibraries("menu"), Expect(InStr(T_Messages, "There are no new or changed") > 0, 1)
}
Step(".csv changed outside of the program", Outside)
ImportAhk()
{
	local F := FileOpen(A_ScriptDir "\FromAhk.ahk", "w", "UTF-8")
	F.Write("/*`n:*:no/::no`n*/`n:*:zzahk/::see https://x.y/z: ok`n:C:Zzb::text`n;:*:c::c`n"), F.Close()
	V1_SetVar("T_File", A_ScriptDir "\FromAhk.ahk"), F_ImportLibrary()
	Expect(o_Store.Definitions("FromAhk").Length, 2), Expect(Line("zzahk/", "FromAhk"), "*‖zzahk/‖SI‖En‖see https://x.y/z: ok‖"), Expect(o_Store.Count(), a_Id.Length)
	SelectLibrary("FromAhk"), F_DelLibByButton(), SelectLibrary("AcademicDegrees")
}
Step("import from .ahk", ImportAhk)
HeaderEdit()
{
	local Old := o_Store.Preamble("AcademicDegrees")
	F_EditLibHeader(), V1_GuiControl("", IdLHG_Edit1, "first`nsecond"), LHB_Button_Save()
	Expect(o_Store.Preamble("AcademicDegrees"), "/*`r`nfirst`r`nsecond`r`n*/`r`n`r`n")
	F_EditLibHeader(), Expect(V1_GuiControlGet("", IdLHG_Edit1), "first`nsecond"), LHB_Button_Cancel(), o_Store.SetPreamble("AcademicDegrees", Old)
}
Step("header of library", HeaderEdit)
Persistence()
{
	local S := T_HotstringStore(v_ScriptDir "\Hotstrings.db")
	Expect(S.Count(), o_Store.Count()), S.Close()
}
Step("database file contains everything", Persistence)
Step("tips data", () => (Set("v_InputString", "ak"), F_PTTT("ak"), a_Tips.Length " " a_Tips[1]))
loop 4
{
	n := A_Index
	Step("tips window " n, () => (Set("ini_TTCn", n), F_PTTT("ak"), n = 4 ? F_GuiTrigTipsMenuDefC4() : 0, F_ShowTriggerstringTips2(a_Tips, a_TipsOpt, a_TipsEnDis, a_TipsHS, n), F_DestroyTriggerstringTips(n)))
}
ini_TTCn := 2
Step("search window", F_Searching)
SearchBy(Option)	;1 = triggerstring, 2 = hotstring, 3 = library
{
	local Text := [SubStr(a_Triggerstring[1], 1, 2), SubStr(a_Hotstring[1], 2, 4), "Circled"][Option], n := 0, value
	V1_Gui("HS3Search: Default")	;as in events of this window
	V1_GuiControl("", IdSearchE1, Text), V1_GuiControl("", [IdSearchR1, IdSearchR2, IdSearchR3][Option], 1), F_SearchPhrase()
	for value in [a_Triggerstring, a_Hotstring, a_Library][Option]
		n += Option = 1 ? InStr(value, Text) = 1 : InStr(value, Text) > 0
	Expect(V1_LV_GetCount(), n), Expect(n > 0, 1), Expect(InStr(V1_LV_GetText(1, 1), Text) > 0, 1)
	return "[" Text "] " n " rows"
}
loop 3
	Step("search by option " A_Index, SearchBy.Bind(A_Index))
SearchKeys()	;keys of the search window: from the text to options and between them
{
	V1_Gui("HS3Search: Default"), V1_GuiControl("", IdSearchE1, "Circled"), V1_GuiControl("", IdSearchR2, 1), V1_GuiControl("Focus", IdSearchR2)
	T_V1.Default := "1", HK24_Right(), Expect(V1_GuiControlGet("", IdSearchR3), 1), Expect(V1_LV_GetCount() > 40, 1)
	T_V1.Default := "1", HK25_Left(), Expect(V1_GuiControlGet("", IdSearchR2), 1)
	V1_GuiControl("", IdSearchR1, 1), V1_GuiControl("", IdSearchE1, "")
}
Step("search: keys right and left", SearchKeys)
Step("search close", HS3SearchGuiEscape)
Step("keys F2 and F5", () => (SelectLibrary("AcademicDegrees"), T_V1.Default := "1", HK30_F2(), Expect(V1_LV_GetNext() > 0, 1), T_V1.Default := "1", HK35_F5(), Expect(V1_LV_GetCount(), 0), SelectLibrary("AcademicDegrees")))
Step("about", F_GuiAbout), Step("about close", MyAboutGuiClose)
Step("version window", F_GuiVersionUpdate), Step("version close", VersionUpdateGuiEscape)
Step("events", F_GuiEvents), Step("events close", GuiEventsGuiClose)
Step("styling", () => F_EventsStyling("x", 1, "Configuration")), Step("styling close", EventsStylingGuiClose)
Step("clipboard delay", F_GuiHSdelay), Step("clipboard delay close", HSDelGuiEscape)
Step("add library window", F_GuiAddLibrary), Step("add library close", ALibGuiEscape)
MoveWindow()	;one column, as wide as the list; the longest name is visible
{
	local Long := "WWWWWWWWWWWWWWWWWWWW_WWWWWWWWWWWWWWWWWWWW.csv", W, ListW, H, X, WinW, Content := 0
	ini_LoadLib[Long] := 1
	try
	{
		F_MoveList(), V1_Gui("MoveLibs: Default")
		Expect(V1_LV_GetCount("Column"), 1, "columns"), Expect(V1_LV_GetNext(), 1, "selected"), Expect(V1_LV_GetText(V1_LV_GetCount()), Long, "the last row")
		W := SendMessage(0x101D, 0, 0, IdMoveLibs_LV), WinGetClientPos(, , &ListW, &H, IdMoveLibs_LV)	;LVM_GETCOLUMNWIDTH
		Expect(ListW - W < 4 and W <= ListW, 1, "column " W " list " ListW)
		SendMessage(0x101E, 0, -1, IdMoveLibs_LV), Content := SendMessage(0x101D, 0, 0, IdMoveLibs_LV)	;LVM_SETCOLUMNWIDTH, LVSCW_AUTOSIZE
		Expect(Content <= ListW, 1, "content " Content " list " ListW)
		ControlGetPos(&X, , &W, , IdMoveLibs_B2), WinGetClientPos(, , &WinW, , MoveLibsHwnd)
		Expect(X + W <= WinW, 1, "button Cancel is in the window")
	}
	finally
		ini_LoadLib.Delete(Long), MoveLibsGuiCancel()
	return "list " ListW "x" H ", content " Content ", window " WinW
}
Step("move window", MoveWindow)
Step("intro", F_GuiShowIntro), Step("intro close", ShowIntroGuiClose)
Step("header edit", F_EditLibHeader), Step("header close", LibHeaderGuiEscape)
Step("header show", F_ShowLibHeader)
Statistics()
{
	global	AppStartTime, T_Messages
	local	Old := AppStartTime, Before := v_LogCounter
	Expect(ini_THLog, 0), Fire(":*Z:akpia/", "tekst", "SI", "akpia/"), Expect(v_LogCounter, Before + 1), MenuKeys("<0>one {+}", "MSI", "1"), Expect(v_LogCounter, Before + 2), F_RunApplication("x.exe", false, "R"), Expect(v_LogCounter, Before + 3)
	AppStartTime := DateAdd(A_Now, -65, "Minutes"), T_Messages := InfoWindow("Application statistics", F_AppStats), Expect(InStr(T_Messages, "Number of triggered hotstrings: " Before + 3) > 0, 1, T_Messages), Expect(InStr(T_Messages, "running for: 1 h and 5 min.") > 0, 1, T_Messages), AppStartTime := Old
}
Step("statistics", Statistics)
Step("built-in list", F_InternalHot)
Step("small window", F_ToggleRightColumn), Step("full window", F_ToggleRightColumn)
Step("clear in the small window", () => (SelectLibrary("AcademicDegrees"), Expect(Counters()[1] > 0, 1), F_ToggleRightColumn(), CounterRule(), F_Clear(), CounterRule(), F_ToggleRightColumn(), CounterRule(), SelectLibrary("AcademicDegrees")))
Step("sandbox", F_ToggleSandbox), Step("sandbox back", F_ToggleSandbox)
Step("save position", F_SaveGUIPos)

Fire(Name, Text, Fun, Typed, EndChar := "")	;calls the same function as AutoHotkey does if hotstring is recognized
{
	global
	T_Sent := "", v_InputString := Typed, T_ThisHotkey := Name, T_EndChar := EndChar, T_Clipboard := "before"
	F_SimpleOutput.Bind(Text, false, Fun)(Name)
	T_ThisHotkey := "", T_EndChar := ""
	return T_Sent
}
EndCharacters()	;with option B0 it is already on the screen: "anything.ahk," gave two commas
{
	local Fun
	F_AddToTables(-1, "AcademicDegrees", "ZB0?", ".zzx", "SI", "En", "", ""), F_AddToTables(-2, "AcademicDegrees", "Z", "zzy", "SI", "En", "", "")
	try
		for Fun in ["SI", "SE", "SP", "SR", "CL", "S1", "S2"]
		{
			Expect(RegExReplace(Fire(":ZB0?:.zzx", "", Fun, ".zzx,", ","), "<\d>"), "", Fun " exception")
			Expect(RegExReplace(Fire(":ZB0?:.zzx", "XY", Fun, ".zzx,", ","), "<\d>|\{Raw\}"), Fun = "CL" ? "^v[XY]" : "XY", Fun " B0")
			Expect(RegExReplace(Fire(":Z:zzy", "XY", Fun, "zzy,", ","), "<\d>|\{Raw\}"), Fun = "CL" ? "^v[XY,]" : Fun = "S1" ? "X,Y," : "XY,", Fun " text")
		}
	finally
		F_RemoveFromTables(F_KeyOfId(-2)), F_RemoveFromTables(F_KeyOfId(-1))
}
Step("output: EndChar only once", EndCharacters)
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
MenuShows(Fun := "MSI", Text := "one {+}¦two``nx¦three")
{
	global
	T_Sent := "", T_Clipboard := "before", v_InputString := "x/"
	F_HMenu_Output.Bind(Text, false, Fun)(":*Z:x/")
	return Fun = "MSI" ? HMenuAHKHwnd : HMenuCLIHwnd
}
MenuKeys(Expected, Fun, Keys*)	;the same functions as called by hotkeys 1 to 7, Tab, Enter etc.
{
	local Hwnd := MenuShows(Fun), Key
	for Key in Keys
		F_HMenu_Keyboard(Fun, Key), Sleep(60)
	Expect(T_Sent, Expected, "sent"), Expect(DllCall("IsWindow", "Ptr", Hwnd), Expected = "" ? 1 : 0, "menu exists"), Expect(T_Clipboard, "before", "clipboard")
	V1_Gui("HMenuAHK: Destroy"), V1_Gui("HMenuCLI: Destroy")
}
Step("menu: content", () => (MenuShows(), Expect(V1_ControlGet("List", "", "", "ahk_id" Id_LB_HMenu), "1. one {+}`n2. two``nx`n3. three"), Expect(V1_GuiControlGet("", Id_LB_HMenu), "1. one {+}")))
Step("menu: keys 1, 2, 3", () => (MenuKeys("<0>one {+}", "MSI", "1"), MenuKeys("<0>two`nx", "MSI", "2"), MenuKeys("<0>three", "MSI", "3")))
Step("menu: key without position", () => (MenuKeys("", "MSI", "4"), MenuKeys("", "MSI", "MButton"), MenuKeys("<0>three", "MSI", "7", "3")))
Step("menu: Enter", () => (MenuKeys("<0>one {+}", "MSI", "Enter"), MenuKeys("<0>two`nx", "MSI", "Down", "Enter"), MenuKeys("<0>three", "MSI", "Tab", "Tab", "Tab", "Enter"), MenuKeys("<0>one {+}", "MSI", "Down", "Up", "+Tab", "Enter"), MenuKeys("<0>two`nx", "MSI", "WheelDown", "WheelDown", "WheelUp", "Enter")))
Step("menu: old position is not remembered", () => (MenuKeys("", "MSI", "Down"), MenuKeys("<0>one {+}", "MSI", "Enter"), MenuKeys("<0>three", "MSI", "Down", "3"), MenuKeys("<0>one {+}", "MSI", "Enter")))
Step("menu: clipboard", () => (MenuKeys("<0>^v[one {+}]", "MCL", "1"), MenuKeys("<0>^v[two`nx]", "MCL", "Down", "Enter"), MenuKeys("", "MCL", "5")))
StaticKeys(Expected, Keys*)	;the same menu in the static window (style 4)
{
	global
	local Key
	ini_TTCn := 4, F_GuiTrigTipsMenuDefC4()
	try
	{
		T_Sent := "", v_InputString := "x/"
		F_HMenu_Output.Bind("one {+}¦two``nx¦three", false, "MSI")(":*Z:x/")
		for Key in Keys
			F_StaticMenu_Keyboard(false, Key), Sleep(60)
		Expect(T_Sent, Expected, "sent"), Expect(V1_GuiControlGet("", IdTT_C4_LB4), Expected = "" ? "1. one {+}" : "", "content of the list")
	}
	finally
		V1_Gui("TT_C4: Destroy"), ini_TTCn := 2
}
Step("menu: static window", () => (StaticKeys("<0>one {+}", "1"), StaticKeys("<0>three", "3"), StaticKeys("", "4"), StaticKeys("<0>two`nx", "Down", "Enter"), StaticKeys("<0>one {+}", "~Enter")))
Step("menu: static window, number typed in other window", () => StaticKeys("", "~1"))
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
Step("menus: tips of library off, definitions stay", () => (Set("V1_A_ThisMenuItem", "AcademicDegrees.csv"), F_ToggleLibraryTips(), a_Combined.Length " count " Count()))
Step("menus: tips of library on", () => (Set("V1_A_ThisMenuItem", "AcademicDegrees.csv"), F_ToggleLibraryTips(), Expect(a_Combined.Length, a_Id.Length), Count()))
Step("menus: library off", () => (Set("V1_A_ThisMenuItem", "AcademicDegrees.csv"), F_ToggleLibrary(), Count()))
Step("menus: library on", () => (Set("V1_A_ThisMenuItem", "AcademicDegrees.csv"), F_ToggleLibrary(), Count()))
Step("suspend tips", () => (F_SuspendAllTips("toggle", true), F_SuspendAllTips("toggle", true)))
Active()	;number of active hotstrings
{
	local n := 0, Trigger, State
	for Trigger, State in T_States
		n += State
	return n
}
Ticks()	;of F10 and F11 in the menu of the system tray and in the menu Application, e.g. "x- x-": hotstrings work, tips are switched off
{
	local Out := "", M, Item, Text := Buffer(1024), State
	for M in [A_TrayMenu, T_V1.Menus["AppSubmenu"]]
	{
		Out .= A_Index = 1 ? "" : " "
		for Item in ["Hotstrings active`tF10", "Triggerstring tips active`tF11"]
		{
			State := "?"
			loop DllCall("GetMenuItemCount", "Ptr", M.Handle)
			{
				DllCall("GetMenuStringW", "Ptr", M.Handle, "UInt", A_Index - 1, "Ptr", Text, "Int", 500, "UInt", 0x400)
				if (StrGet(Text, "UTF-16") = Item)
					State := DllCall("GetMenuState", "Ptr", M.Handle, "UInt", A_Index - 1, "UInt", 0x400, "UInt") & 8 ? "x" : "-"
			}
			Out .= State
		}
	}
	return Out
}
InMainWindow(Fn)	;hotkey limited to one window: its thread passes the limit to Hotstring(), so existing definitions are not found
{
	local key := 0, Found := 0, Checked := 0
	HotIfWinExist("ahk_id 1")
	try
		Fn()
	HotIfWinExist("ahk_id 1")
	for key in a_Id	;definition limited to the window must not be created
	{
		if (a_EnableDisable[key] != "En" or !RegExMatch(a_Triggerstring[key], "^\w+$") or a_Options[key] ~= "[C?]")
			continue
		try
			Hotstring("::" a_Triggerstring[key], , "Off"), Found++
		if (++Checked = 30)
			break
	}
	HotIf()
	Expect(Checked > 9, 1), Expect(Found, 0, "definitions limited to the main window")
}
SuspendState(What, Hotstrings, Tips, MenuTicks)
{
	Expect(Active(), Hotstrings, What ", hotstrings"), Expect((ini_OHTtEn ? 1 : 0) (ini_UHTtEn ? 1 : 0) (ini_TTTtEn ? 1 : 0), Tips, What ", tips"), Expect(Ticks(), MenuTicks, What ", ticks")
}
SuspendAll()	;F10 and F11 in both windows
{
	local n := Active()
	Expect(n > 100, 1), SuspendState("start", n, "111", "xx xx")
	loop 2
	{
		HK40_F11(), SuspendState("F11 off", n, "000", "x- x-"), HK40_F11(), SuspendState("F11 on", n, "111", "xx xx")
		InMainWindow(HK39_F10), SuspendState("F10 off", 0, "000", "-- --"), Expect(V1_GuiControlGet("Enabled", F_WhichGui() = "HS3" ? IdEdit1 : IdEdit1b), 0)
		InMainWindow(HK39_F10), SuspendState("F10 on", n, "111", "xx xx"), Expect(V1_GuiControlGet("Enabled", F_WhichGui() = "HS3" ? IdEdit1 : IdEdit1b), 1)
		F_ToggleRightColumn()
	}
	HK40_F11(), HK39_F10(), SuspendState("F11, F10", 0, "000", "-- --"), HK39_F10(), SuspendState("F11, F10, F10", n, "111", "xx xx")
	HK40_F11(), SuspendState("F11 after F10", n, "000", "x- x-"), HK40_F11(), SuspendState("F11 again", n, "111", "xx xx")
	HK39_F10(), HK40_F11(), SuspendState("F10, F11", 0, "111", "-x -x"), HK39_F10(), SuspendState("F10, F11, F10", n, "111", "xx xx")
	F_SuspendTipsAndHotkeys("disable"), SuspendState("hsdisable/", 0, "000", "-- --"), HK39_F10(), SuspendState("hsdisable/, F10", n, "111", "xx xx")
	F_SuspendTipsAndHotkeys("enable"), SuspendState("hsenable/", n, "111", "xx xx"), Expect(V1_GuiControlGet("Enabled", IdEdit1), 1), Expect(V1_GuiControlGet("Enabled", IdEdit1b), 1)
	HK40_F11(), F_ToggleTt(), SuspendState("F11, tips switched on by shortcut", n, "111", "xx xx")
	global ini_UHTtEn := false
	HK40_F11(), HK40_F11(), SuspendState("tips switched off in configuration", n, "101", "xx xx"), HK39_F10(), HK39_F10(), SuspendState("the same, F10", n, "101", "xx xx")
	ini_UHTtEn := true
	F_ToggleTt(), SuspendState("triggerstring tips switched off by shortcut", n, "110", "x- x-"), HK39_F10(), HK39_F10(), SuspendState("the same, F10, F10", n, "110", "x- x-")
	HK40_F11(), SuspendState("the same, F11", n, "111", "xx xx"), HK40_F11(), HK40_F11(), SuspendState("F11, F11", n, "111", "xx xx"), F_ToggleTt(), F_ToggleTt()
	HK39_F10(), F_ToggleRightColumn(), HK39_F10(), Expect(V1_GuiControlGet("Enabled", IdEdit1), 1, "right column"), Expect(V1_GuiControlGet("Enabled", IdEdit1b), 1, "right column"), F_ToggleRightColumn()
	return n " hotstrings"
}
Step("F10: hotstrings off and on again", SuspendAll)
MenuItems(M)
{
	local Out := [], Text := Buffer(1024)
	loop DllCall("GetMenuItemCount", "Ptr", M.Handle)
		DllCall("GetMenuStringW", "Ptr", M.Handle, "UInt", A_Index - 1, "Ptr", Text, "Int", 500, "UInt", 0x400), Out.Push(StrGet(Text, "UTF-16"))
	return Out
}
Menus()	;no menu has the same item twice, positions of the menu Libraries
{
	local Name, M, Item, Seen, Items, i
	loop 3
	{
		for Name, M in T_V1.Menus
		{
			Seen := Map()
			for Item in MenuItems(M)
			{
				if (Item != "" and Seen.Has(Item))
					throw Error("menu " Name ": [" Item "] is doubled", -1)
				Seen[Item] := true
			}
		}
		Items := MenuItems(T_V1.Menus["LibrariesSubmenu"])
		for i, Item in [TransA["Enable/disable libraries"], TransA["Enable/disable triggerstring tips"], "", TransA["Visit public libraries webpage"]]
			Expect(Items[i], Item, "position " i)
		Expect(MenuItems(T_V1.Menus["EnDisLib"]).Length, ini_LoadLib.Count), Expect(MenuItems(T_V1.Menus["ToggleLibTrigTipsSubmenu"]).Length, ini_ShowTipsLib.Count)
		F_RefreshLibraries()
	}
	for Item in MenuItems(T_V1.Menus["Submenu1Shortcuts"])
		Expect(InStr(Item, "~"), 0, Item)
	Expect(F_ParseHotkey("~^#c", "space"), "Ctrl+Win+C"), Expect(F_ParseHotkey("~#z", "space"), "Win+Z"), Expect(F_ParseHotkey("~#z"), "Win+Z"), Expect(F_ParseHotkey("none", "space"), "None")
}
Step("menus: items", Menus)
Shortcut(Text, Variable, Default, New, Win, Tilde, Shown)	;change of one shortcut in its window, then back to the default one
{
	local Item, Setting := SubStr(Variable, 5), Full := (Tilde ? "~" : "") (Win ? "#" : "") New
	for Item in MenuItems(T_V1.Menus["Submenu1Shortcuts"])
		if (InStr(Item, Text) = 1)
			break
	V1_SetVar("V1_A_ThisMenuItem", Text "`t" F_ParseHotkey(Default, "space")), V1_SetVar("V1_A_Gui", "HS3"), F_GuiShortDef(V1_A_ThisMenuItem)
	V1_GuiControl("", IdShortDefH1, New), F_ShortcutChosen(IdShortDefH1), V1_GuiControl("", IdShortDefCB1, Win), V1_GuiControl("", IdShortDefCB2, Tilde), F_ShortDefB1_SaveHotkey()
	Expect(%Variable%, Full), Expect(V1_IniRead(ini_HADConfig, "Configuration", Setting), Full), Expect(InMenu(Text "`t" Shown), 1, "menu"), Expect(T_Keys.Get(StrReplace(Full, "~"), 0), 1, "new one is active")
	if (Default != "none")
		Expect(T_Keys[StrReplace(Default, "~")], 0, "old one is not active")
	V1_SetVar("V1_A_ThisMenuItem", Text "`t" Shown), F_GuiShortDef(V1_A_ThisMenuItem), F_ShortDefB2_RestoreHotkey()
	Expect(%Variable%, Default), Expect(T_Keys[StrReplace(Full, "~")], 0, "after restoring"), Expect(InMenu(Text "`t" F_ParseHotkey(Default, "space")), 1, "menu after restoring")
	if (Default != "none")
		Expect(T_Keys[StrReplace(Default, "~")], 1, "default one is active again")
}
InMenu(Item)
{
	local One
	for One in MenuItems(T_V1.Menus["Submenu1Shortcuts"])
		if (One = Item)
			return 1
	return 0
}
Step("shortcut: main window", () => Shortcut(TransA["Call Graphical User Interface"], "ini_HK_Main", c_dHK_CallGUI, "+^!F7", 0, 0, "Shift+Ctrl+Alt+F7"))
Step("shortcut: clipboard", () => Shortcut(TransA["Copy clipboard content into `"Enter hotstring`""], "ini_HK_IntoEdit", c_dHK_CopyClip, "^!F7", 1, 1, "Win+Ctrl+Alt+F7"))
Step("shortcut: undo", () => Shortcut(TransA["Undo the last hotstring"], "ini_HK_UndoLH", c_dHK_UndoLH, "^!F8", 0, 1, "Ctrl+Alt+F8"))
ShortcutMenu()	;words of the user: 'Toggle triggerstring tips' should be removed, 'Key to trigger definition' should be moved here
{
	local Item, Names := "", All := ""
	for Item in MenuItems(T_V1.Menus["Submenu1Shortcuts"])
		Names .= "|" RegExReplace(Item, "`t.*")
	Expect(Names, "|Call Graphical User Interface|Copy the content of the clipboard into `"Enter hotstring`"|Undo the last hotstring|Key to trigger definition", "shortcuts")
	for Item in MenuItems(T_V1.Menus["Configuration"])
		All .= "|" Item
	Expect(InStr(All, "Key to trigger definition"), 0, "it is not in the menu Configuration any more")
}
Step("shortcuts: menu", ShortcutMenu)
TriggerKey(New, Shown, Win := 0, Tilde := 0)	;any key of the keyboard
{
	global
	ini_RWin_EndChar := false, ini_HK_TriggerDef := "none", F_UseShortcut("TriggerDef", "~RWin")
	Shortcut("Key to trigger definition", "ini_HK_TriggerDef", c_dHK_TriggerDef, New, Win, Tilde, Shown), Expect(ini_RWin_EndChar, 1, "default one again")
}
Step("key to trigger a definition: F8", () => TriggerKey("F8", "F8")), Step("key to trigger a definition: Pause", () => TriggerKey("Pause", "PAUSE", 0, 1)), Step("key to trigger a definition: Win + Alt + D", () => TriggerKey("!d", "Win+Alt+D", 1))
OpenShortcut(Text, Variable) => (V1_SetVar("V1_A_ThisMenuItem", Text "`t" F_ParseHotkey(%Variable%, "space")), V1_SetVar("V1_A_Gui", "HS3"), F_GuiShortDef(V1_A_ThisMenuItem))
TriggerKeyWindow()
{
	global
	local Name := "Key to trigger definition"
	Expect(ini_HK_TriggerDef, "~RWin"), OpenShortcut(Name, "ini_HK_TriggerDef"), Expect(V1_GuiControlGet("", IdShortDefCB6), 1, "Right Windows Key is chosen"), Expect(V1_GuiControlGet("Visible", IdShortDefCB6), 1), Expect(InStr(ControlGetText(IdShortDefT3), "Right Windows Key") > 0, 1)
	F_ShortDefB1_SaveHotkey(), Expect(ini_HK_TriggerDef, "~RWin", "nothing was changed"), Expect(T_Keys.Get("RWin", 0), 1)
	OpenShortcut(Name, "ini_HK_TriggerDef"), V1_GuiControl("", IdShortDefCB6, 0), F_ShortDefB1_SaveHotkey(), Expect(ini_HK_TriggerDef, "none", "switched off"), Expect(ini_RWin_EndChar, 0), Expect(T_Keys["RWin"], 0), Expect(Saved("Configuration", "HK_TriggerDef"), "none"), Expect(InMenu(Name "`tNone"), 1)
	OpenShortcut(Name, "ini_HK_TriggerDef"), V1_GuiControl("", IdShortDefH1, "^F8"), Told("Ctrl cannot be used here", F_ShortDefB1_SaveHotkey), Expect(ini_HK_TriggerDef, "none", "Ctrl: not accepted"), Expect(IsShown(ShortDefHwnd), 1, "another key can be chosen")
	V1_GuiControl("", IdShortDefH1, "F8"), Press(IdShortDefCB6), Expect(V1_GuiControlGet("", IdShortDefH1), "", "the box cancels the field"), Press(IdShortDefCB3), Expect(V1_GuiControlGet("", IdShortDefCB6), 0, "the box cancels another box"), V1_GuiControl("", IdShortDefH1, "F8"), F_ShortcutChosen(IdShortDefH1), Expect(V1_GuiControlGet("", IdShortDefCB3), 0, "the field cancels the box")
	V1_GuiControl("", IdShortDefCB6, 1), Told("cannot be combined", F_ShortDefB1_SaveHotkey), Expect(ini_HK_TriggerDef, "none", "two keys"), V1_GuiControl("", IdShortDefCB6, 0)
	V1_GuiControl("", IdShortDefH1, "z"), V1_GuiControl("", IdShortDefCB1, 1), Told("already used", F_ShortDefB1_SaveHotkey), Expect(ini_HK_TriggerDef, "none", "Win + Z belongs to undo"), Expect(T_Keys["#z"], 1, "undo still works"), ShortDefGuiEscape()
	OpenShortcut("Undo the last hotstring", "ini_HK_UndoLH"), Expect(V1_GuiControlGet("Visible", IdShortDefCB6), 0, "only for this function"), Expect(V1_GuiControlGet("", IdShortDefH1), "z", "present key is displayed"), ShortDefGuiEscape()
	OpenShortcut(Name, "ini_HK_TriggerDef"), F_ShortDefB2_RestoreHotkey(), Expect(ini_HK_TriggerDef, "~RWin", "default"), ShortDefGuiEscape(), F_UseShortcut("TriggerDef", "none")
}
Step("key to trigger a definition: window", TriggerKeyWindow)
OldSetting()	;Config.ini of version 4.1.0 and older: only yes or no
{
	global
	local Value, Expected
	for Value, Expected in Map("1", "~RWin", "0", "none")
		V1_IniDelete(ini_HADConfig, "Configuration", "HK_TriggerDef"), ini_RWin_EndChar := Value, F_LoadTriggerKey(), Expect(ini_HK_TriggerDef, Expected, "RWin_EndChar=" Value), Expect(Saved("Configuration", "HK_TriggerDef"), Expected), Expect(ini_RWin_EndChar + 0, Value + 0)
}
Step("key to trigger a definition: setting of an older version", OldSetting)
PublicLibraries()	;answer of GitHub
{
	local L := F_PublicLibrariesFrom('[{"name": "Forms\u0026Frameworks.csv","path": "x","size": 12,"_links": 1,"download_url": "https://x/Forms%26Frameworks.csv","type": "file"},{"name": "README.md","size": 5,"download_url": "https://x/README.md"},{"name": "..\\\\a.csv","size": 1,"download_url": "https://x/a.csv"},{"name":"B.csv","size":3,"download_url":"https://x/B.csv"}]')
	Expect(L.Length, 2), Expect(L[1].Name "|" L[1].Size "|" L[1].Url, "Forms&Frameworks.csv|12|https://x/Forms%26Frameworks.csv"), Expect(L[2].Name, "B.csv"), Expect(F_PublicLibrariesFrom("<html>404</html>").Length, 0)
}
Step("public libraries: list of files", PublicLibraries)
; - - - - automatic update. Words of the user: "Automatic update. Please proceed with it", described as: one click, the new version is downloaded, checked, the old one is kept, the application starts again. Replacement of files: Test_Updater.ahk
T_Server := "9.9.9", T_Updates := "", T_UpdateResult := "", T_IsGitCopy := false
T_Updater.DefineProp("Latest", {Call: (*) => T_Server}), T_Updater.DefineProp("IsGit", {Call: (*) => T_IsGitCopy}), T_Updater.DefineProp("Update", {Call: (This, Version, Target, Name) => (Set("T_Updates", T_Updates Version "|" Target "|" Name), T_UpdateResult)})
TryUpdate(Server, Answer, Result := "", IsGitCopy := false)	;button "Update now"; returns messages
{
	global
	T_Server := Server, T_Answer := Answer, T_UpdateResult := Result, T_IsGitCopy := IsGitCopy, T_Updates := "", T_Messages := "", F_GuiVersionUpdate(), Press(IdVerUpdDownload), T_Answer := "Yes", VersionUpdateGuiClose()
	return T_Messages
}
UpdateNow()
{
	global
	local Text := TryUpdate("9.9.9", "Yes")
	Expect(T_Updates, "9.9.9|" A_ScriptDir "|HotstringsV2.ahk"), Expect(InStr(Text, "9.9.9") > 0 and InStr(Text, AppVersion) > 0 and InStr(Text, "Previous version") > 0 and InStr(Text, "stay unchanged") > 0, 1, Text), Expect(Saved("Configuration", "UpdatedFrom"), AppVersion)
	T_Messages := "", F_TellAfterUpdate(), Expect(InStr(T_Messages, "from version " AppVersion) > 0, 1, "the first start of the new version: " T_Messages), T_Messages := "", F_TellAfterUpdate(), Expect(T_Messages, "", "only once")
}
Step("update: Yes", UpdateNow)
Step("update: No", () => (TryUpdate("9.9.9", "No"), Expect(T_Updates, ""), Expect(V1_IniRead(ini_HADConfig, "Configuration", "UpdatedFrom", A_Space), "")))
Step("update: this is the newest version", () => (Expect(InStr(TryUpdate(AppVersion, "Yes"), "newest") > 0, 1), Expect(T_Updates, ""), Expect(InStr(TryUpdate("1.0.0", "Yes"), "newest") > 0, 1, "older one on the server"), Expect(T_Updates, "")))
Step("update: no Internet", () => (Expect(InStr(TryUpdate("", "Yes"), "could not be checked") > 0, 1), Expect(T_Updates, "")))
Step("update: copy made with Git", () => (Expect(InStr(TryUpdate("9.9.9", "Yes", , true), "Git") > 0, 1), Expect(T_Updates, "")))
Step("update: problem", () => (Expect(InStr(TryUpdate("9.9.9", "Yes", "reason of the problem"), "was not updated") > 0, 1), Expect(InStr(T_Messages, "reason of the problem") > 0, 1), Expect(V1_IniRead(ini_HADConfig, "Configuration", "UpdatedFrom", A_Space), "")))
Step("update: information at startup", () => (Set("T_Server", "9.9.9", "T_Messages", ""), F_VerUpdCheckServ("OnStartUp"), Expect(InStr(T_Messages, "9.9.9") > 0, 1), Set("T_Server", "1.0.0", "T_Messages", ""), F_VerUpdCheckServ("OnStartUp"), Expect(T_Messages, "", "older version on the server")))
Language()	;translated copy of English.txt
{
	global	ini_Language, TransA
	local	Old := TransA["Search (F3)"], Dir := v_ScriptDir "\Languages\", Text := RegExReplace(FileRead(Dir "English.txt", "UTF-8"), "m)^(Search \(F3\)\s*=\s*).*$", "$1Szukaj ż (F3)", &Count)
	Expect(Count > 0, 1), FileOpen(Dir "Polski.txt", "w", "UTF-8").Write(Text), V1_SetVar("V1_A_ThisMenuItem", "Polski.txt")
	Told("The language of the application has been changed to: Polski", F_ChangeLanguage), Expect(V1_IniRead(ini_HADConfig, "GraphicalUserInterface", "Language"), "Polski.txt")
	F_CheckCreateLanguageTxt("Polski.txt"), Expect(TransA["Search (F3)"], "Szukaj ż (F3)")
	V1_IniWrite("English.txt", ini_HADConfig, "GraphicalUserInterface", "Language"), ini_Language := "English.txt", TransA["Search (F3)"] := Old	;the application is restarted after a change of language
}
Step("change of language", Language)
Step("output: Run", () => Told("RUN C:\Windows\notepad.exe", () => F_RunApplication("C:\Windows\notepad.exe", false, "R")))
Step("help of AutoHotkey 2", () => Told("https://www.autohotkey.com/docs/v2/Hotstrings.htm", F_GuiAboutLink2))
Step("log", () => (F_MenuLog("enable"), Expect(ini_THLog, 1), Fire(":*Z:akpia/", "tekst", "SI", "akpia/"), F_ViewCurrentLog()))
ExportImport(Fn, First)	;export to .ahk and import back
{
	local File := ini_HADL "\ExportedLibraries\AcademicDegrees.ahk", Script, Item, Old := "", New := ""
	SelectLibrary("AcademicDegrees"), V1_SetVar("T_File", ini_HADL "\AcademicDegrees.csv"), Told("The library has been exported", Fn), Script := FileRead(File, "UTF-8")
	Expect(InStr(Script, "#Requires AutoHotkey v2.0") > 0, 1), Expect(InStr(Script, "#NoEnv"), 0), Expect(InStr(Script, First) > 0, 1, First), Expect(T_V1.Guis.Has("Export"), 0), Expect(WinGetStyle(HS3GuiHwnd) & 0x8000000, 0, "main window is enabled")
	FileMove(File, A_ScriptDir "\Back.ahk", 1), V1_SetVar("T_File", A_ScriptDir "\Back.ahk"), Told("The library has been imported", F_ImportLibrary)
	for Item in o_Store.Definitions("AcademicDegrees")
		Old .= Item.Trigger "|" StrSplit(Item.Hotstring, "¦")[1] "|" Item.Comment "`n"
	for Item in o_Store.Definitions("Back")
		New .= Item.Trigger "|" Item.Hotstring "|" RegExReplace(Item.Comment, "\s*;" TransA["Warning, code generated automatically for definitions based on menu, see documentation of Hotstrings application for further details."]) "`n"
	Expect(New, Old), SelectLibrary("Back"), F_DelLibByButton(), SelectLibrary("AcademicDegrees")
}
Step("export static, import", ExportImport.Bind(F_ExportLibraryStatic, "`n:*Z:"))
Step("export dynamic, import", ExportImport.Bind(F_ExportLibraryDynamic, "`nHotstring(`":*Z:"))
Skipped()	;user knows what was not imported
{
	local F := FileOpen(A_ScriptDir "\Functions.ahk", "w", "UTF-8")
	F.Write(":*:zzok/::text`r`n:*:zzfn/::{`r`n	MsgBox(1)`r`n}`r`n"), F.Close(), V1_SetVar("T_File", A_ScriptDir "\Functions.ahk")
	Told("The library has been imported", F_ImportLibrary, ":*:zzfn/::{"), Expect(o_Store.Definitions("Functions").Length, 1), SelectLibrary("Functions"), F_DelLibByButton()
}
Step("import: functions are reported", Skipped)
WithoutBom()
{
	local F := FileOpen(A_ScriptDir "\NoBom.ahk", "w", "UTF-8-RAW")
	F.Write("#Requires AutoHotkey v2.0`n:*:zzbom/::Zażółć gęślą jaźń`n"), F.Close(), V1_SetVar("T_File", A_ScriptDir "\NoBom.ahk"), F_ImportLibrary()
	Expect(o_Store.Definitions("NoBom")[1].Hotstring, "Zażółć gęślą jaźń"), SelectLibrary("NoBom"), F_DelLibByButton(), SelectLibrary("AcademicDegrees")
}
Step("import: UTF-8 without BOM", WithoutBom)
Step("default configuration text", () => FileExist(ini_HADConfig) != "")
PressKey(Vk, Trigger)	;the same message as from the keyboard; in v2 F8 and Del did nothing at first
{
	local n := o_Store.Count()
	SelectRow(Trigger), V1_GuiControl("Focus", IdListView1), Sleep(50)
	SendMessage(0x100, Vk, 0, IdListView1), Sleep(150)
	return n - o_Store.Count()
}
SelectLibrary("AcademicDegrees")
Step("keys: F8 deletes", () => Expect(PressKey(0x77, "AA/"), 1))
Step("keys: Del deletes", () => Expect(PressKey(0x2E, "AS/"), 1))
Step("keys: F1 does not delete", () => Expect(PressKey(0x70, "BA/"), 0))
EnterInSearch()
{
	F_Searching(), V1_GuiControl("", IdSearchE1, "msc"), F_SearchPhrase(), Sleep(100)
	V1_Gui("HS3Search: Default"), V1_LV_Modify(1, "+Select +Focus"), V1_GuiControl("Focus", IdSearchLV1), Sleep(50)
	PostMessage(0x100, 0x0D, 0x1C0001, IdSearchLV1), Sleep(300)
	V1_Gui("HS3: Default"), Expect(V1_LV_GetText(V1_LV_GetNext(), 2), "msc"), Expect(WinExist("ahk_id" HS3SearchHwnd), 0)
}
Step("keys: Enter in the search window", EnterInSearch)
Layout(Width, Height)	;as described in README.md
{
	local L, T, B, S
	T_V1.Guis["HS3"].Gui.Show("w" Width " h" Height " NoActivate x-20000"), Sleep(150)
	L := V1_ControlPos("Pos", IdText10), T := V1_ControlPos("Pos", IdListView1), B := V1_ControlPos("Pos", IdButton5), S := V1_ControlPos("Pos", IdEdit10)
	return {Table: T, Sandbox: S, IsLeft: L.X < B.X, Label: V1_GuiControlGet("Visible", IdText10)}
}
Resizing()
{
	local Low, Wide, High, Small := Min(580, LeftColumnH + 10)	;height of the left column depends on fonts and scaling of the display
	if (!ini_Sandbox)
		F_ToggleSandbox()
	Low := Layout(900, Small), Wide := Layout(1300, Small), High := Layout(900, LeftColumnH + 250)
	Expect(Low.IsLeft, 0), Expect(High.IsLeft, 1), Expect(Wide.Table.W - Low.Table.W, 400), Expect(Wide.Sandbox.W, Wide.Table.W), Expect(High.Table.H > Low.Table.H, 1), Expect(High.Sandbox.H, Low.Sandbox.H)
	F_ToggleSandbox(), Low := Layout(900, Small), Expect(V1_GuiControlGet("Visible", IdEdit10), 0), Expect(Low.Label, 1), Expect(Low.IsLeft, 0), F_ToggleSandbox()
}
Step("window: resizing", Resizing)
LastLetter()	;it is sent through ShiftFunctions (level 2), so Shift can change it into a diacritic. T_Sent: <level>text
{
	global c_ShiftFunctions, T_Sent, v_Options
	local Old := c_ShiftFunctions, OldOptions := v_Options, T
	Sent(Text, Fun) => (T_Sent := "", F_SendIsOflag(Text, false, Fun), T_Sent)
	v_Options := "*", Expect(ini_SendLevel, 1)
	try
		for T in [["{BS}{U+0053}", "S2", "<1>{BS}{U+0053}", "<1>{BS}<2>{U+0053}"], ["by the way", "SI", "<0>by the way", "<0>by the wa<2>y"], ["USA", "SI", "<0>USA", "<0>US<2>{U+0041}"], ["M" Chr(0x15A), "SI", "<0>M" Chr(0x15A), "<0>M" Chr(0x15A)]
			, ["S", "SI", "<0>S", "<2>{U+0053}"], ["end", "S1", "<0>en<1>d", "<0>en<2>d"], ["{U+0021}", "S2", "<1>{U+0021}", "<1>{U+0021}"], ["^v", "SI", "<0>^v[" T_Clipboard "]", "<0>^v[" T_Clipboard "]"], ["<b></b>{left 4}", "SI", "<0><b></b>{left 4}", "<0><b></b>{left 4}"], ["abc", "SR", "<0>{Raw}abc", "<0>{Raw}abc"]]
			c_ShiftFunctions := Old, Expect(Sent(T[1], T[2]), T[3], "without ShiftFunctions"), c_ShiftFunctions := SubStr(A_ScriptName, 1, -4), Expect(Sent(T[1], T[2]), T[4], "with ShiftFunctions.ahk")
	finally
		c_ShiftFunctions := Old, v_Options := OldOptions
}
Step("last letter for ShiftFunctions", LastLetter)
