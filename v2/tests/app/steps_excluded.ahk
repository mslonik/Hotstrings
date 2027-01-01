;Excluded programs (requests 43 and 44). Words of the request: "hotstrings will not be send as long as that application is the active window", "automatically suspend all hotstrings/triggers/tooltips whenever that application is active"
;Decision of the author: commands (hssuspend/...) do not work there. Single libraries: steps_layers.ahk
SetControlDelay(-1), Step("main window", F_GUIInit)
T_Window := {Hwnd: 1, Exe: "notepad.exe", Title: "Untitled - Notepad", IsOwn: false}	;simulated active window
T_ActiveWindow.DefineProp("Hwnd", {Call: (*) => T_Window.Hwnd}), T_ActiveWindow.DefineProp("Exe", {Call: (*) => T_Window.Exe}), T_ActiveWindow.DefineProp("Title", {Call: (*) => T_Window.Title}), T_ActiveWindow.DefineProp("IsOwn", {Call: (*) => T_Window.IsOwn})
Go(Exe, Title := "x", IsOwn := false)	;the user activates another window
{
	static n := 1
	T_Window.Hwnd := ++n, T_Window.Exe := Exe, T_Window.Title := Title, T_Window.IsOwn := IsOwn, F_CheckActiveWindow()
}
Rules(List*) => (o_Excluded.Rules := List, F_RefreshTips(), F_StartExcluded())
Paused() => T_Suspended ? 1 : 0
Tips(Text)	;number of tips after typing of the text
{
	global
	v_InputString := "", v_Qinput := "", a_Tips := []
	loop parse, Text
		F_OneCharPressed(v_InputH, A_LoopField)
	return a_Tips.Length
}
Step("no rules: nothing is checked", () => (Go("game.exe"), Expect(Paused(), 0), Expect(Tips("ms") > 0, 1)))
Game()
{
	Go("notepad.exe"), Rules(T_ExcludedPrograms.Rule("game.exe")), Expect(Paused(), 0), Expect(Tips("ms") > 0, 1, "tips before")
	Go("Game.exe"), Expect(Paused(), 1, "hotstrings, commands and shortcuts are suspended"), Expect(Tips("ms"), 0, "tips"), Expect(v_InputString, "", "text is not remembered"), Expect(InStr(A_IconTip, "paused in Game.exe") > 0, 1, A_IconTip)
	Go("notepad.exe"), Expect(Paused(), 0, "back"), Expect(Tips("ms") > 0, 1, "tips again"), Expect(InStr(A_IconTip, "paused"), 0, A_IconTip)
}
Step("game", Game)
WebPage()	;the title changes, the window is the same
{
	Rules(T_ExcludedPrograms.Rule("chrome.exe", "My Bank")), Go("chrome.exe", "News - Chrome"), Expect(Paused(), 0), T_Window.Title := "My Bank - Chrome", Tips("m"), Expect(Paused(), 1, "noticed with the next character"), T_Window.Title := "News - Chrome", Sleep(700), Expect(Paused(), 0, "noticed without typing")
}
Step("page in a web browser", WebPage)
Step("own windows are never excluded", () => (Rules(T_ExcludedPrograms.Rule("AutoHotkey64.exe")), Go("AutoHotkey64.exe", "HotstringsV2", true), Expect(Paused(), 0), Go("AutoHotkey64.exe", "another script"), Expect(Paused(), 1), Go("notepad.exe"), Expect(Paused(), 0)))
SearchAndProgram()	;two reasons: hotstrings work again only when both are over. Found in the code: releasing of Alt (Alt + Tab) switched them on in any case
{
	Rules(T_ExcludedPrograms.Rule("game.exe")), F_Suspend("search", true), Expect(Paused(), 1), Go("game.exe"), F_Suspend("search", false), Expect(Paused(), 1, "still in the game"), HK66_Alt_UP(), Expect(Paused(), 1, "Alt + Tab"), Go("notepad.exe"), Expect(Paused(), 0)
}
Step("search window and Alt + Tab", SearchAndProgram)
Step("rules are deleted when the program is active", () => (Rules(T_ExcludedPrograms.Rule("game.exe")), Go("game.exe"), Expect(Paused(), 1), Rules(), Expect(Paused(), 0)))
Step("libraries without InputHookManager: the rule is not used", () => (Rules(T_ExcludedPrograms.Rule("a.exe", , "Not", ["AcademicDegrees"])), Go("a.exe"), Expect(Paused(), 0), Expect(a_SkippedLibraries.Count, 0), Expect(Tips("ms") > 0, 1)))
RealWindow()	;Windows itself tells about the change: two real windows of other programs on this desktop
{
	local Pid1 := 0, Pid2 := 0, H1, H2, Name, Front := 0
	for Name in ["Hwnd", "Exe", "Title", "IsOwn"]
		T_ActiveWindow.DeleteProp(Name)
	T_ActiveWindow.DefineProp("Hwnd", {Call: (*) => Front}), T_ActiveWindow.DefineProp("Exe", {Call: (This, Hwnd) => WinGetProcessName(Hwnd)}), T_ActiveWindow.DefineProp("Title", {Call: (This, Hwnd) => WinGetTitle(Hwnd)}), T_ActiveWindow.DefineProp("IsOwn", {Call: (This, Hwnd) => WinGetPID(Hwnd) = ProcessExist()})
	OnExit((*) => (ProcessClose(Pid1), ProcessClose(Pid2), 0)), Run('notepad.exe', , , &Pid1), Run('charmap.exe', , , &Pid2), H1 := WinWait("ahk_pid " Pid1, , 20), H2 := WinWait("ahk_pid " Pid2, , 20), Expect(H1 and H2 ? 1 : 0, 1, "two programs")
	Rules(T_ExcludedPrograms.Rule("charmap.exe")), Front := H1, F_CheckActiveWindow(), Expect(Paused(), 0, "Notepad"), Front := H2, F_CheckActiveWindow(), Expect(Paused(), 1, "charmap"), Front := H1, F_CheckActiveWindow(), Expect(Paused(), 0, "Notepad again")
	Expect(InStr("|" Join(T_ActiveWindow.Programs()) "|", "|charmap.exe|") > 0, 1, "list of running programs: " Join(T_ActiveWindow.Programs())), ProcessClose(Pid1), ProcessClose(Pid2), Rules()
}
Join(List)
{
	local Item, Text := ""
	for Item in List
		Text .= (Text = "" ? "" : "|") Item
	return Text
}
Step("two real programs", RealWindow)
; - - - - windows
Row(n) => o_ExcludedWindow.List.GetText(n, 1) "|" o_ExcludedWindow.List.GetText(n, 2) "|" o_ExcludedWindow.List.GetText(n, 3)
NewRule(Exe, Title)
{
	local E
	Press(o_ExcludedWindow.Add.Hwnd), E := o_ExcludedWindow.Editor, Expect(IsShown(E.Gui.Hwnd), 1), Expect(DllCall("IsWindowEnabled", "Ptr", o_ExcludedWindow.Gui.Hwnd), 0, "the first window waits"), E.Exe.Text := Exe, E.Title.Value := Title, Press(E.Ok.Hwnd)
}
AddChangeDelete()
{
	local W, E
	Rules(), F_GuiExcluded(), W := o_ExcludedWindow, Expect(W.List.GetCount(), 0), Expect(W.Apply.Enabled W.Change.Enabled W.Delete.Enabled, "000")
	NewRule("game.exe", ""), Expect(Row(1), "game.exe||nothing works"), Expect(W.Apply.Enabled W.Change.Enabled W.Delete.Enabled, "111"), Expect(DllCall("IsWindowEnabled", "Ptr", W.Gui.Hwnd), 1), NewRule(" chrome.exe ", "My Bank"), Expect(Row(2), "chrome.exe|My Bank|nothing works")
	Press(W.Apply.Hwnd), Expect(W.Apply.Enabled, 0), Expect(Saved("ExcludedPrograms", "Program2"), "chrome.exe"), Expect(Saved("ExcludedPrograms", "Title2"), "My Bank"), Expect(o_Excluded.Rules.Length, 2)
	W.List.Modify(1, "Select Focus"), Press(W.Change.Hwnd), E := W.Editor, Expect(E.Exe.Text, "game.exe"), E.Exe.Text := "other.exe", Press(E.Cancel.Hwnd), Expect(Row(1), "game.exe||nothing works", "Cancel"), Press(W.Change.Hwnd), W.Editor.Exe.Text := "other.exe", Press(W.Editor.Ok.Hwnd), Expect(Row(1), "other.exe||nothing works"), Expect(o_Excluded.Rules[1].Exe, "game.exe", "not applied yet")
	Press(W.Delete.Hwnd), Expect(W.List.GetCount(), 1), Expect(Row(1), "chrome.exe|My Bank|nothing works"), Press(W.Apply.Hwnd), Expect(Saved("ExcludedPrograms", "Program1"), "chrome.exe"), Expect(V1_IniRead(ini_HADConfig, "ExcludedPrograms", "Program2", "none"), "none"), Press(W.Close.Hwnd), Expect(IsObject(o_ExcludedWindow) ? 1 : 0, 0)
	Set("o_Excluded", ""), F_LoadExcluded(), Expect(o_Excluded.Rules[1].Exe, "chrome.exe", "after a restart"), Rules()
}
Step("window: add, change, delete", AddChangeDelete)
WrongRule()
{
	F_GuiExcluded(), Press(o_ExcludedWindow.Add.Hwnd), Told("name of the program file", () => Press(o_ExcludedWindow.Editor.Ok.Hwnd)), o_ExcludedWindow.Editor.Exe.Text := "C:\x\game.exe", Told("without a folder", () => Press(o_ExcludedWindow.Editor.Ok.Hwnd)), Expect(IsShown(o_ExcludedWindow.Editor.Gui.Hwnd), 1, "it can be corrected")
	Expect(o_ExcludedWindow.Editor.Kinds["Not"].Enabled o_ExcludedWindow.Editor.Kinds["Only"].Enabled o_ExcludedWindow.Editor.List.Enabled, "000", "libraries only with InputHookManager"), Expect(InStr(WinGetText(o_ExcludedWindow.Editor.Gui.Hwnd), "only with InputHookManager") > 0, 1), F_GuiExcludedClose(), Expect(DllCall("IsWindowEnabled", "Ptr", HS3GuiHwnd), 1)
}
Step("window: wrong rule", WrongRule)
MenuPosition()
{
	local M := T_V1.Menus["Configuration"].Handle, Text := Buffer(1024), Before := "", Found := 0
	loop DllCall("GetMenuItemCount", "Ptr", M)
	{
		DllCall("GetMenuStringW", "Ptr", M, "UInt", A_Index - 1, "Ptr", Text, "Int", 500, "UInt", 0x400)
		if (StrGet(Text, "UTF-16") = "Excluded programs…")
			Found := 1, Expect(Before, TransA["Toggle trigger characters (↓ or EndChars)"]), SendMessage(0x111, DllCall("GetMenuItemID", "Ptr", M, "Int", A_Index - 1, "UInt"), 0, HS3GuiHwnd), T_Settle()
		Before := StrGet(Text, "UTF-16")
	}
	Expect(Found, 1), Expect(IsObject(o_ExcludedWindow) ? 1 : 0, 1, "window"), Overlaps(o_ExcludedWindow.Gui.Hwnd, "window"), Inside(o_ExcludedWindow.Gui.Hwnd, "window"), Press(o_ExcludedWindow.Add.Hwnd), Overlaps(o_ExcludedWindow.Editor.Gui.Hwnd, "rule"), Inside(o_ExcludedWindow.Editor.Gui.Hwnd, "rule"), F_GuiExcludedClose()
}
Step("menu and layout", MenuPosition)
