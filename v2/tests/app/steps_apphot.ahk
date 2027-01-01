;Menu Application: hotstrings, hotkeys, file .txt, statistics, log. Written from the list of the user of 2027-01-01
SetControlDelay(-1), Step("main window", F_GUIInit)
Items(Name)
{
	local Out := [], Text := Buffer(1024), M := T_V1.Menus[Name]
	loop DllCall("GetMenuItemCount", "Ptr", M.Handle)
		DllCall("GetMenuStringW", "Ptr", M.Handle, "UInt", A_Index - 1, "Ptr", Text, "Int", 500, "UInt", 0x400), Out.Push({Name: StrGet(Text, "UTF-16"), Ticked: DllCall("GetMenuState", "Ptr", M.Handle, "UInt", A_Index - 1, "UInt", 0x400, "UInt") & 8 ? 1 : 0})
	return Out
}
Place(Name, Text)	;position in a menu, 0 if there is none
{
	local i, Item
	for i, Item in Items(Name)
		if (Item.Name == Text)
			return i
	return 0
}
MenuNames()
{
	local a := Place("AppSubmenu", "Application hotstrings")
	Expect(a > 0, 1, "Application hotstrings"), Expect(Place("AppSubmenu", "Application hotkeys"), a + 1, "Application hotkeys"), Expect(Place("AppSubmenu", "Save hotstrings and hotkeys to .txt"), a + 2, "Save ... to .txt"), Expect(Place("AppSubmenu", "Application hotstrings && hotkeys"), 0, "the old name")
}
Step("menu: names and order", MenuNames)
Step("commands do not work in excluded programs: it is written in the window", () => (F_InternalHot(), T_Settle(), Expect(InStr(WinGetText("HotstringsV2: Application hotstrings"), "except in excluded programs") > 0, 1), WinClose("HotstringsV2: Application hotstrings")))
Find(Title)	;window of the application
{
	local h
	for h in WinGetList("ahk_class AutoHotkeyGUI ahk_pid " DllCall("GetCurrentProcessId"))
		if (WinGetTitle(h) == Title and IsShown(h))
			return h
	return 0
}
Rows(Hwnd)	;[[left text, right text, x of the left one, x of the right one, y]...]: two texts with the same y
{
	local c, X, Y, W, H, At := Map(), Out := [], Key, R
	for c in WinGetControlsHwnd(Hwnd)
		if (WinGetClass(c) = "Static" and ControlGetText(c) != "" and !(WinGetStyle(c) & 3 = 3 or WinGetStyle(c) & 0xE = 0xE))	;not the picture
		{
			WinGetPos(&X, &Y, &W, &H, c)
			if (At.Has(Y))
				At[Y].Push(ControlGetText(c), X)
			else
				At[Y] := [ControlGetText(c), X]
		}
	for Key, R in At
		if (R.Length = 4)
			Out.Push(R[2] < R[4] ? [R[1], R[3], R[2], R[4]] : [R[3], R[1], R[4], R[2]])
	return Out
}
Aligned(List, What)
{
	local R
	for R in List
		Expect(R[3] " " R[4], List[1][3] " " List[1][4], What ": columns of [" R[1] "]")
}
HotstringWindow(Font)
{
	global
	local Old := c_FontType, h, List, R, Names := "", Row
	c_FontType := Font, F_InternalHot(), c_FontType := Old, h := Find("HotstringsV2: Application hotstrings"), Expect(h > 0, 1, "window with this title"), List := Rows(h), Expect(List.Length, 12, "hotstrings"), Aligned(List, Font)
	for R in List
		Names .= R[1] " "
	for Row in ["hshelp/", "hsstop/", "hsquit/", "hsexit/", "hstoggle/", "hstrig/", "hssuspend/", "hsdisable/", "hsenable/", "hsrestart/", "hsreload/", "hsstats/"]
		Expect(InStr(Names, Row " ") > 0, 1, Row)
	Expect(InStr(WinGetText(h), "Ctrl + Win + H"), 0, "hotkeys have their own window"), WinClose(h), Sleep(50), Expect(Find("HotstringsV2: Application hotstrings"), 0, "closed")
}
Step("window Application hotstrings", () => HotstringWindow(c_FontType))
Step("window Application hotstrings, Consolas", () => HotstringWindow("Consolas")), Step("window Application hotstrings, Verdana", () => HotstringWindow("Verdana"))
; - - - - each hotstring of the application: what it really does
Run1(Name)	;the same function as called after typing of the hotstring
{
	local Row
	for Row in F_AppHotstrings()
		if (Row[1] = Name)
			return (Row[3].Call(), T_Settle())
	throw Error("there is no hotstring " Name)
}
AppHotstring(Name, Check) => (V1_SetVar("T_Messages", ""), Run1(Name), Check())
Exits()
{
	global
	T_Answer := "No", AppHotstring("hsexit/", () => Expect(InStr(T_Messages, "exit the application now") > 0, 1)), T_Answer := "Yes"
}
Step("hshelp/", () => AppHotstring("hshelp/", () => Expect(InStr(T_Messages, "RUN https://github.com/mslonik/Hotstrings") > 0, 1, T_Messages)))
for T_Item in ["hsstop/", "hsquit/", "hsexit/"]
	Step(T_Item, ((n) => AppHotstring(n, () => Expect(InStr(T_Messages, "exit the application now") > 0, 1, T_Messages))).Bind(T_Item))
Step("hsexit/, answer No", Exits)
TipsSwitch(Name)
{
	global
	local Was := ini_TTTtEn
	AppHotstring(Name, () => Expect(ini_TTTtEn, !Was, "switched")), Expect(InStr(T_Messages, "Triggerstring tips are now " (ini_TTTtEn ? "ENABLED" : "DISABLED")) > 0, 1, T_Messages), AppHotstring(Name, () => Expect(ini_TTTtEn, Was, "back"))
}
Step("hstoggle/", () => TipsSwitch("hstoggle/")), Step("hstrig/", () => TipsSwitch("hstrig/"))
Suspending()
{
	global
	Expect(f_HotstringsSuspended, 0), AppHotstring("hssuspend/", () => Expect(f_HotstringsSuspended, 1, "hssuspend/")), AppHotstring("hssuspend/", () => Expect(f_HotstringsSuspended, 0, "hssuspend/ again"))
	AppHotstring("hsdisable/", () => Expect(f_HotstringsSuspended, 1, "hsdisable/")), AppHotstring("hsdisable/", () => Expect(f_HotstringsSuspended, 1, "hsdisable/ again")), AppHotstring("hsenable/", () => Expect(f_HotstringsSuspended, 0, "hsenable/")), AppHotstring("hsenable/", () => Expect(f_HotstringsSuspended, 0, "hsenable/ again"))
}
Step("hssuspend/, hsdisable/, hsenable/", Suspending)
for T_Item in ["hsrestart/", "hsreload/"]
	Step(T_Item, ((n) => AppHotstring(n, () => Expect(InStr(T_Messages, "reload") > 0, 1, T_Messages))).Bind(T_Item))
StatsByHotstring()
{
	local h
	AppHotstring("hsstats/", () => 0), h := Find("HotstringsV2: Application statistics"), Expect(h > 0, 1), WinClose(h), Sleep(50)
}
Step("hsstats/", StatsByHotstring)
AllCreated()	;each of them is recognized by AutoHotkey, also if other hotstrings are suspended
{
	local Row
	for Row in F_AppHotstrings()
		Hotstring(":*:" Row[1], , "On")	;an error if there is no such hotstring
}
Step("all of them are active", AllCreated)
; - - - - hotkeys
HotkeyWindow()
{
	global
	local h, Text, Row, Key, Source, Part, M, Missing := "", Pos := 1, Lists, n := 0
	F_ShowAppHotkeys(), h := Find("HotstringsV2: Application hotkeys"), Expect(h > 0, 1, "window with this title"), Text := "`n" ListViewGetContent(, "SysListView321", h) "`n"
	for Key in ["F10", "F11", "Win + Ctrl + H", "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F12", "Ctrl + F1", "Ctrl + F6", "Ctrl + S", "Ctrl + F", "Shift + Ctrl + R", "Shift + Ctrl + S", "Ctrl + Backspace", "Ctrl + Delete", "Shift + Tab", "Enter", "Esc", "?"]
		Expect(InStr(Text, "`t" Key "`t") > 0 or InStr(Text, "`t" Key ", ") > 0 or InStr(Text, ", " Key "`t") > 0 or InStr(Text, ", " Key ", ") > 0, 1, "hotkey " Key)
	loop parse, Trim(Text, "`n"), "`n"
		n++, Expect(StrSplit(A_LoopField, "`t").Length, 3, A_LoopField), Expect(RegExMatch(A_LoopField, "^[^\t]+\t[^\t]+\t[^\t]+$") > 0, 1, "nothing is empty: " A_LoopField)
	Expect(n > 30, 1, "rows " n), WinClose(h), Sleep(50), Expect(Find("HotstringsV2: Application hotkeys"), 0, "closed")
}
Step("window Application hotkeys", HotkeyWindow)
NoneForgotten()	;all hotkeys of the program (Engine.ahk) are in the list
{
	local Source := FileRead(A_ScriptDir "\src\Engine.ahk", "UTF-8"), All := ", ", Row, Pos := 1, M, Key, Missing := "", n := 0
		, Names := Map("BS", "Backspace", "Del", "Delete", "Up", "↑", "Down", "↓", "Left", "←", "Right", "→", "WheelUp", "wheel", "WheelDown", "wheel", "MButton", "middle mouse button", "LButton", "left")
	Source := RegExReplace(Source, "s)/\*.*?\*/")	;comments
	for Row in F_AppHotkeys()
		All .= Row[2] ", "
	while (Pos := RegExMatch(Source, "m)^\s*([~*$]*)([\^+!#]*)(\w+|\?)( UP)?::", &M, Pos))
	{
		Pos += M.Len, Key := Names.Has(M[3]) ? Names[M[3]] : StrLen(M[3]) = 1 ? StrUpper(M[3]) : M[3]
		if (InStr(M[1], "*") or InStr("|AppsKey|Esc|", "|" M[3] "|"))	;they only tidy up, e.g. hide tips
			continue
		n++, Key := (InStr(M[2], "+") ? "Shift + " : "") (InStr(M[2], "^") ? "Ctrl + " : "") Key
		if (!InStr(All, Key) and !RegExMatch(M[3], "^[1-7]$"))
			Missing .= M[0] " (" Key ") "
	}
	Expect(n > 60, 1, "hotkeys " n), Expect(Missing, "", "missing in the list")
}
Step("no hotkey is missing in the list", NoneForgotten)
ChangedHotkey()	;the list shows shortcuts which are in use, not the default ones
{
	global
	local Old := ini_HK_UndoLH, Row, Found := ""
	ini_HK_UndoLH := "^!F8"
	for Row in F_AppHotkeys()
		Found .= "|" Row[2] "|"
	ini_HK_UndoLH := Old, Expect(InStr(Found, "|Ctrl + Alt + F8|") > 0, 1, Found)
}
Step("changed hotkey is in the list", ChangedHotkey)
; - - - - file .txt
TextFile()
{
	global
	local Folder, File, Text, Row, Pos, X := 0
	SplitPath(ini_HADConfig, , &Folder), File := Folder "\Application hotstrings and hotkeys.txt"
	if (FileExist(File))
		FileDelete(File)
	Told(File, F_SaveAppHot), Expect(FileExist(File) != "", 1, File), Text := StrReplace(FileRead(File, "UTF-8"), "`r")
	for Row in F_AppHotstrings()
		Expect(RegExMatch(Text, "m)^\Q" Row[1] "\E +\Q" Row[2] "\E$") > 0, 1, Row[1]), Pos := InStr(Text, "`n" Row[1]), Pos := InStr(Text, Row[2], , Pos) - Pos, X := X ? X : Pos, Expect(Pos, X, "column of " Row[1])
	for Row in F_AppHotkeys()
		Expect(InStr(Text, Row[2]) > 0 and InStr(Text, Row[3]) > 0, 1, Row[2])
	Told(File, F_SaveAppHot), Expect(StrReplace(FileRead(File, "UTF-8"), "`r"), Text, "saved again: replaced, not added")
}
Step("file .txt", TextFile)
; - - - - statistics
Numbers()
{
	local P
	for P in [[0, "0"], [58, "58"], [999, "999"], [7856, "7 856"], [10315, "10 315"], [1234567, "1 234 567"], [-1234, "-1 234"], [-12, "-12"], [-123, "-123"]]
		Expect(F_Number(P[1]), P[2])
}
Step("numbers", Numbers)
StatsWindow(Font)
{
	global
	local h, List, R, Text := Map(), Order := "", Old := [v_TotalHotstringCnt, v_LogCounter, v_CntCumGain, c_FontType], Positions := F_CountMenuPositions()
	v_TotalHotstringCnt := 7856, v_LogCounter := 12345, v_CntCumGain := 1032, c_FontType := Font, F_AppStats(), v_TotalHotstringCnt := Old[1], v_LogCounter := Old[2], v_CntCumGain := Old[3], c_FontType := Old[4]
	h := Find("HotstringsV2: Application statistics"), Expect(h > 0, 1, "window with this title"), List := Rows(h), Aligned(List, Font)
	for R in List
		Text[R[1]] := R[2], Order .= R[1] "|"
	Expect(Text["Number of triggerstrings"], "7 856"), Expect(Text["Number of hotstrings"], F_Number(7856 + Positions)), Expect(Text["Number of triggered hotstrings"], "12 345"), Expect(Text["Cumulative gain [characters]"], "1 032")
	Expect(InStr(Order, "|Number of triggerstrings|Number of hotstrings|") > 0, 1, Order), Expect(InStr(WinGetText(h), "loaded definitions"), 0, "the old name"), Expect(RegExMatch(Text["Start-up time"], "^\d{4}-\d\d-\d\d \d\d:\d\d$") > 0, 1), WinClose(h), Sleep(50)
}
Step("window Application statistics", () => StatsWindow(c_FontType)), Step("window Application statistics, Consolas", () => StatsWindow("Consolas"))
; - - - - log
LogTick()
{
	global
	local Tick := () => Items("AppSubmenu")[Place("AppSubmenu", "Log triggered hotstrings")].Ticked, Old := ini_THLog
	Expect(Tick(), ini_THLog ? 1 : 0, "after start"), F_MenuLog(Old ? "disable" : "enable"), Expect(ini_THLog, !Old), Expect(Tick(), ini_THLog ? 1 : 0, "switched"), F_MenuLog(Old ? "enable" : "disable"), Expect(Tick(), Old ? 1 : 0, "switched back")
}
Step("Log triggered hotstrings: tick", LogTick)
