;Request 20: "when triggered, the menu is sorted according to previous usages. On selection, the respective timer is incremented, and the order is sorted again."
;Request 14: "a temporary library to be wiped each day/interval/startup/button on GUI". Words of the author: "Make it possible, but only after user will select such option in menu Configuration", "name it OneDayOnly".
SetControlDelay(-1), Step("main window", F_GUIInit)
Pick(Text, Option) => (SendMessage(0x111, Item(Item(T_V1.Menus["Configuration"].Handle, Text).Sub, Option).Id, 0, HS3GuiHwnd), T_Settle())	;as a click of the user
Ticks(Text, Options*)	;"parent option option..."
{
	local P := Item(T_V1.Menus["Configuration"].Handle, Text), Option, Out := P.Ticked
	for Option in Options
		Out .= " " Item(P.Sub, Option).Ticked
	return Out
}
; - - - - - - - - - - - - - - menus - - - - - - - - - - - - - -
global T_Clipboard := "before", Sorting := "Sort menu hotstrings by usage", Texts := "Bill of Materials¦Byte Order Mark¦Book of Mormon"
Open(Trigger := "bom/", Fun := "MSI", List := Texts)	;the triggerstring was typed: positions of the displayed menu
{
	Set("v_InputString", Trigger, "T_ThisHotkey", ":*Z:" Trigger), F_HMenu_Output(List, false, Fun, ":*Z:" Trigger), Sleep(40)
	return StrReplace(ControlGetItems2(Id_LB_HMenu), "`n", "|")
}
ControlGetItems2(Hwnd)
{
	local Text := "", Row
	for Row in ControlGetItems(Hwnd)
		Text .= (A_Index = 1 ? "" : "`n") Row
	return Text
}
Take(Key, Fun := "MSI")	;the user presses a key; returns what was written
{
	global T_Sent
	T_Sent := "", F_HMenu_Keyboard(Fun, Key), Sleep(40)
	return T_Sent
}
Defined := "1. Bill of Materials|2. Byte Order Mark|3. Book of Mormon"
Default()	;"only after user will select such option"
{
	Expect(Ticks(Sorting, "enable", "disable"), "0 0 1", "off by default"), Expect(Saved("Configuration", "MenuSortByUsage"), "0", "in the new Config.ini")
	loop 2
		Expect(Open(), Defined), Expect(InStr(Take("3"), "Book of Mormon") > 0, 1, T_Sent)
	Expect(Open(), Defined, "the order is constant"), Take("1"), Expect(o_MenuUse.Times("bom/").Count, 0, "nothing is counted")
}
Step("menu: off by default", Default)
Sorted()
{
	Pick(Sorting, "enable"), Expect(Ticks(Sorting, "enable", "disable"), "1 1 0"), Expect(Saved("Configuration", "MenuSortByUsage"), "1")
	Expect(Open(), Defined, "nothing was chosen yet"), Expect(InStr(Take("3"), "Book of Mormon") > 0, 1, T_Sent)
	Expect(Open(), "1. Book of Mormon|2. Bill of Materials|3. Byte Order Mark", "the chosen one is the first"), Expect(InStr(Take("1"), "Book of Mormon") > 0, 1, "1 writes the new first position: " T_Sent)
	Open(), Expect(InStr(Take("3"), "Byte Order Mark") > 0, 1, T_Sent), Open(), Take("3"), Expect(Open(), "1. Book of Mormon|2. Bill of Materials|3. Byte Order Mark", "2, 1 and 1 times: with the same number the order of the definition"), Take("2")
	Expect(o_MenuUse.Times("bom/")["Book of Mormon"] o_MenuUse.Times("bom/")["Byte Order Mark"] o_MenuUse.Times("bom/")["Bill of Materials"], "212")
}
Step("menu: sorted by usage", Sorted)
ArrowAndEnter()
{
	Open(), F_HMenu_Keyboard("MSI", "Down"), Sleep(60), Take("Enter"), Expect(Join2(o_MenuUse.Times("bom/")), "Bill of Materials:2 Book of Mormon:3 Byte Order Mark:1 ", "the second position")
}
Join2(M)
{
	local k, n, Text := ""
	for k, n in M
		Text .= k ":" n " "
	return Text
}
Step("menu: arrow and Enter", ArrowAndEnter)
Step("menu: capital letters and the clipboard", () => (Open("BOM/", "MCL", "one¦two"), Expect(InStr(Take("2", "MCL"), "[TWO]") > 0 or InStr(T_Sent, "[two]") > 0, 1, T_Sent), Expect(Open("BOM/", "MCL", "one¦two"), "1. two|2. one"), Take("1", "MCL"), Expect(o_MenuUse.Times("bom/").Count, 3, "another triggerstring")))
Step("menu: the same position twice and a position with a constant", () => (Expect(Open("x/", , "a¦b¦b¦A_Tab"), "1. a|2. b|3. b|4. A_Tab"), Take("4"), Expect(SubStr(Open("x/", , "a¦b¦b¦A_Tab"), 1, 8), "1. A_Tab"), Take("3"), Expect(Open("x/", , "a¦b¦b¦A_Tab"), "1. b|2. b|3. A_Tab|4. a", "b and A_Tab: once each"), Take("1")))
Cancelled()	;Esc: nothing was chosen
{
	local Before := Join2(o_MenuUse.Times("bom/"))
	Open(), HK95_Esc(), Sleep(40), V1_Gui("HMenuAHK: Destroy"), Expect(Join2(o_MenuUse.Times("bom/")), Before)
}
Step("menu: cancelled", Cancelled)
Counted()	;all choices together
{
	local k, n, All := 0
	for k, n in o_MenuUse.Times("bom/")
		All += n
	return All
}
StaticWindow()	;the same in the static window
{
	local Old := ini_TTCn, All := Counted(), Text
	Set("ini_TTCn", 4), F_GuiTrigTipsMenuDefC4(), Sleep(60), Set("v_InputString", "bom/", "T_ThisHotkey", ":*Z:bom/"), F_HMenu_Output(Texts, false, "MSI", ":*Z:bom/"), Sleep(60), Text := StrReplace(ControlGetItems2(IdTT_C4_LB4), "`n", "|")
	Expect(SubStr(Text, 1, 3), "1. ", Text), Expect(InStr(Text, "3. ") > 0, 1, Text)
	F_StaticMenu_Keyboard(false, "3"), Sleep(40), Expect(Counted(), All + 1, "counted once"), Expect(InStr(Join2(o_MenuUse.Times("bom/")), SubStr(Text, InStr(Text, "3. ") + 3) ":") > 0, 1, Text)
	V1_Gui("TT_C4: Destroy"), Set("ini_TTCn", Old)
	return Text " " Join2(o_MenuUse.Times("bom/"))
}
Step("menu: static window", StaticWindow)
Again()	;switched off: the order of the definition; switched on: the numbers are still known
{
	local Before := Open()
	Take("1"), Pick(Sorting, "disable"), Expect(Ticks(Sorting, "enable", "disable"), "0 0 1"), Expect(Open(), Defined), Take("2"), Pick(Sorting, "enable"), Expect(Open(), Before), Take("1"), Expect(o_Store.Changed().Length, 0, "library files are not changed"), Pick(Sorting, "disable")
}
Step("menu: switched off and on", Again)
; - - - - - - - - - - - - - - library OneDayOnly - - - - - - - - - - - - - -
global Lib := "Library OneDayOnly", Recycled := [], Modes := ["disable", "Empty it each day", "Empty it at each start", "Empty it only on request"]
T_OneDayOnly.DefineProp("Recycle", {Call: (This, File) => (Recycled.Push(FileRead(File, "UTF-8")), FileDelete(File))})	;not into the real Recycle Bin
Define(Trigger) => (F_ModifyHDef(Trigger, "*", "text", "SI", true, "OneDayOnly.csv"), F_AddToTables(o_Store.Add("OneDayOnly", "*", Trigger, "SI", "text"), "OneDayOnly", "*", Trigger, "SI", "En", "text", ""), F_RefreshTips())
Count2() => o_Store.Definitions("OneDayOnly").Length
DaysAgo(n) => V1_IniWrite(SubStr(DateAdd(A_Now, -n, "Days"), 1, 8), ini_HADConfig, "OneDayOnly", "Day")
OffByDefault()
{
	Expect(Ticks(Lib, Modes*), "0 1 0 0 0"), Expect(Item(Item(T_V1.Menus["Configuration"].Handle, Lib).Sub, "Empty it now…").Grey, 1), Expect(Saved("OneDayOnly", "Mode"), "Off", "in the new Config.ini"), Expect(o_Store.Has("OneDayOnly"), 0, "no library")
}
Step("library: off by default", OffByDefault)
SwitchOn()
{
	Told("OneDayOnly.csv has been created", () => Pick(Lib, Modes[2]), "each day", "Recycle Bin", "!which are in this library now"), Expect(Ticks(Lib, Modes*), "1 0 1 0 0"), Expect(o_Store.Has("OneDayOnly"), 1), Expect(ini_LoadLib["OneDayOnly.csv"], 1, "it works at once"), Expect(Saved("OneDayOnly", "Mode") " " Saved("OneDayOnly", "Day"), "Day " SubStr(A_Now, 1, 8))
	V1_GuiControl("ChooseString", IdDDL2, "OneDayOnly.csv"), Expect(F_SelectedLibrary(), "OneDayOnly", "it can be chosen in the main window"), Expect(Told("", () => Pick(Lib, Modes[2])), "", "chosen once more: nothing happens")
}
Step("library: each day", SwitchOn)
NextDay()
{
	Define("zqone/"), Define("zqtwo/"), F_SelectLibrary(), Expect(Count2(), 2), Expect(T_States["zqone/"], 1), Expect(v_LibHotstringCnt, 2)
	F_CheckOneDayOnly(), Expect(Count2(), 2, "the same day"), DaysAgo(-1), F_CheckOneDayOnly(), Expect(Count2(), 2, "clock was moved back"), DaysAgo(1), F_CheckOneDayOnly()
	Expect(Count2(), 0, "the next day"), Expect(T_States["zqone/"] T_States["zqtwo/"], "00", "hotstrings do not work any more"), Expect(F_IsInList("OneDayOnly", a_Library), 0), Expect(v_LibHotstringCnt, 0, "list in the main window"), Expect(o_Store.Has("OneDayOnly"), 1, "the library stays"), Expect(Saved("OneDayOnly", "Day"), SubStr(A_Now, 1, 8))
	Expect(Recycled.Length, 1), Expect(InStr(Recycled[1], "zqone/") > 0 and InStr(Recycled[1], "zqtwo/") > 0, 1, "copy: " Recycled[1]), Expect(InStr(FileRead(F_LibraryFile("OneDayOnly"), "UTF-8"), "zq"), 0, "library file"), Expect(o_Store.Changed().Length, 0), Expect(T_Messages = "" or !InStr(T_Messages, "could not"), 1, T_Messages)
	DaysAgo(1), F_CheckOneDayOnly(), Expect(Recycled.Length, 1, "empty library: no copy")
}
Step("library: the next day", NextDay)
OtherLibraries() => (Expect(o_Store.Definitions("AcademicDegrees").Length > 0, 1), Expect(F_IsInList("AcademicDegrees", a_Library), 1), Expect(a_Id.Length, v_TotalHotstringCnt))
Step("library: other libraries are not touched", OtherLibraries)
NoCopyNothingDeleted()
{
	local Old := T_OneDayOnly.GetOwnPropDesc("Recycle")
	Define("zqkeep/"), DaysAgo(1), T_OneDayOnly.DefineProp("Recycle", {Call: (*) => Fail()}), Told("has not been emptied", F_CheckOneDayOnly), Expect(Count2(), 1), Expect(T_States["zqkeep/"], 1), T_OneDayOnly.DefineProp("Recycle", Old), Expect(Told("", F_CheckOneDayOnly), "", "one message a day")
	loop files, ini_HADL "\OneDayOnly 2*.csv"
		FileDelete(A_LoopFilePath)
}
Fail()
{
	throw OSError(5)
}
Step("library: without a copy nothing is deleted", NoCopyNothingDeleted)
AtStart()	;it is called before definitions are loaded
{
	Told("at each start", () => Pick(Lib, Modes[3]), "which are in this library now: 1", "!has been created"), Expect(Ticks(Lib, Modes*), "1 0 0 1 0"), DaysAgo(1), F_CheckOneDayOnly(), Expect(Count2(), 1, "midnight does not matter")
	Set("v_OneDayOnlyInfo", ""), F_LoadOneDayOnly(), Expect(Count2(), 0), Expect(InStr(v_OneDayOnlyInfo, "Deleted definitions: 1") > 0, 1, v_OneDayOnlyInfo), F_UnloadHotstringsFromFile("OneDayOnly.csv"), Set("v_OneDayOnlyInfo", "")
}
Step("library: at each start", AtStart)
OnRequest()
{
	local Now := () => Pick(Lib, "Empty it now…")
	Told("only if you choose", () => Pick(Lib, Modes[4])), Expect(Ticks(Lib, Modes*), "1 0 0 0 1"), Told("is already empty", Now), Define("zqthree/"), DaysAgo(3), F_CheckOneDayOnly(), F_LoadOneDayOnly(), Expect(Count2(), 1, "it is not emptied by itself")
	Set("T_Answer", "No"), Told("Their number: 1", Now), Expect(Count2(), 1, "answer No"), Set("T_Answer", "Yes"), Told("has been emptied", Now, "Deleted definitions: 1"), Expect(Count2(), 0), Expect(T_States["zqthree/"], 0)
}
Step("library: on request", OnRequest)
SwitchOff()
{
	Define("zqfour/"), Told("not deleted any more", () => Pick(Lib, Modes[1])), Expect(Ticks(Lib, Modes*), "0 1 0 0 0"), Expect(Count2(), 1, "definitions stay"), DaysAgo(5), F_CheckOneDayOnly(), F_LoadOneDayOnly(), Expect(Count2(), 1)
}
Step("library: switched off", SwitchOff)
Deleted()	;the user deletes the library in the main window
{
	Pick(Lib, Modes[2]), V1_GuiControl("ChooseString", IdDDL2, "OneDayOnly.csv"), F_SelectLibrary(), F_DelLibByButton(), Expect(o_Store.Has("OneDayOnly"), 0), Expect(Ticks(Lib, Modes*), "0 1 0 0 0"), Expect(Saved("OneDayOnly", "Mode"), "Off"), F_CheckOneDayOnly(), F_LoadOneDayOnly(), Expect(o_Store.Has("OneDayOnly"), 0, "it does not come back")
}
Step("library: deleted", Deleted)
Order()
{
	local M := T_V1.Menus["Configuration"].Handle, a := Item(M, "Excluded programs…").Pos
	Expect(Item(M, Sorting).Pos, a + 1), Expect(Item(M, Lib).Pos, a + 2)
}
Step("places in the menu", Order)
