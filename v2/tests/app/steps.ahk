Step(Name, Fn)	;each step in its own thread without a default window, as events, hotkeys and menus are run in reality
{
	global T_Steps, T_IsRunning := true
	T_Steps++
	SetTimer(T_RunStep.Bind(Name, Fn), -1)
	while (T_IsRunning)
		Sleep(1)
}
T_RunStep(Name, Fn)
{
	global T_Errors, T_IsRunning, T_Answer
	T_V1.Default := "1", T_Answer := "Yes"
	T_Try(Name, Fn), T_IsRunning := false
}
T_Try(Name, Fn)
{
	global T_Errors
	try
	{
		local t := A_TickCount, r := Fn()
		if (T_Always)	;rule which has to be true after each step
			T_Always()
		t := A_TickCount - t, T_Log("ok    " Name (r = "" ? "" : "  -> " r) (t > 1000 ? "  (" Round(t / 1000, 1) " s)" : ""))
	}
	catch as e
		T_Errors++, T_Log("FAIL  " Name ": " e.Message " | " e.Extra " | " RegExReplace(e.File, ".*\\") ":" e.Line " " RegExReplace(StrReplace(RegExReplace(e.Stack, "m)^.*\\"), "`n", " <- "), "\s+", " "))
}
Expect(Actual, Expected, What := "")
{
	if (!(String(Actual) == String(Expected)))
		throw Error((What = "" ? "" : What ": ") "expected [" Expected "], got [" Actual "]", -1)
}
T_Settle()	;waits until the program has handled everything what came before: a fixed pause is too short if the computer is busy
{
	static	Marks := 0, IsReady := OnMessage(0x8123, (*) => (Marks++, 0))
	local	Before := Marks, End := A_TickCount + 2000
	PostMessage(0x8123, 0, 0, A_ScriptHwnd)
	while (Marks = Before and A_TickCount < End)
		Sleep(5)
	Sleep(15)
}
Press(Hwnd) => (SendMessage(0xF5, 0, 0, Hwnd), T_Settle())	;BM_CLICK
Choose(Hwnd, Position) => (ControlChooseIndex(Position, Hwnd), T_Settle())
UserKey(Hwnd, Code, Times := 1)	;e.g. 0x22: PgDn, as a user moves a slider
{
	loop Times
		SendMessage(0x100, Code, 0, Hwnd), SendMessage(0x101, Code, 0, Hwnd), T_Settle()
}
ChooseTab(Window, Variable, Position) => (SendMessage(0x1330, Position - 1, 0, T_V1.Guis[Window].Vars[Variable]), T_Settle())	;TCM_SETCURFOCUS
IsShown(Hwnd) => DllCall("IsWindowVisible", "Ptr", Hwnd)
Set(Pairs*)
{
	loop Pairs.Length // 2
		V1_SetVar(Pairs[A_Index * 2 - 1], Pairs[A_Index * 2])
}
Told(Text, Fn, Phrases*)	;message boxes displayed by the function contain (or with "!" do not contain) the phrases
{
	global T_Messages
	local Phrase, All
	T_Messages := "", Fn(), All := T_Messages
	if (Text != "" and !InStr(All, Text))
		throw Error("no message [" Text "] in [" All "]", -1)
	for Phrase in Phrases
		if (SubStr(Phrase, 1, 1) = "!" ? InStr(All, SubStr(Phrase, 2)) : !InStr(All, Phrase))
			throw Error("message: [" Phrase "] in [" All "]", -1)
	return StrReplace(Trim(All, "`n"), "`n", " / ")
}
InfoWindow(Title, Fn)	;runs Fn, returns texts of the window "HotstringsV2: Title" as "left: right" lines, and closes it
{
	local h, c, X, Y, At := Map(), Text := "", Key, R
	Fn(), T_Settle()
	for h in WinGetList("ahk_class AutoHotkeyGUI ahk_pid " DllCall("GetCurrentProcessId"))
		if (WinGetTitle(h) == "HotstringsV2: " Title and IsShown(h))
		{
			for c in WinGetControlsHwnd(h)
				if (WinGetClass(c) = "Static" and !(WinGetStyle(c) & 3 = 3 or WinGetStyle(c) & 0xE = 0xE))
					WinGetPos(&X, &Y, , , c), At[Y] := At.Has(Y) ? At[Y] ": " ControlGetText(c) : ControlGetText(c)
			for Key, R in At
				Text .= R "`n"
			WinClose(h), Sleep(30)
			return Text
		}
	throw Error("there is no window " Title, -1)
}
Box(Hwnd)
{
	local X, Y, W, H
	WinGetPos(&X, &Y, &W, &H, Hwnd)
	return {L: X, T: Y, R: X + W, B: Y + H, W: W, H: H}
}
Overlaps(Hwnd, What, Tolerance := 9)	;no visible control covers another one
{
	local List := [], c, a, b, A1, B1, n
	for c in WinGetControlsHwnd(Hwnd)
		if (IsShown(c) and !(WinGetClass(c) = "Button" and (WinGetStyle(c) & 0xF) = 7) and WinGetClass(c) != "SysHeader32" and WinGetClass(c) != "Edit" or IsShown(c) and WinGetClass(c) = "Edit" and DllCall("GetParent", "Ptr", c, "Ptr") = Hwnd)	;7 = frame around the options
			A1 := Box(c), A1.Name := WinGetClass(c) " [" SubStr(ControlGetText(c), 1, 25) "]", List.Push(A1)
	for n, a in List
		loop List.Length - n
			if (b := List[n + A_Index], !(InStr(a.Name b.Name, "ⓘ") and Min(a.B, b.B) - Max(a.T, b.T) <= Tolerance))	;empty space around the sign ⓘ, which is higher than the text
				Expect(Min(a.R, b.R) - Max(a.L, b.L) > 1 and Min(a.B, b.B) - Max(a.T, b.T) > 1, 0, What ": " a.Name " and " b.Name " overlap by " Min(a.R, b.R) - Max(a.L, b.L) " x " Min(a.B, b.B) - Max(a.T, b.T))
	return List.Length
}
Inside(Hwnd, What)	;nothing is cut by the edge of the window
{
	local c, P := Buffer(8, 0), R := Buffer(16, 0), X, Y, A
	DllCall("ClientToScreen", "Ptr", Hwnd, "Ptr", P), DllCall("GetClientRect", "Ptr", Hwnd, "Ptr", R), X := NumGet(P, 0, "Int") + NumGet(R, 8, "Int"), Y := NumGet(P, 4, "Int") + NumGet(R, 12, "Int")
	for c in WinGetControlsHwnd(Hwnd)
		if (IsShown(c))
			A := Box(c), Expect(A.B <= Y and A.R <= X, 1, What ": " WinGetClass(c) " [" SubStr(ControlGetText(c), 1, 25) "] ends at " A.R " x " A.B ", window at " X " x " Y)
}
Build(Font, Size)	;both windows from the beginning, as after a start with another font
{
	global
	c_FontType := Font, c_FontSize := Size, F_GuiHS3_Create(), F_HS3_DefineConstants(), F_GuiHS3_DetermineConstraints(), F_GuiHS4_Create(), F_GuiHS4_DetermineConstraints(), V1_Gui("HS3: Menu", "HSMenu"), V1_Gui("HS4: Menu", "HSMenu")
	V1_Gui("HS3: +MinSize" HS3MinWidth "x" HS3MinHeight), V1_Gui("HS3: Show", "AutoSize"), Sleep(100), F_KeepOnScreen(HS3GuiHwnd), ini_WhichGui := "HS3", F_UpdateSelHotLibDDL()
}
Item(MenuHandle, Text)	;{Pos, Sub, Ticked, Grey} of a position, 0 if there is none
{
	local Name := Buffer(1024), State
	loop DllCall("GetMenuItemCount", "Ptr", MenuHandle)
	{
		DllCall("GetMenuStringW", "Ptr", MenuHandle, "UInt", A_Index - 1, "Ptr", Name, "Int", 500, "UInt", 0x400)
		if (StrGet(Name, "UTF-16") == Text)
			return (State := DllCall("GetMenuState", "Ptr", MenuHandle, "UInt", A_Index - 1, "UInt", 0x400, "UInt"), {Pos: A_Index, Sub: DllCall("GetSubMenu", "Ptr", MenuHandle, "Int", A_Index - 1, "Ptr"), Ticked: State & 8 ? 1 : 0, Grey: State & 3 ? 1 : 0, Id: DllCall("GetMenuItemID", "Ptr", MenuHandle, "Int", A_Index - 1, "UInt")})
	}
	return 0
}
Tip()	;visible tooltips of this program: number|text
{
	local h, n := 0, Text := ""
	for h in WinGetList("ahk_class tooltips_class32 ahk_pid " DllCall("GetCurrentProcessId"))
		if (IsShown(h))
			n++, Text .= WinGetTitle(h) WinGetText(h)
	return n "|" Text
}
TipWindow() => WinExist("ahk_class tooltips_class32 ahk_pid " DllCall("GetCurrentProcessId"))
Click(Sign, IsSecond := false) => (PostMessage(IsSecond ? 0x203 : 0x201, 1, 3 | 3 << 16, Sign), PostMessage(0x202, 0, 3 | 3 << 16, Sign), T_Settle())	;the second click of a quick pair is another message for a program
Signs(Hwnd)
{
	local c, Out := []
	for c in WinGetControlsHwnd(Hwnd)
		if (WinGetClass(c) = "Static" and IsShown(c) and Trim(ControlGetText(c)) = "ⓘ")
			Out.Push(c)
	return Out
}
AllSigns(Hwnd, Number, What)
{
	local List := Signs(Hwnd), i, Sign, Text, Previous := "", T, B, L, Top, R, Bottom, c, Texts := Map()
	WinMove(300, 100, , , Hwnd), Sleep(60), MonitorGetWorkArea(MonitorGetPrimary(), &L, &Top, &R, &Bottom), Expect(List.Length, Number, What ": number of signs")
	for i, Sign in List
	{
		c := What ", sign " i
		Click(Sign), Text := Tip(), Expect(SubStr(Text, 1, 2), "1|", c ": first click"), Expect(StrLen(Text) > 12, 1, c ": [" Text "]"), Texts[Text] := 1
		T := Box(TipWindow()), B := Box(Sign), Expect(T.L < B.R and T.R > B.L and T.T < B.B and T.B > B.T, 0, c ": the sign is covered, it could not be clicked again"), Expect(T.L >= L and T.T >= Top and T.R <= R and T.B <= Bottom, 1, c ": outside of the screen " T.L "," T.T " - " T.R "," T.B)
		Click(Sign), Expect(Tip(), "0|", c ": second click")
		Click(Sign), Expect(Tip(), Text, c ": third click"), Click(Sign, true), Expect(Tip(), "0|", c ": two quick clicks")
		if (Previous)
			Click(Previous), Click(Sign), Expect(Tip(), Text, c ": after another sign"), Click(Sign), Expect(Tip(), "0|", c ": and again")
		Previous := Sign
	}
	return List.Length " signs, " Texts.Count " texts"
}
Saved(Section, Key) => V1_IniRead(ini_HADConfig, Section, Key)
global T_Steps := 0, T_Always := ""
T_Log("started, definitions: " v_TotalHotstringCnt)
Critical("Off")
if (InStr(ini_HADL, A_ScriptDir "\") != 1 or InStr(ini_HADConfig, "\..") or InStr(ini_HADConfig, A_ScriptDir "\") != 1)	;the second protection of the real libraries
{
	T_Log("FAIL  test is not isolated, nothing was done: " ini_HADL)
	ExitApp(4)
}
#Include steps_list.ahk
T_Log("STEPS " T_Steps ", ERRORS " T_Errors)
ExitApp(T_Errors ? 1 : 0)
