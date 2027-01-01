; Excluded programs: in chosen programs everything is paused, or single libraries do not work. Menu Configuration, Excluded programs. Rules: lib\ExcludedPrograms.ahk, design: docs\ExcludedPrograms.md.
; Single libraries need InputHookManager: then triggerstrings are recognized by this application (Layers.ahk), which can skip some of them. AutoHotkey itself erases a triggerstring before it asks anybody.
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
class T_ActiveWindow	;replaced in tests
{
	static Hwnd() => DllCall("GetForegroundWindow", "Ptr")
	static Title(Hwnd) => this.Safe(() => WinGetTitle(Hwnd), "")
	static IsOwn(Hwnd) => this.Safe(() => WinGetPID(Hwnd), 0) = DllCall("GetCurrentProcessId")

	static Process(Hwnd) => this.Safe(() => WinGetProcessName(Hwnd), "")	;a method: an arrow function does not see a variable of the loop "for"

	static Safe(Fn, OnFail)	;the window may be closed in the meantime
	{
		try
			return Fn()
		return OnFail
	}

	static Exe(Hwnd)
	{
		local Exe := this.Process(Hwnd), Child := 0, Name := ""
		if (Exe = "ApplicationFrameHost.exe")	;common frame of programs from Microsoft Store: the real program is inside
			for Child in this.Safe(() => WinGetControlsHwnd(Hwnd), [])
				if ((Name := this.Process(Child)) != "" and Name != Exe)
					return Name
		return Exe
	}

	static Programs()	;which have a window now
	{
		local Hwnd := 0, Exe := "", Names := Map(), List := []
		for Hwnd in WinGetList()
			if (this.Title(Hwnd) != "") and ((Exe := this.Exe(Hwnd)) != "") and (!this.IsOwn(Hwnd))
				Names[StrLower(Exe)] := Exe
		for , Exe in Names
			List.Push(Exe)
		return List
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Suspend(Reason, IsOn)	;"search": the window Search is active, "program": an excluded program is active. Hotstrings and hotkeys work again when there is no reason any more
{
	static	Reasons := Map()
	if (IsOn)
		Reasons[Reason] := true
	else if (Reasons.Has(Reason))
		Reasons.Delete(Reason)
	TraySetIcon(, , true)	;otherwise the icon would change into the letter S
	Suspend(Reasons.Count > 0)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadExcluded()
{
	global	o_Excluded, ini_HADConfig
	o_Excluded := T_ExcludedPrograms(T_ExcludedPrograms.Load(ini_HADConfig, "ExcludedPrograms"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_StartExcluded()	;also after each change of the rules. Without rules nothing is checked
{
	global	o_Excluded
	static	Hook := 0, Callback := CallbackCreate((*) => SetTimer(F_CheckActiveWindow, -1), , 7)

	if (o_Excluded.Rules.Length) and (!Hook)
		Hook := DllCall("SetWinEventHook", "UInt", 3, "UInt", 3, "Ptr", 0, "Ptr", Callback, "UInt", 0, "UInt", 0, "UInt", 0, "Ptr")	;3 = EVENT_SYSTEM_FOREGROUND: Windows tells that another window is active
	else if (!o_Excluded.Rules.Length) and (Hook)
		DllCall("UnhookWinEvent", "Ptr", Hook), Hook := 0
	F_CheckActiveWindow(true)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CheckActiveWindow(IsChanged := false)	;IsChanged: rules were changed
{
	global	o_Excluded, o_ActiveProgram, ini_UseManager
	local	A := o_ActiveProgram, Hwnd := T_ActiveWindow.Hwnd(), Title := "", IsTitle := false, M := ""

	if (!Hwnd)	;one window is closed and the next one is not active yet
		return
	if (Hwnd != A.Hwnd)
		A.Hwnd := Hwnd, A.Exe := T_ActiveWindow.Exe(Hwnd), A.IsOwn := T_ActiveWindow.IsOwn(Hwnd), IsChanged := true
	if (IsTitle := o_Excluded.IsTitleNeeded(A.Exe))
		Title := T_ActiveWindow.Title(Hwnd)
	SetTimer(F_CheckTitle, IsTitle ? 500 : 0)
	if (!IsChanged) and (Title == A.Title)
		return
	A.Title := Title, M := A.IsOwn ? {IsAll: false, Skip: Map()} : o_Excluded.Match(A.Exe, Title)	;definitions can be tried in the own sandbox
	if (M.IsAll != A.IsAll)
		A.IsAll := M.IsAll, F_PauseInProgram(A)
	F_SkipLibraries(ini_UseManager ? M.Skip : Map())
}
F_CheckTitle() => F_CheckActiveWindow()	;e.g. another page in a web browser
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_PauseInProgram(A)
{
	global	ini_TTCn, v_InputString, v_Qinput
	F_Suspend("program", A.IsAll)
	F_DestroyTriggerstringTips(ini_TTCn)
	v_InputString := "", v_Qinput := ""
	F_ResetRecognition()
	A_IconTip := A.IsAll ? SubStr(A_ScriptName, 1, -4) . ": " . Format(F_Text("paused in {1}"), A.Exe) : ""	;"" = name of the script
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SkipLibraries(Skip)
{
	global	o_Layers, a_SkippedLibraries
	local	Name := "", Old := "", New := "", Layer := ""
	for Name in a_SkippedLibraries
		Old .= Name . "|"
	for Name in Skip
		New .= Name . "|"
	if (Old == New)
		return
	a_SkippedLibraries := Skip
	for Layer in o_Layers.List
		Layer.Skip := Skip
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_IsTipSkipped(Item)	;Item: row of a_Combined. The same row may come from several libraries
{
	global	a_TipLibraries, a_SkippedLibraries
	local	Library := ""
	if (!a_TipLibraries.Has(Item))
		return false
	for Library in a_TipLibraries[Item]
		if (!a_SkippedLibraries.Has(Library))
			return false
	return true
}
; - - - - - - - - - - - - - - window "Excluded programs" - - - - - - - - - - - - - -
F_GuiExcluded()
{
	global	;assume-global mode of operation
	local	W := "", Width := c_FontSize * 62, Button := c_FontSize * 9

	if (IsObject(o_ExcludedWindow))
		F_GuiExcludedClose()
	W := o_ExcludedWindow := {Rules: [], Editor: "", IsFilling: false}
,	W.Gui := Gui("-Resize -MaximizeBox -MinimizeBox +Owner" . %ini_WhichGui%GuiHwnd, A_ScriptName . ":" . A_Space . F_Text("Excluded programs"))
,	W.Gui.MarginX := c_xmarg, W.Gui.MarginY := c_ymarg, W.Gui.BackColor := c_WindowColor
	W.Gui.SetFont("s" . c_FontSize . " norm c" . c_FontColor, c_FontType)
	W.Gui.OnEvent("Close", (*) => F_GuiExcludedAskAndClose()), W.Gui.OnEvent("Escape", (*) => F_GuiExcludedAskAndClose())
	F_CopyRules(o_Excluded.Rules, W.Rules)
	W.Gui.AddText("w" . Width, F_Text("In these programs nothing is replaced, or only chosen libraries work. Only rules with a tick are used."))
	W.List := W.Gui.AddListView("r12 w" . Width . " Checked -Multi NoSort Background" . c_ControlColor, [F_Text("Program"), F_Text("Title of the window contains"), F_Text("What happens there")])
	W.List.OnEvent("ItemCheck", F_GuiExcludedTicked), W.List.OnEvent("ItemSelect", (*) => F_GuiExcludedButtons()), W.List.OnEvent("DoubleClick", (List, Row) => Row ? F_GuiRule(Row) : 0)
	W.Add := W.Gui.AddButton("w" . Button, F_Text("Add…")), W.Add.OnEvent("Click", (*) => F_GuiRule(0))
	W.Change := W.Gui.AddButton("x+m yp wp", F_Text("Change…")), W.Change.OnEvent("Click", (*) => F_GuiRule(W.List.GetNext()))
	W.Delete := W.Gui.AddButton("x+m yp wp", F_Text("Delete")), W.Delete.OnEvent("Click", (*) => F_GuiExcludedDelete())
	W.Apply := W.Gui.AddButton("Default Disabled xm y+" . 2 * c_ymarg . " w" . Button, TransA["Apply"]), W.Apply.OnEvent("Click", (*) => F_GuiExcludedSave())
	W.Close := W.Gui.AddButton("x+m yp wp", TransA["Close"]), W.Close.OnEvent("Click", (*) => F_GuiExcludedAskAndClose())
	W.Cancel := W.Gui.AddButton("x+m yp wp", TransA["Cancel"]), W.Cancel.OnEvent("Click", (*) => F_GuiExcludedClose())
	F_GuiExcludedFill(1)
	F_GuiLayersShow(W)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CopyRules(From, To)
{
	local	Rule := ""
	To.Length := 0
	for Rule in From
		To.Push(T_ExcludedPrograms.Rule(Rule.Exe, Rule.Title, Rule.Kind, Rule.Libraries.Clone(), Rule.On))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_RuleText(Rule)	;the last column
{
	global	ini_UseManager
	local	Library := "", Names := ""
	if (Rule.Kind = "All")
		return F_Text("nothing works")
	for Library in Rule.Libraries
		Names .= (Names = "" ? "" : ", ") . Library
	return Format(Rule.Kind = "Not" ? F_Text("these libraries do not work: {1}") : F_Text("these libraries work only there: {1}"), Names) . (ini_UseManager ? "" : A_Space . F_Text("(not used: InputHookManager is switched off)"))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiExcludedFill(Selected)	;list of rules
{
	global	o_ExcludedWindow, c_FontSize
	local	W := o_ExcludedWindow, Rule := ""
	W.IsFilling := true, W.List.Delete()
	for Rule in W.Rules
		W.List.Add(Rule.On ? "Check" : "", Rule.Exe, Rule.Title, F_RuleText(Rule))
	W.List.ModifyCol(1, c_FontSize * 16), W.List.ModifyCol(2, c_FontSize * 18), W.List.ModifyCol(3, "AutoHdr")
	if (W.Rules.Length)
		W.List.Modify(Min(Selected, W.Rules.Length), "Select Focus Vis")
	W.IsFilling := false, F_GuiExcludedButtons()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiExcludedButtons()	;only those which have something to do
{
	global	o_ExcludedWindow, o_Excluded
	local	W := o_ExcludedWindow, IsSelected := W.List.GetNext() > 0, IsChanged := !T_ExcludedPrograms.Same(W.Rules, o_Excluded.Rules)
	W.Change.Enabled := IsSelected, W.Delete.Enabled := IsSelected
	if (!IsChanged) and (DllCall("GetFocus", "Ptr") = W.Apply.Hwnd)
		W.Close.Focus()
	W.Apply.Enabled := IsChanged
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiExcludedTicked(List, Row, IsTicked)
{
	global	o_ExcludedWindow
	local	W := o_ExcludedWindow
	if (!IsObject(W)) or (W.IsFilling) or (!Row)
		return
	W.Rules[Row].On := IsTicked ? true : false, F_GuiExcludedButtons()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiExcludedDelete()
{
	global	o_ExcludedWindow
	local	W := o_ExcludedWindow, Row := W.List.GetNext()
	if (Row)
		W.Rules.RemoveAt(Row), F_GuiExcludedFill(Row)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiExcludedAskAndClose()	;the same rules as in the other windows with settings, see ApplyClose.ahk
{
	global	o_ExcludedWindow
	o_ExcludedWindow.Gui.Opt("+OwnDialogs")
	if (o_ExcludedWindow.Apply.Enabled) and (F_AskToSave())
		F_GuiExcludedSave()
	F_GuiExcludedClose()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiExcludedSave()
{
	global	o_ExcludedWindow, o_Excluded, ini_HADConfig
	F_CopyRules(o_ExcludedWindow.Rules, o_Excluded.Rules)
	T_ExcludedPrograms.Save(o_Excluded.Rules, ini_HADConfig, "ExcludedPrograms")
	F_RefreshTips(), F_StartExcluded(), F_GuiExcludedButtons()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiExcludedClose()	;without saving
{
	global	o_ExcludedWindow
	local	W := o_ExcludedWindow
	if (IsObject(W.Editor))
		W.Editor.Gui.Destroy()
	F_GuiMain("Enabled")	;before the window is closed, otherwise another program would become active
	o_ExcludedWindow := "", W.Gui.Destroy()
}
; - - - - - - - - - - - - - - window with one rule - - - - - - - - - - - - - -
F_GuiRule(Row)	;0 = a new rule
{
	global	;assume-global mode of operation
	local	W := o_ExcludedWindow, Rule := Row ? W.Rules[Row] : T_ExcludedPrograms.Rule(""), E := {Row: Row, Kinds: Map()}, Width := c_FontSize * 45, Library := "", value := "", i := 0, Kind := "", X := 0, Y := 0

	if (IsObject(W.Editor))
		W.Editor.Gui.Destroy()
	W.Editor := E, E.Gui := Gui("-Resize -MaximizeBox -MinimizeBox +Owner" . W.Gui.Hwnd, F_Text("Excluded programs") . ":" . A_Space . (Row ? F_Text("change the rule") : F_Text("new rule")))
,	E.Gui.MarginX := c_xmarg, E.Gui.MarginY := c_ymarg, E.Gui.BackColor := c_WindowColor
	E.Gui.SetFont("s" . c_FontSize . " norm c" . c_FontColor, c_FontType)
	E.Gui.OnEvent("Close", (*) => F_GuiRuleClose()), E.Gui.OnEvent("Escape", (*) => F_GuiRuleClose())
	E.Gui.AddText(, F_Text("Program: choose it from the list of running ones, or type the name of its file, e.g. game.exe"))
	E.Exe := E.Gui.AddComboBox("r15 w" . Width, T_ActiveWindow.Programs()), E.Exe.Text := Rule.Exe
	E.Gui.AddText(, F_Text("Title of the window contains (optional; useful for pages in a web browser)"))
	E.Title := E.Gui.AddEdit("r1 w" . Width, Rule.Title)
	for i, Kind in ["All", "Not", "Only"]
		E.Kinds[Kind] := E.Gui.AddRadio((i = 1 ? "Group y+" . 2 * c_ymarg : "") . (Rule.Kind = Kind ? " Checked" : ""), F_Text(i = 1 ? "Nothing works there: no hotstrings, tips, commands and shortcuts" : i = 2 ? "The chosen libraries do not work there" : "The chosen libraries work only there")), E.Kinds[Kind].OnEvent("Click", (*) => F_GuiRuleKind())
	E.List := E.Gui.AddListView("r10 w" . Width . " Checked -Multi -Hdr NoSort Background" . c_ControlColor, [""])
	for Library, value in ini_LoadLib
	{
		Library := RegExReplace(Library, "i)\.csv$")
		E.List.Add(F_IsInList(Library, Rule.Libraries) ? "Check" : "", Library)
	}
	for Library in Rule.Libraries	;e.g. it was deleted, or is not on this computer
		if (!ini_LoadLib.Has(Library . ".csv"))
			E.List.Add("Check", Library)
	E.List.ModifyCol(1, "AutoHdr Sort")
	if (!ini_UseManager)
		E.Gui.AddText("w" . Width, F_Text("Single libraries can be chosen only with InputHookManager: menu Configuration → Use InputHookManager and layers → enable."))
	E.Ok := E.Gui.AddButton("Default w" . c_FontSize * 9, TransA["OK"]), E.Ok.OnEvent("Click", (*) => F_GuiRuleOk())
	E.Cancel := E.Gui.AddButton("x+m yp wp", TransA["Cancel"]), E.Cancel.OnEvent("Click", (*) => F_GuiRuleClose())
	F_GuiRuleKind()
	W.Gui.Opt("+Disabled"), W.Gui.GetPos(&X, &Y), E.Gui.Show("AutoSize x" . X + 4 * c_xmarg . " y" . Max(0, Y + 2 * c_ymarg))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiRuleKind()	;the list of libraries is available only if it is necessary
{
	global	o_ExcludedWindow, ini_UseManager
	local	E := o_ExcludedWindow.Editor
	E.Kinds["Not"].Enabled := ini_UseManager ? true : false, E.Kinds["Only"].Enabled := ini_UseManager ? true : false
	E.List.Enabled := ini_UseManager and !E.Kinds["All"].Value
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiRuleOk()
{
	global	o_ExcludedWindow, TransA
	local	W := o_ExcludedWindow, E := W.Editor, Rule := T_ExcludedPrograms.Rule(Trim(E.Exe.Text), E.Title.Value), Row := 0, Problem := ""
	Rule.Kind := E.Kinds["Not"].Value ? "Not" : E.Kinds["Only"].Value ? "Only" : "All"
	if (Rule.Kind != "All")
		while (Row := E.List.GetNext(Row, "Checked"))
			Rule.Libraries.Push(E.List.GetText(Row))
	if (E.Row)
		Rule.On := W.Rules[E.Row].On
	if (Problem := T_ExcludedPrograms.Problem(Rule))
	{
		E.Gui.Opt("+OwnDialogs")
		V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], Problem = "Program" ? F_Text("Enter the name of the program file, e.g. game.exe (without a folder).") : F_Text("Choose at least one library."))
		return
	}
	if (E.Row)
		W.Rules[E.Row] := Rule
	else
		W.Rules.Push(Rule), E.Row := W.Rules.Length
	Row := E.Row, F_GuiRuleClose(), F_GuiExcludedFill(Row)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiRuleClose()
{
	global	o_ExcludedWindow
	local	W := o_ExcludedWindow, E := W.Editor
	W.Editor := "", W.Gui.Opt("-Disabled"), E.Gui.Destroy()
}
