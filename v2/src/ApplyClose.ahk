; Buttons Apply, Close and Cancel: the same rules for each tab of the windows "Events: signaling" and "Events: styling", and for "Layers configuration":
; Apply	is dimmed if there is nothing to be applied: just after opening, after Apply, and if the previous values were chosen again.
; Close	asks if changed values should be saved or rejected, if there are any. The same if the window is closed with "x" or Esc, or if a changed tab is left.
; Cancel	rejects changed values without a question. The next time the saved values are displayed.
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_AskToSave()	;returns true if changed values have to be saved, false if they have to be rejected
{
	global	TransA, V1_MsgResult
	V1_MsgBox("36", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["question"], TransA["You've changed at least one configuration parameter, but didn't yet apply it."] . "`n`n" . F_Text("Do you want to save the changed values?") . "`n`n" . F_Text("Yes: save them.") . "`n" . F_Text("No: reject them."))
	return V1_MsgResult = "Yes"
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_State(Ids)	;all values which are displayed now
{
	local	Id := 0, Text := ""
	for Id in Ids
		Text .= V1_GuiControlGet("", Id) . "|"
	return Text
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShowApply(IsChanged, Apply, Close)
{
	if (!IsChanged) and (DllCall("GetFocus", "Ptr") = Apply)	;keys would not work if a dimmed button was active
		V1_GuiControl("Focus", Close)
	V1_GuiControl(IsChanged ? "Enable" : "Disable", Apply)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CallIfChanged(Ids, Fn)
{
	local	Id := 0, Ctrl := ""
	for Id in Ids
		Ctrl := GuiCtrlFromHwnd(Id), Ctrl.OnEvent(Ctrl.Type = "Radio" or Ctrl.Type = "CheckBox" ? "Click" : "Change", Fn)
}
; - - - - - - - - - - - - - - window "Events: signaling" - - - - - - - - - - - - - -
F_EvTabs()	;tabs: controls with values, button Apply, button Close
{
	static	Tabs := Map("BH", ["R1,R2,R3,R4,R5,R6,R7,R8,S1,DDL1,S3", "B3", "B4"], "MH", ["R1,R2,R3,R4,DDL1,S2", "B2", "B3"], "UH", ["R1,R2,R3,R4,R5,R6,R7,R8,S1,DDL1,S3", "B3", "B4"]
		, "Tt", ["R1,R2,R3,R4,R5,R6,C1,C2,S1,S2,DDL1,DDL2", "B2", "B3"], "AT", ["R1,R2", "B2", "B3"], "SM", ["R1,R2", "B2", "B3"])
	return Tabs
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvTabOf(Text)	;title of the tab -> its short name
{
	global	TransA
	local	Name := "", Title := ""
	for Name, Title in Map("BH", "Basic hotstring is triggered", "MH", "Menu hotstring is triggered", "UH", "Undid the last hotstring", "Tt", "Triggerstring tips", "AT", "Active triggerstring tips", "SM", "Static triggerstring / hotstring menus")
		if (TransA[Title] = Text)
			return Name
	return ""
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvIds(Tab)
{
	global	;assume-global mode of operation
	local	Ids := []
	loop parse, F_EvTabs()[Tab][1], ","
		Ids.Push(IdEv%Tab%_%A_LoopField%)
	return Ids
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvForEachTab(Fn)
{
	local	Tab := ""
	for Tab in F_EvTabs()
		Fn(Tab)
}

F_EvWatchChanges() => F_EvForEachTab((Tab) => F_CallIfChanged(F_EvIds(Tab), (*) => F_EvShowApply(Tab)))
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvApplied(Tab)	;values of the tab are in use now
{
	global	a_EvApplied
	a_EvApplied[Tab] := F_State(F_EvIds(Tab)), F_EvShowApply(Tab)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvIsChanged(Tab)
{
	global	a_EvApplied
	return a_EvApplied.Has(Tab) and F_State(F_EvIds(Tab)) != a_EvApplied[Tab]
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvShowApply(Tab)
{
	global	;assume-global mode of operation
	F_ShowApply(F_EvIsChanged(Tab), IdEv%Tab%_%F_EvTabs()[Tab][2]%, IdEv%Tab%_%F_EvTabs()[Tab][3]%)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvApply(Tab)	;the same as the button Apply
{
	local	Name := "F_Ev" . Tab . "_" . F_EvTabs()[Tab][2]
	%Name%()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvReject()	;the saved values are displayed again
{
	global	;assume-global mode of operation
	F_GuiEvents_LoadValues()
	V1_Gui("GuiEvents: Submit", "NoHide")
	F_EvUpdateTab()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvTab3()	;another tab was chosen
{
	global	;assume-global mode of operation
	local	Left := F_EvTabOf(EvTab3)	;the variable is changed by Submit, so now it is the previous tab

	V1_Gui("GuiEvents: Submit", "NoHide")
	if (Left != "") and (EvTab3 != "") and (F_EvTabOf(EvTab3) != Left) and (F_EvIsChanged(Left))
		if (F_AskToSave())
			F_EvApply(Left)
		else
			F_EvReject()
	F_EvUpdateTab()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EvClose(IsCancelled)
{
	global	;assume-global mode of operation
	local	Changed := [], Tab := ""

	F_EvForEachTab((Name) => F_EvIsChanged(Name) ? Changed.Push(Name) : 0)
	if (Changed.Length) and (!IsCancelled) and (F_AskToSave())
	{
		for Tab in Changed
			F_EvApply(Tab)
	}
	else if (Changed.Length)
		F_EvReject()
	V1_Gui("Tt_HWT: Hide"), V1_Gui("TTDemo: Destroy")	;tests of tooltips
	F_GuiMain("Enabled")	;before this window is hidden, otherwise another program would become active
	V1_Gui("GuiEvents: Hide")
}
F_EvButtonClose() => F_EvClose(false)
F_EvButtonCancel() => F_EvClose(true)
GuiEventsGuiClose() => F_EvClose(false)	;x
GuiEventsGuiEscape() => F_EvClose(false)
; - - - - - - - - - - - - - - window "Events: styling" - - - - - - - - - - - - - -
F_StTabOf(Text)	;title of the tab -> its short name
{
	global	TransA
	local	Name := "", Title := ""
	for Name, Title in F_StTabs()
		if (TransA[Title] = Text)
			return Name
	return ""
}

F_StTabs()
{
	static	Tabs := Map("TT", "Triggerstring tips styling", "HM", "Hotstring menu styling", "AT", "Active triggerstring tips styling", "HT", "Tooltip: `"Hotstring was triggered`"", "UH", "Tooltip: `"Undid the last hotstring`"")
	return Tabs
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_StIds(Tab)
{
	global	;assume-global mode of operation
	return [Id%Tab%styling_DDL1, Id%Tab%styling_E1, Id%Tab%styling_DDL2, Id%Tab%styling_E2, Id%Tab%styling_DDL3, Id%Tab%styling_DDL4]
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_StPrepare()	;the window was just created and the saved values are displayed
{
	local	Tab := ""
	for Tab in F_StTabs()
		F_StApplied(Tab), F_CallIfChanged(F_StIds(Tab), ((Name, *) => F_StShowApply(Name)).Bind(Tab))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_StApplied(Tab)
{
	global	a_StApplied
	a_StApplied[Tab] := F_State(F_StIds(Tab)), F_StShowApply(Tab)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_StIsChanged(Tab)
{
	global	a_StApplied
	return F_State(F_StIds(Tab)) != a_StApplied[Tab]
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_StShowApply(Tab)
{
	global	;assume-global mode of operation
	if (Tab != "")
		F_ShowApply(F_StIsChanged(Tab), Id%Tab%styling_B6, Id%Tab%styling_B7)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_StHideTests()	;results of the button "Test styling"
{
	local	Tab := ""
	for Tab in F_StTabs()
		V1_Gui(Tab . "Demo: Destroy")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EventsStylingTab3()	;another tab was chosen
{
	global	;assume-global mode of operation
	local	Left := F_StTabOf(EventsStylingTab3)	;the variable is changed by Submit, so now it is the previous tab

	F_StHideTests()
	V1_Gui("EventsStyling: Submit", "NoHide")
	if (Left = "") or (F_StTabOf(EventsStylingTab3) = Left) or (!F_StIsChanged(Left))
		return
	if (!F_AskToSave())
		F_GS_LV_Dynamic(Left), F_StApplied(Left)
	else if (!F_EventsStyling_Apply(Left))
		F_StReturn(Left)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_StReturn(Tab)	;a color is wrong: back to its tab
{
	V1_GuiControl("EventsStyling: ChooseString", "EventsStylingTab3", TransA[F_StTabs()[Tab]])
	V1_Gui("EventsStyling: Submit", "NoHide")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_StClose(IsCancelled)
{
	global	;assume-global mode of operation
	local	Changed := [], Tab := ""

	V1_Gui("EventsStyling: Submit", "NoHide")
	for Tab in F_StTabs()
		if (F_StIsChanged(Tab))
			Changed.Push(Tab)
	if (Changed.Length) and (!IsCancelled) and (F_AskToSave())
		for Tab in Changed
			if (!F_EventsStyling_Apply(Tab))
				return F_StReturn(Tab)	;the window stays, so the color can be corrected
	F_StHideTests()
	F_GuiMain("Enabled")	;before this window is closed, otherwise another program would become active
	V1_Gui("EventsStyling: Destroy")
}
F_StButtonApply()
{
	global	EventsStylingTab3
	V1_Gui("EventsStyling: Submit", "NoHide")
	F_EventsStyling_Apply(F_StTabOf(EventsStylingTab3))
}
F_StButtonClose() => F_StClose(false)
F_StButtonCancel() => F_StClose(true)
EventsStylingGuiClose() => F_StClose(false)	;x
EventsStylingGuiEscape() => F_StClose(false)
