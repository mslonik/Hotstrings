;Windows are created hidden, so the test does not disturb work.
#Requires AutoHotkey v2.0
#Include TestCommon.ahk
#Include ..\lib\GuiV1.ahk
global IdA := 0, IdB := 0, IdC := 0, IdLV := 0, WinHwnd := 0, v_Text := "", v_List := "", v_Radio := "", v_R1 := "", v_R2 := "", v_Check := "", v_Slide := "", T_Log := ""
T_RunAll()

F_TestLabel()	;no parameters, as most of functions in Hotstrings
{
	global T_Log .= V1_A_Gui "/" V1_A_GuiControl "/" V1_A_GuiEvent " "
}

F_TestMenu(ItemName, ItemPos, MenuName)
{
	global T_Log .= MenuName "/" ItemName "/" ItemPos "/" V1_A_ThisMenuItem " "
}

TstGuiSize(Hwnd, EventInfo, Width, Height)
{
	global T_Log .= "size" (Hwnd = WinHwnd) " "
}

TstGuiClose()
{
	global T_Log .= "close "
}

Test_NewStoresHandleAndSetsDefault()
{
	V1_Gui("Tst: New", "+HwndWinHwnd -Resize", "Title")
	T_Equal(WinHwnd, T_V1.Guis["tst"].Gui.Hwnd), T_Equal(T_V1.Default, "Tst"), T_Equal(T_V1.Guis["Tst"].Gui.Title, "Title")
	V1_Gui("Tst:Destroy")
	T_Equal(T_V1.Guis.Has("Tst"), 0)
	V1_Gui("Tst: Hide"), V1_Gui("Tst: -Disabled")	;not existing window: no error
	T_Equal(T_V1.Guis.Has("Tst"), 0)
}

Test_ContentOfControls()
{
	V1_Gui("Tst: New", "+HwndWinHwnd")
	V1_Gui("Tst: Add", "Edit", "x0 y0 HwndIdA vv_Text r2", "abc")
	V1_Gui("Tst: Add", "DropDownList", "HwndIdB vv_List", "one|two||three")
	T_Equal(V1_GuiControlGet("", IdA), "abc"), T_Equal(V1_GuiControlGet("", IdB), "two"), T_Equal(V1_GuiControlGet("Tst:", "v_List"), "two")
	V1_GuiControl("", IdA, "x`ny"), V1_GuiControl("", IdB, "|a|b")
	T_Equal(V1_GuiControlGet("", IdA), "x`ny"), T_Equal(V1_GuiControlGet("", IdB), "")
	V1_GuiControl("ChooseString", IdB, "b"), T_Equal(V1_GuiControlGet("", IdB), "b")
	V1_GuiControl("Choose", IdB, 1), T_Equal(V1_GuiControlGet("", IdB), "a")
	V1_GuiControl("Choose", IdB, "b"), T_Equal(V1_GuiControlGet("", IdB), "b")	;v1 accepted also text
	T_Equal(V1_GuiControl("ChooseString", IdB, "missing"), 0), T_Equal(V1_GuiControl("", "missing", "x"), 0)
	V1_GuiControl("", IdB, "c||"), T_Equal(V1_GuiControlGet("", IdB), "c")
}

Test_OwnDelimiter()	;hotstrings may contain "|"
{
	V1_Gui("Tst: New", "+AlwaysOnTop +Delimiter‖")
	V1_Gui("Tst: Add", "Listbox", "HwndIdA r3", "a|b‖c")
	V1_GuiControl("Choose", IdA, 1)
	T_Equal(V1_GuiControlGet("", IdA), "a|b")
}

Test_SubmitSetsVariables()
{
	V1_Gui("Tst: New")
	V1_Gui("Tst: Add", "Edit", "vv_Text", "007")
	V1_Gui("Tst: Add", "Radio", "vv_Radio", "a"), V1_Gui("Tst: Add", "Radio", "Checked", "b")
	V1_Gui("Tst: Add", "Checkbox", "vv_Check Checked", "c")
	V1_Gui("Tst: Add", "Radio", "vv_R1", "d"), V1_Gui("Tst: Add", "Radio", "vv_R2 Checked", "e")
	V1_Gui("Tst: Add", "Slider", "vv_Slide Range1-100 ToolTipBottom", "50")
	V1_Gui("Tst: Add", "DropDownList", "vv_List AltSubmit", "x|y||")
	V1_Gui("Tst: Submit", "NoHide")
	T_Equal(v_Text, "007"), T_Equal(v_Radio, 2), T_Equal(v_Check, 1), T_Equal(v_R1 v_R2, "01"), T_Equal(v_Slide, 50), T_Equal(v_List, 2)
}

Test_MoveAndPosition()
{
	V1_Gui("Tst: New")
	V1_Gui("Tst: Add", "Text", "x0 y0 HwndIdA", "abc")
	V1_GuiControl("Move", IdA, "x+10 y+20.5 w100")
	local P := V1_ControlPos("Pos", IdA)
	T_Equal(P.X " " P.Y " " P.W, "10 20 100")
	V1_GuiControl("Move", IdA, "x30y40w50 h 12"), P := V1_ControlPos("Pos", IdA)	;also without spaces
	T_Equal(P.X " " P.Y " " P.W " " P.H, "30 40 50 12"), V1_GuiControl("Move", IdA, "x10")
	V1_GuiControl("MoveDraw", IdA, "y5"), P := V1_ControlPos("Pos", IdA)
	T_Equal(P.X " " P.Y, "10 5"), T_Equal(V1_ControlPos("Pos", 0).X, "")
}

Test_PositionInsideTabIsCountedFromItsPage()	;as in v1, otherwise tabs cover the first controls
{
	V1_Gui("Tst: New"), V1_Gui("Tst: Font", "s10")
	V1_Gui("Tst: Add", "Tab3", "HwndIdLV w200", "first long name||second long name|third long name")
	V1_Gui("Tst: Add", "Text", "HwndIdA", "abc")
	V1_GuiControl("Move", IdA, "x10 y12")
	V1_Gui("Tst: Show", "Hide AutoSize")
	local P := V1_ControlPos("Pos", IdA), Y := 0, TabY := 0
	T_Equal(P.X " " P.Y, "10 12")
	GuiCtrlFromHwnd(IdA).GetPos(, &Y), GuiCtrlFromHwnd(IdLV).GetPos(, &TabY)
	T_Equal(Y >= TabY + 12 + 15, 1, "below the names of tabs")
}

Test_StateOfControls()
{
	V1_Gui("Tst: New")
	V1_Gui("Tst: Add", "Button", "HwndIdA", "&OK"), V1_Gui("Tst: Add", "Checkbox", "HwndIdB", "c")
	V1_GuiControl("Disable", IdA), T_Equal(V1_GuiControlGet("Enabled", IdA), 0)
	V1_GuiControl("Tst: Enable", "&OK"), T_Equal(V1_GuiControlGet("Enabled", IdA), 1)
	V1_GuiControl("Hide", IdA), T_Equal(V1_GuiControlGet("Visible", IdA), 0)
	V1_GuiControl("", IdB, 1), T_Equal(V1_GuiControlGet("", IdB), 1)
	V1_GuiControl("", IdB, "new"), T_Equal(GuiCtrlFromHwnd(IdB).Text, "new")
}

Test_LabelsGetNameOfWindowAndControl()
{
	global T_Log := ""
	V1_Gui("Tst: New"), V1_Gui("Other: New")
	V1_Gui("Tst: Add", "Button", "HwndIdA gF_TestLabel", "Go"), V1_Gui("Tst: Add", "Checkbox", "HwndIdB vv_Check", "c")
	ControlClick(IdA, WinHwnd), Sleep(50)
	SendMessage(0xF5, 0, 0, IdA), Sleep(50)	;BM_CLICK
	T_Equal(InStr(T_Log, "Tst/Go/Normal ") > 0, 1), T_Equal(V1_A_Gui, ""), T_Equal(T_V1.Default, "Other")
	T_Log := "", V1_GuiControl("+gF_TestLabel", IdB)
	SendMessage(0xF5, 0, 0, IdB), Sleep(50)
	T_Equal(T_Log, "Tst/v_Check/Normal ")
	V1_Gui("Other: Destroy")
}

F_TestTooltip(Text, *)
{
	global T_Log .= Text " "
}

Test_LabelMayBeFunctionObject()
{
	global T_Log := ""
	V1_Gui("Tst: New"), V1_Gui("Tst: Add", "Button", "HwndIdA", "Info")
	V1_GuiControl("+g", IdA, F_TestTooltip.Bind("help"))
	SendMessage(0xF5, 0, 0, IdA), Sleep(50)
	T_Equal(T_Log, "help ")
	T_Log := "", V1_GuiControl("-g", IdA), SendMessage(0xF5, 0, 0, IdA), Sleep(50)
	T_Equal(T_Log, "")
}

Test_EmptyNameMeansDefaultWindow()	;e.g. V1_A_Gui . ": +Disabled" if there is no A_Gui
{
	V1_Gui("Tst: New", "+HwndWinHwnd"), V1_Gui(": +Disabled")
	T_Equal(WinGetStyle(WinHwnd) & 0x8000000 != 0, 1), V1_Gui(": -Disabled"), T_Equal(WinGetStyle(WinHwnd) & 0x8000000, 0)
}

Test_EventsOfWindow()
{
	global T_Log := ""
	V1_Gui("Tst: New", "+HwndWinHwnd")
	V1_Gui("Tst: Show", "Hide x y5 w200 h100"), Sleep(50)
	T_Equal(InStr(T_Log, "size1") > 0, 1)
	SendMessage(0x10, 0, 0, WinHwnd), Sleep(50)	;WM_CLOSE
	T_Equal(InStr(T_Log, "close") > 0, 1)
}

Test_ListView()
{
	V1_Gui("Tst: New")
	V1_Gui("Tst: Add", "ListView", "HwndIdLV LV0x1 +AltSubmit Grid -Multi", "En|T|O")
	V1_Gui("Tst: Default")
	V1_LV_Add("", "En", "b", "*Z"), V1_LV_Add("Select", "Dis", "a", "")
	T_Equal(V1_LV_GetCount(), 2), T_Equal(V1_LV_GetNext(), 2), T_Equal(V1_LV_GetNext("S"), 2), T_Equal(V1_LV_GetText(2, 2), "a")
	V1_LV_ModifyCol(2, "Sort"), T_Equal(V1_LV_GetText(1, 2), "a")
	V1_LV_Modify(1, "Col2", "c", "Z"), T_Equal(V1_LV_GetText(1, 1) V1_LV_GetText(1, 2) V1_LV_GetText(1, 3), "DiscZ")
	T_Equal(V1_LV_GetText(9, 1), "")
	V1_LV_Delete(1), T_Equal(V1_LV_GetCount(), 1), V1_LV_Delete(), T_Equal(V1_LV_GetCount(), 0)
}

F_TestOtherThread()
{
	global T_Log .= T_V1.Default " "
	V1_Gui("Other: New"), T_Log .= T_V1.Default " "
}

Test_DefaultWindowBelongsToThread()	;e.g. the tips window created by a timer in the middle of a search
{
	global T_Log := ""
	V1_Gui("Tst: New"), V1_Gui("Tst: Add", "ListView", "HwndIdLV", "A"), V1_LV_Add("", "x")
	Critical("Off"), SetTimer(F_TestOtherThread, -1), Sleep(60)
	T_Equal(SubStr(T_Log, -6), "Other "), T_Equal(T_V1.Default, "Tst"), V1_LV_Add("", "y"), T_Equal(V1_LV_GetCount(), 2)
	V1_Gui("Other: Destroy")
}

Test_WindowDestroyedTwice()	;an other thread destroys the same window, or creates it again, in the middle of its destruction
{
	local n := 0, New := ""
	T_V1.Guis["Tst"] := {Name: "Tst", Gui: {Destroy: (*) => (++n = 1 ? V1_Gui("Tst: Destroy") : 0)}}
	V1_Gui("Tst: Destroy"), T_Equal(T_V1.Guis.Has("Tst"), 0), T_Equal(n, 1)
	T_V1.Guis["Tst"] := {Name: "Tst", Gui: {Destroy: (*) => V1_Gui("Tst: New")}}
	V1_Gui("Tst: Destroy"), T_Equal(T_V1.Guis.Has("Tst"), 1, "the new window stays"), V1_Gui("Tst: Destroy")
}

Test_CommandForWindowDestroyedMeanwhile()	;v1 ignored commands for windows which do not exist
{
	local Obj
	V1_Gui("Tst: New"), V1_Gui("Tst: Add", "Text", "HwndIdA", "x"), Obj := T_V1.Guis["Tst"]
	Obj.Gui.DefineProp("Show", {Call: (*) => (V1_Gui("Tst: Destroy"), Gui.Prototype.Show.Call(Obj.Gui))})
	V1_Gui("Tst: Show", "Hide"), T_Equal(T_V1.Guis.Has("Tst"), 0)
	V1_Gui("Tst: New"), T_Throws(() => V1_Gui("Tst: Show", "wrong option"), "other errors are not hidden"), V1_Gui("Tst: Destroy")
}

F_TestKey()
{
	global T_Log .= V1_A_GuiEvent (V1_A_GuiEvent = "K" ? V1_A_EventInfo : "") " "
}

Test_KeyPressedInListView()
{
	global T_Log := ""
	V1_Gui("Tst: New"), V1_Gui("Tst: Add", "ListView", "HwndIdLV AltSubmit gF_TestKey", "A"), V1_Gui("Tst: Default"), V1_LV_Add("", "x")
	T_Log := "", SendMessage(0x100, 0x77, 0, IdLV), Sleep(50)	;F8
	T_Equal(InStr(T_Log, "K119 ") > 0, 1)
}

Test_FontColorAndTab()
{
	V1_Gui("Tst: New")
	V1_Gui("Tst: Font", "s12 cBlue Norm", "Consolas"), V1_Gui("Tst: Color", "Default", "White"), V1_Gui("Tst: Margin", "5", "6")
	V1_Gui("Tst: Add", "Tab3", "HwndIdA", "first||second"), V1_Gui("Tst: Tab", "second"), V1_Gui("Tst: Add", "Edit", "HwndIdB", "x"), V1_Gui("Tst: Tab")
	V1_Gui("Tst: Font", "bold"), V1_GuiControl("Font", IdB)
	T_Equal(T_V1.Guis["Tst"].Gui.MarginX, 5), T_Equal(V1_GuiControlGet("", IdA), "first")
	T_Equal(V1_FontOptions(T_V1.Guis["Tst"].Font), "norm s12 cBlue bold")
}

Test_HotkeyControl()	;window with definition of shortcuts
{
	V1_Gui("Tst: New"), V1_Gui("Tst: Color", "Default", "Default"), V1_Gui("Tst: Add", "Hotkey", "HwndIdA", "^!F7")
	T_Equal(V1_GuiControlGet("", IdA), "^!F7"), V1_GuiControl("", IdA, "+F8"), T_Equal(V1_GuiControlGet("", IdA), "+F8"), V1_Gui("Tst: Destroy")
}

Test_Menu()
{
	global T_Log := ""
	V1_Menu("Sub1", "Add", "One", "F_TestMenu"), V1_Menu("Sub1", "Add"), V1_Menu("Sub1", "Add", "Two`tF2", "F_TestMenu")
	V1_Menu("HSMenu", "Add", "File", ":Sub1")
	T_Equal(T_V1.Menus["HSMenu"] is MenuBar, 1)
	T_Equal(V1_Menu("Sub1", "Check", "One"), 1), T_Equal(V1_Menu("Sub1", "Check", "Missing"), 0), T_Equal(V1_Menu("Sub1", "Rename", "One", "Uno"), 1)
	T_Equal(V1_Menu("Sub1", "Insert", "Uno", "Zero", "F_TestMenu"), 1), T_Equal(V1_Menu("Sub1", "Delete", "Uno"), 1), T_Equal(V1_Menu("Sub1", "Delete", "Uno"), 0)
	V1_MenuCall("Sub1", F_TestMenu, "Zero", 1, T_V1.Menus["Sub1"])
	T_Equal(T_Log, "Sub1/Zero/1/Zero ")
	V1_Gui("Tst: New"), V1_Gui("Tst: Menu", "HSMenu"), V1_Gui("Tst: Destroy")
}

Test_CreateAgainAfterDestroy()
{
	loop 3
	{
		V1_Gui("Tst: New", "+HwndWinHwnd"), V1_Gui("Tst: Add", "Text", "HwndIdA", A_Index)
		T_Equal(V1_GuiControlGet("", IdA), A_Index)
	}
	V1_Gui("Tst: Destroy")
	T_Equal(V1_GuiControl("", IdA, "x"), 0)
}
