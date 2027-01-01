; Window "Layers configuration": menu Configuration, Layers configuration. One tab for each layer, as in the window "Events: styling".
; Layer 1: only the switch. Layers 2 and 3: the switch, triggerstring tips and the list of all libraries. A selected library works in this layer.
; Each library belongs to exactly one layer, so a library selected in Layer 3 disappears from Layer 2. A library which is not selected anywhere belongs to Layer 1.
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiLayers()
{
	global	;assume-global mode of operation
	local	W := "", i := 0, Library := "", value := "", Names := [], List := "", Width := c_FontSize * 45, NumberWidth := c_FontSize * 6

	if (IsObject(o_LayersWindow))
		F_GuiLayersClose()
	W := o_LayersWindow := {On: [], Tips: Map(), Lists: Map(), LayerOf: Map()}	;LayerOf: name of the library → number of the layer selected in this window
,	W.Gui := Gui("-Resize -MaximizeBox -MinimizeBox +Owner" . %ini_WhichGui%GuiHwnd, A_ScriptName . ":" . A_Space . F_Text("Layers configuration"))
,	W.Gui.MarginX := c_xmarg, W.Gui.MarginY := c_ymarg, W.Gui.BackColor := c_WindowColor
	W.Gui.SetFont("s" . c_FontSize . " norm c" . c_FontColor, c_FontType)
	W.Gui.OnEvent("Close", (*) => F_GuiLayersAskAndClose()), W.Gui.OnEvent("Escape", (*) => F_GuiLayersAskAndClose())
	for Library, value in ini_LoadLib
		W.LayerOf[Library] := F_LayerOf(Library)

	for i in [1, 2, 3]
		Names.Push(o_Layers.List[i].Name)
	W.Tab := W.Gui.AddTab3("", Names)
	for i in [1, 2, 3]
	{
		W.Tab.UseTab(i)
		W.On.Push(W.Gui.AddCheckbox((o_Layers.List[i].On ? "Checked" : ""), F_Text("Layer is active"))), W.On[i].OnEvent("Click", F_GuiLayersChanged)
		if (i = 1)
		{
			W.Gui.AddText("w" . Width, F_Text("Libraries which are not selected in Layer 2 or Layer 3 belong to Layer 1. You can switch them and their triggerstring tips on and off in the menu Libraries."))
			continue
		}
		W.Tips[i] := W.Gui.AddCheckbox((a_LayerTips[i] ? "Checked" : ""), TransA["Triggerstring tips active"]), W.Tips[i].OnEvent("Click", F_GuiLayersChanged)
		W.Gui.AddText("w" . Width, F_Text("Select libraries which belong to this layer. Each library belongs to one layer only."))
		List := W.Lists[i] := W.Gui.AddListView("r15 w" . Width . " Checked -Multi NoSortHdr Background" . c_ControlColor, [TransA["Library"], F_Text("Layer")])
		for Library, value in W.LayerOf
			List.Add(value = i ? "Check" : "", Library, value)
		List.ModifyCol(1, "Sort"), List.ModifyCol(2, NumberWidth " Center"), List.ModifyCol(1, Width - NumberWidth - Ceil((SysGet(2) + 2 * SysGet(45)) * 96 / A_ScreenDPI))	;2 = SM_CXVSCROLL, 45 = SM_CXEDGE
		List.OnEvent("ItemCheck", F_GuiLayersTicked.Bind(i)), List.OnNotify(-2, F_GuiLayersClicked.Bind(i))	;-2 = NM_CLICK
		if (List.GetCount())
			List.Modify(1, "Select Focus")
	}
	W.Tab.UseTab()
	W.Apply := W.Gui.AddButton("Default Disabled w" . c_FontSize * 9, TransA["Apply"]), W.Apply.OnEvent("Click", (*) => F_GuiLayersSave())
	W.Close := W.Gui.AddButton("x+m yp wp", TransA["Close"]), W.Close.OnEvent("Click", (*) => F_GuiLayersAskAndClose())
	W.Cancel := W.Gui.AddButton("x+m yp wp", TransA["Cancel"]), W.Cancel.OnEvent("Click", (*) => F_GuiLayersClose())
	F_GuiLayersShow(W)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiLayersShow(W)	;in the middle of the main window, which is not available until this one is closed
{
	global	;assume-global mode of operation
	local	X := 0, Y := 0, Width := 0, Height := 0, W2 := 0, H2 := 0, Main := %ini_WhichGui%GuiHwnd, Position := ""

	W.Gui.Show("Hide AutoSize")
	if (DllCall("IsWindowVisible", "Ptr", Main)) and (!DllCall("IsIconic", "Ptr", Main))
	{
		WinGetPos(&X, &Y, &Width, &Height, "ahk_id" . Main), W.Gui.GetPos(, , &W2, &H2)
		Position := " x" . X + (Width - W2) // 2 . " y" . Max(0, Y + (Height - H2) // 2)
	}
	F_GuiMain("Disabled")
	W.Gui.Show("AutoSize" . (Position = "" ? " Center" : Position))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiLayersClicked(Layer, List, lParam)	;click on the name of a library works as click on its box
{
	local	Row := NumGet(lParam, 3 * A_PtrSize, "Int") + 1, Hit := Buffer(24, 0), IsTicked := false	;NMITEMACTIVATE
	NumPut("Int", NumGet(lParam, 3 * A_PtrSize + 20, "Int"), "Int", NumGet(lParam, 3 * A_PtrSize + 24, "Int"), Hit)
	SendMessage(0x1039, 0, Hit, List)	;LVM_SUBITEMHITTEST
	if (Row) and !(NumGet(Hit, 8, "UInt") & 8)	;8 = LVHT_ONITEMSTATEICON: Windows does it itself
		IsTicked := List.GetNext(Row - 1, "Checked") != Row, List.Modify(Row, IsTicked ? "Check" : "-Check"), F_GuiLayersTicked(Layer, List, Row, IsTicked)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiLayersTicked(Layer, List, Row, IsTicked)
{
	global	o_LayersWindow
	local	W := o_LayersWindow, Library := "", i := 0, Other := ""
	if (!IsObject(W)) or (!Row)
		return
	Library := List.GetText(Row)
	if (IsTicked = (W.LayerOf[Library] = Layer))
		return
	W.LayerOf[Library] := IsTicked ? Layer : 1
	for i, Other in W.Lists
		loop Other.GetCount()
			if (Other.GetText(A_Index) = Library)
				Other.Modify(A_Index, W.LayerOf[Library] = i ? "Check" : "-Check", , W.LayerOf[Library])
	F_GuiLayersChanged()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiLayersChanged(*)	;the button Apply is available only if there is something to apply
{
	global	;assume-global mode of operation
	local	W := o_LayersWindow, i := 0, Control := "", Library := "", IsChanged := false

	for i, Control in W.On
		IsChanged := IsChanged or Control.Value != (o_Layers.List[i].On ? 1 : 0)
	for i, Control in W.Tips
		IsChanged := IsChanged or Control.Value != (a_LayerTips[i] ? 1 : 0)
	for Library, i in W.LayerOf
		IsChanged := IsChanged or F_LayerOf(Library) != i
	if (!IsChanged) and (DllCall("GetFocus", "Ptr") = W.Apply.Hwnd)
		W.Close.Focus()
	W.Apply.Enabled := IsChanged
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiLayersAskAndClose()	;the same rules as in both windows "Events", see ApplyClose.ahk
{
	global	o_LayersWindow
	o_LayersWindow.Gui.Opt("+OwnDialogs")
	if (o_LayersWindow.Apply.Enabled) and (F_AskToSave())
		F_GuiLayersSave()
	F_GuiLayersClose()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiLayersSave()
{
	global	;assume-global mode of operation
	local	W := o_LayersWindow, i := 0, Control := "", Library := "", Moved := Map()

	for i, Control in W.On
		if (Control.Value != (o_Layers.List[i].On ? 1 : 0))
			o_Layers.List[i].On := Control.Value ? true : false, V1_IniWrite(Control.Value, ini_HADConfig, "Layers", "Active" . i)
	for i, Control in W.Tips
		if (Control.Value != (a_LayerTips[i] ? 1 : 0))
			a_LayerTips[i] := Control.Value ? true : false, V1_IniWrite(Control.Value, ini_HADConfig, "Layers", "Tips" . i)
	for Library, i in W.LayerOf
		if (F_LayerOf(Library) != i)
			Moved[Library] := i
	if (Moved.Count)
	{
		o_Store.Db.Transaction(() => F_MoveToLayers(Moved))
		F_ReadLayersOfLibraries(), F_RebuildLayers()
	}
	F_RefreshTips(), F_GuiLayersChanged()
}

F_MoveToLayers(Moved)
{
	global	o_Store
	local	Library := "", i := 0
	for Library, i in Moved
		o_Store.SetLayer(SubStr(Library, 1, -4), i)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_GuiLayersClose()	;without saving
{
	global	o_LayersWindow
	local	W := o_LayersWindow
	F_GuiMain("Enabled")	;before the window is closed, otherwise another program would become active
	o_LayersWindow := "", W.Gui.Destroy()
}
