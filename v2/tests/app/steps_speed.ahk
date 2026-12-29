;Time of typical operations with all libraries. Start: RunApp.ps1 -Steps steps_speed.ahk
Ms(Name, Fn, Repeat := 1)
{
	local a := 0, b := 0, f := 0
	DllCall("QueryPerformanceFrequency", "Int64*", &f), DllCall("QueryPerformanceCounter", "Int64*", &a)
	loop Repeat
		Fn()
	DllCall("QueryPerformanceCounter", "Int64*", &b)
	T_Log("ok    " Format("{:9.1f}", (b - a) * 1000 / f / Repeat) " ms  " Name)
}
FillAndAdd(Trigger, Text)
{
	V1_GuiControl("", IdEdit1, Trigger), V1_GuiControl("", IdEdit2, Text), V1_GuiControl("", IdCheckBox1, 1), Sleep(20)
	Ms("add " Trigger, F_AddHotstring)
}
T_Log("ok    " Format("{:9.1f}", A_TickCount - T_Start) " ms  start of the program, definitions: " a_Id.Length ", libraries: " o_Store.Libraries().Length)
Ms("load all definitions from the database", F_LoadHotstringsFromLibraries)
Ms("tips: table and sorting", F_RefreshTips)
Ms("tips: first character after a change", () => F_PTTT("a"))
Ms("tips: next character", () => F_PTTT("ap"), 20)
F_GUIInit(), V1_GuiControl("ChooseString", IdDDL2, "AbbreviationsEnglish.csv")
Ms("select the biggest library", F_SelectLibrary)
Ms("counter of menu positions", () => (UpdateLibraryCounter(v_LibHotstringCnt, v_TotalHotstringCnt), T_Log("ok    counter " V1_GuiControlGet("", IdText12))))
FillAndAdd("zzspeed1/", "one"), FillAndAdd("zzspeed2/", "two"), FillAndAdd("zzspeed1/", "changed")
Ms("disable definition", F_LV1_EnDisDefinition)
Ms("delete definition", F_DeleteHotstring)
Ms("  part: database, add", () => o_Store.Add("AbbreviationsEnglish", "*", "zzspeed3/", "SI", "x"))
Ms("  part: refresh of tips", F_RefreshTips)
Ms("save changed library to .csv", F_ExportChangedLibraries)
SameAsHotstrings()	;text in exported scripts is the same as sent by Hotstrings; only definitions with a special beginning or end
{
	global	T_Sent, T_ThisHotkey, T_EndChar, v_InputString
	local	key, Text, Count := 0
	for key, Text in a_Hotstring
	{
		if (a_OutputFunction[key] != "SI" or a_EnableDisable[key] != "En" or !RegExMatch(Text, "^\s|[\s``]\z|``[a-z]\z") or InStr(Text, "A_"))
			continue
		T_Sent := "", T_ThisHotkey := ":" a_Options[key] ":" a_Triggerstring[key], T_EndChar := "", v_InputString := "x", F_SimpleOutput(Text, false, "SI")
		Expect(RegExReplace(T_Sent, "^<\d>"), T_AhkScript.ToOutput(Text), a_Library[key] " " a_Triggerstring[key]), Count++
	}
	Expect(Count > 20, 1)
	return Count " definitions"
}
Step("export: the same text as from Hotstrings", SameAsHotstrings)
TwiceF10(Suspended)	;impatient user: F10 pressed again before all definitions are switched is ignored
{
	local n := 0, State
	SetTimer(HK39_F10, -300), HK39_F10()
	for , State in T_States
		n += State
	Expect(f_HotstringsSuspended, Suspended, "state"), Expect(Suspended ? n : n > 5000, Suspended ? 0 : 1, "active hotstrings")
}
Ms("F10: suspend all hotstrings", () => TwiceF10(true))
Ms("F10: activate all hotstrings", () => TwiceF10(false))
QuickTips()	;tips are created and destroyed by several threads at the same time, as at quick typing
{
	global	T_Threads := 0
	local	End := A_TickCount + 2500, Errors := T_Errors
	Critical("Off")
	SetTimer(T_Destroy, 7), SetTimer(T_Create, 11)
	while (A_TickCount < End)
		v_InputString := "", F_OneCharPressed(v_InputH, "a"), F_DestroyTriggerstringTips(ini_TTCn), Sleep(-1)
	SetTimer(T_Destroy, 0), SetTimer(T_Create, 0), F_DestroyTriggerstringTips(ini_TTCn), Sleep(150), F_DestroyTriggerstringTips(ini_TTCn)
	Expect(T_Errors, Errors, "errors"), Expect(T_V1.Guis.Has("TT_C2"), 0), Expect(T_Threads > 50, 1)
	DetectHiddenWindows(true)
	Expect(WinExist("ahk_id" TT_C2Hwnd), 0, "window left on the screen"), DetectHiddenWindows(false)
	return T_Threads " interruptions"
}
T_Destroy()
{
	global	T_Threads
	T_Threads++, F_DestroyTriggerstringTips(ini_TTCn)
}
T_Create()
{
	global	T_Threads
	T_Threads++, F_PTTT("ab"), F_ShowTipsNow()	;as after a break in typing
}
Step("tips: many threads at the same time", QuickTips)
Matching(Text)
{
	local n := 0, key, value
	for key, value in a_Triggerstring
		n += InStr(value, Text) = 1
	return n
}
Rows()	;of the search window: number, and whether each of them begins with the searched text
{
	local Text := V1_GuiControlGet("", IdSearchE1), n := 0
	V1_Gui("HS3Search: Default")
	loop V1_LV_GetCount()
		n += InStr(V1_LV_GetText(A_Index, 1), Text) = 1
	return V1_LV_GetCount() "/" n
}
SearchWithTips()	;the tips window appears in the middle of the search
{
	F_Searching(), V1_GuiControl("", IdSearchE1, "a"), v_InputString := "", F_OneCharPressed(v_InputH, "a")
	F_SearchPhrase(), Expect(Rows(), Matching("a") "/" Matching("a")), HS3SearchGuiEscape()
	return Matching("a") " rows"
}
Step("search: interrupted by the tips window", SearchWithTips)
SearchTyping(Text, Gap)	;real events of the Edit control, each letter begins a new search
{
	global v_InputString := ""
	F_Searching(), V1_GuiControl("", IdSearchE1, ""), Sleep(700)
	loop parse, Text
		ControlSend("{Raw}" A_LoopField, IdSearchE1), F_OneCharPressed(v_InputH, A_LoopField), Sleep(Gap)
	Sleep(1500), Expect(V1_GuiControlGet("", IdSearchE1), Text), Expect(Rows(), Matching(Text) "/" Matching(Text)), HS3SearchGuiEscape()
	return Matching(Text) " rows"
}
for Gap in [10, 60, 150]
	Step("search: typing 'api', a letter each " Gap " ms", SearchTyping.Bind("api", Gap))
