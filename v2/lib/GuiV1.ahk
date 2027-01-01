/*
	Purpose:	Windows and menus addressed by name and controls addressed by handle, as in AutoHotkey 1.1.
	Notes:	Hotstrings has about 3 200 such commands, many with a name determined at run time, e.g. Gui, % F_WhichGui() . ": +Disabled".
			Thanks to this file they are translated one to one. New code should use Gui and Menu objects directly.
			Names of functions called by controls and names of variables are texts, so the functions and global variables have to exist.
*/
#Requires AutoHotkey v2.0

global V1_A_Gui := "", V1_A_GuiControl := "", V1_A_GuiEvent := "", V1_A_EventInfo := 0, V1_A_GuiWidth := 0, V1_A_GuiHeight := 0, V1_A_ThisMenu := "", V1_A_ThisMenuItem := "", V1_A_ThisMenuItemPos := 0, V1_P := {X: "", Y: "", W: "", H: ""}

class T_V1	;state
{
	static Guis := T_V1_Map(), Menus := T_V1_Map(), MenuBars := T_V1_Map("HSMenu", true)	;MenuBars: menus displayed as a bar of a window
	static Names := ["1"]	;names of windows which were the default ones

	;Name of the default window. In v1 each thread had its own, so e.g. a timer could not change it in the middle of another function.
	;AutoHotkey 2 keeps some settings separately for each thread. One of them, delay of the mouse for SendPlay, is not used by Hotstrings, so it contains the position in Names.
	static Default
	{
		get => this.Names[A_MouseDelayPlay > 0 ? A_MouseDelayPlay : 1]
		set
		{
			local i, Name
			for i, Name in this.Names
				if (Name = Value)
					return SetMouseDelay(i, "Play")
			this.Names.Push(Value), SetMouseDelay(this.Names.Length, "Play")
		}
	}
}

T_V1_Map(Items*)	;names are not case sensitive
{
	local M := Map()
	M.CaseSense := "Off"
	M.Set(Items*)
	return M
}

class T_V1Gui
{
	__New(Name, Options := "", Title := "")
	{
		local M, Rest := "", Token, Var := ""
		this.Name := Name, this.Delimiter := "|", this.Vars := T_V1_Map(), this.Info := Map(), this.Controls := []
		this.ControlColor := "", this.Tab := "", this.ListView := "", this.Font := {Size: "", Color: "", Weight: "", Style: "", Face: ""}
		if (RegExMatch(Options, "i)\+?Delimiter(\S)", &M))
			this.Delimiter := M[1], Options := StrReplace(Options, M[0], "")
		loop parse, Options, " `t"
		{
			Token := A_LoopField
			if (Token = "")
				continue
			if (RegExMatch(Token, "i)^\+?Hwnd(\w+)$", &M))
				Var := M[1]
			else if (RegExMatch(Token, "i)^\+?Owner(\w+)$", &M))
				Rest .= T_V1.Guis.Has(M[1]) ? " +Owner" T_V1.Guis[M[1]].Gui.Hwnd : " +Owner"
			else
				Rest .= " " Token
		}
		this.Gui := Gui(Trim(Rest), Title = "" ? A_ScriptName : Title)
		if (Var != "")
			V1_SetVar(Var, this.Gui.Hwnd)
		this.Gui.OnEvent("Close", (*) => (V1_Event(this, "Close") ? 1 : 0))
		this.Gui.OnEvent("Escape", (*) => V1_Event(this, "Escape"))
		this.Gui.OnEvent("Size", (G, MinMax, W, H) => (V1_Size(W, H), V1_Event(this, "Size", G.Hwnd, MinMax, W, H)))
		this.Gui.OnEvent("ContextMenu", V1_ContextMenu.Bind(this))
	}
}

; - - - - - - - - - - - - - - helpers - - - - - - - - - - - - - -
V1_SetVar(V1__Name, V1__Value)
{
	global
	%V1__Name% := V1__Value
}

V1_FunctionExists(V1__Name)
{
	global
	return IsSet(%V1__Name%) and HasMethod(%V1__Name%)
}

V1_Fn(V1__Name)	;function object of the function given by name
{
	global
	return IsObject(V1__Name) ? V1__Name : %V1__Name%
}

V1_Call(Fn, Params)	;AutoHotkey 1.1 skipped superfluous parameters
{
	if (Fn is Func and !Fn.IsVariadic)
		while (Params.Length > Fn.MaxParams)
			Params.Pop()
	return Fn(Params*)
}

V1_InThread(GuiName, Control, Event, Fn, Params)	;built-in variables of v1 are valid only for time of the event
{
	global V1_A_Gui, V1_A_GuiControl, V1_A_GuiEvent
	local G := V1_A_Gui, C := V1_A_GuiControl, E := V1_A_GuiEvent, D := T_V1.Default
	V1_A_Gui := GuiName, V1_A_GuiControl := Control, V1_A_GuiEvent := Event
	global V1_MsgResult := ""	;answer to a question asked by the previous event is not valid any more
	if (GuiName != "")
		T_V1.Default := GuiName
	try
		return V1_Call(Fn, Params)
	finally
		V1_A_Gui := G, V1_A_GuiControl := C, V1_A_GuiEvent := E, T_V1.Default := D
}

V1_Event(Obj, Event, Params*)	;true if the script defines function <name>Gui<Event>
{
	local Name := Obj.Name "Gui" Event
	try
		if (!V1_FunctionExists(Name))
			return false
	catch	;there is no such name in the script at all
		return false
	V1_InThread(Obj.Name, "", Event, V1_Fn(Name), Params)
	return true
}

V1_Size(W, H)
{
	global V1_A_GuiWidth := W, V1_A_GuiHeight := H
}

V1_ContextMenu(Obj, G, Ctrl, Item, IsRightClick, X, Y)
{
	V1_Event(Obj, "ContextMenu", G.Hwnd, IsObject(Ctrl) ? Ctrl.Hwnd : 0, Item, IsRightClick, X, Y)
}

V1_Split(Text, &Name, &Command)	;"HS3: Show" -> HS3, Show
{
	local M
	if (RegExMatch(Text, "s)^\s*(\w*)\s*:\s*(.*)$", &M))
		Name := M[1], Command := Trim(M[2])
	else
		Name := "", Command := Trim(Text)
}

V1_Obj(Name, Create := true)
{
	if (Name = "")
		Name := T_V1.Default
	local Obj := T_V1.Guis.Get(Name, "")
	if (!Obj and Create)
		T_V1.Guis[Name] := Obj := T_V1Gui(Name)
	return Obj
}

V1_Items(Text, Delimiter, &Selected)	;"a|b||c" -> [a, b, c], Selected = 2
{
	local Items := [], Part
	Selected := 0
	if (Text = "")
		return Items
	for Part in StrSplit(Text, Delimiter)
	{
		if (Part = "" and Items.Length and !Selected)
			Selected := Items.Length
		else if (Part != "")
			Items.Push(Part)
	}
	if (!InStr(Text, Delimiter Delimiter))	;one separator at the end is not a selection
		Selected := 0
	return Items
}

V1_Number(Text) => IsNumber(Trim(Text)) ? Integer(Trim(Text)) : 0

; - - - - - - - - - - - - - - Gui - - - - - - - - - - - - - -
V1_Gui(Sub, P2 := "", P3 := "", P4 := "")
{
	local Name, Command, Obj, Title
	V1_Split(Sub, &Name, &Command)
	if (Command = "New")
	{
		if (Name = "")
			Name := T_V1.Default
		V1_Destroy(Name)
		T_V1.Guis[Name] := T_V1Gui(Name, P2, P3), T_V1.Default := Name
		return
	}
	if (Command = "Default")
	{
		T_V1.Default := Name
		return
	}
	Obj := V1_Obj(Name, Command = "Add" or Command = "Font" or Command = "Color" or Command = "Margin" or Command = "Menu")
	if (!Obj)	;v1 did nothing or created an empty, hidden window
		return
	try
		V1_GuiCommand(Obj, Command, Sub, P2, P3, P4)
	catch as e
		if (!V1_IsGone(e))
			throw e
}

V1_IsGone(e) => InStr(e.Message, "The control is destroyed") or InStr(e.Message, "Gui has no window")	;an other thread destroyed the window meanwhile; v1 ignored commands for windows and controls which do not exist

V1_GuiCommand(Obj, Command, Sub, P2, P3, P4)
{
	local Name := Obj.Name, Title
	switch Command
	{
		case "Add": V1_Add(Obj, P2, P3, P4)
		case "Font": V1_Font(Obj, P2, P3)
		case "Color":
			if (P2 != "")
				Obj.Gui.BackColor := P2
			if (P3 != "")
			{
				Obj.ControlColor := P3
				for Title in Obj.Controls
					V1_ControlColor(Obj, Title)
			}
		case "Margin":
			if (P2 != "")
				Obj.Gui.MarginX := V1_Number(P2)
			if (P3 != "")
				Obj.Gui.MarginY := V1_Number(P3)
		case "Show":
			if (P3 != "")
				Obj.Gui.Title := P3
			Obj.Gui.Show(V1_ShowOptions(P2))
		case "Hide", "Cancel": Obj.Gui.Hide()
		case "Destroy": V1_Destroy(Obj.Name)
		case "Submit": V1_Submit(Obj, P2)
		case "Tab": Obj.Tab.UseTab(P2 = "" ? unset : IsInteger(P2) ? Integer(P2) : P2, true)
		case "Menu": Obj.Gui.MenuBar := P2 = "" ? "" : V1_MenuObject(P2)
		case "Flash": Obj.Gui.Flash()
		case "Maximize": Obj.Gui.Maximize()
		case "Minimize": Obj.Gui.Minimize()
		case "Restore": Obj.Gui.Restore()
		default:
			if (SubStr(Command, 1, 1) != "+" and SubStr(Command, 1, 1) != "-")
				throw ValueError("Unknown Gui command", -1, Sub)
			Obj.Gui.Opt(Command " " P2)
	}
}

V1_Destroy(Name)
{
	local Obj := T_V1.Guis.Has(Name) ? T_V1.Guis.Delete(Name) : ""	;removed from the list first: in the middle of destruction an other thread can destroy or create the same window
	if (Obj)
		Obj.Gui.Destroy()
}

V1_ShowOptions(Options)	;v1 ignored e.g. "X" without number and accepted fractions
{
	local Out := "", Token, M
	loop parse, Options, " `t"
	{
		Token := A_LoopField
		if (Token = "" or RegExMatch(Token, "i)^[xywh]$"))
			continue
		if (RegExMatch(Token, "i)^([xywh])([+-]?\d+)\.\d+$", &M))
			Token := M[1] M[2]
		Out .= Token " "
	}
	return Trim(Out)
}

V1_Font(Obj, Options, Face)
{
	local F := Obj.Font, Token, M
	if (Options = "" and Face = "")
		Obj.Font := F := {Size: "", Color: "", Weight: "", Style: "", Face: ""}, Obj.Gui.SetFont()
	loop parse, Options, " `t"
	{
		Token := A_LoopField
		if (Token = "norm")
			F.Style := "", F.Weight := ""
		else if (RegExMatch(Token, "i)^s([\d.]+)$", &M))
			F.Size := " s" M[1]
		else if (RegExMatch(Token, "i)^c(\w+)$", &M))
			F.Color := " c" M[1]
		else if (RegExMatch(Token, "i)^w(\d+)$", &M))
			F.Weight := " w" M[1]
		else if (Token = "bold" or Token = "italic" or Token = "strike" or Token = "underline")
			F.Style .= InStr(F.Style, Token) ? "" : " " Token
	}
	if (Face != "")
		F.Face := Face
	Obj.Gui.SetFont(V1_FontOptions(F), F.Face = "" ? unset : F.Face)
}

V1_FontOptions(F) => "norm" F.Size F.Color F.Weight F.Style

V1_ControlColor(Obj, Ctrl)
{
	switch Ctrl.Type
	{
		case "Edit", "ListBox", "DDL", "ComboBox", "ListView", "TreeView":	;Hotkey does not support colors
			if (!Obj.Info[Ctrl.Hwnd].OwnColor)
				Ctrl.Opt("Background" Obj.ControlColor)
	}
}

V1_Add(Obj, Type, Options, Text)
{
	static Lists := "|ListBox|DropDownList|DDL|ComboBox|Tab|Tab2|Tab3|"
	local Rest := "", Var := "", HwndVar := "", Label := "", Alt := false, OwnColor := false, Token, M, Ctrl, Selected := 0, Items, IsList := InStr(Lists, "|" Type "|")
	loop parse, Options, " `t"
	{
		Token := A_LoopField
		if (Token = "")
			continue
		if (RegExMatch(Token, "i)^\+?Hwnd(\w+)$", &M))
			HwndVar := M[1]
		else if (RegExMatch(Token, "^\+?v(\w+)$", &M) and Token != "vertical" and Token != "vscroll")
			Var := M[1]
		else if (RegExMatch(Token, "^\+?g(\w+)$", &M))
			Label := M[1]
		else if (Token = "AltSubmit" or Token = "+AltSubmit")
		{
			Alt := true
			if (IsList)
				Rest .= " AltSubmit"
		}
		else if (Token = "Icon")
			Rest .= " Icon1"
		else if (RegExMatch(Token, "i)^([xywh][+-]?\d+)\.\d+$", &M))
			Rest .= " " M[1]
		else if (!RegExMatch(Token, "i)^[xywh]$"))
			OwnColor := OwnColor or InStr(Token, "Background") = 1, Rest .= " " Token
	}
	if (IsList)
	{
		Items := V1_Items(Text, Obj.Delimiter, &Selected)
		Ctrl := Obj.Gui.Add(Type, Trim(Rest), Items)
		if (Selected)
			Ctrl.Choose(Selected)
	}
	else if (Type = "ListView")
		Ctrl := Obj.Gui.Add(Type, Trim(Rest), StrSplit(Text, Obj.Delimiter)), Obj.ListView := Ctrl
	else if (Type = "Slider" or Type = "Progress")
		Ctrl := Obj.Gui.Add(Type, Trim(Rest), V1_Number(Text))
	else
		Ctrl := Obj.Gui.Add(Type, Trim(Rest), Text)
	if (InStr(Type, "Tab") = 1)
		Obj.Tab := Ctrl
	Obj.Controls.Push(Ctrl)
	Obj.Info[Ctrl.Hwnd] := {Var: Var, Label: "", Alt: Alt, OwnColor: OwnColor, Wired: false}
	if (Obj.ControlColor != "")
		V1_ControlColor(Obj, Ctrl)
	if (Var != "")
		Obj.Vars[Var] := Ctrl
	if (HwndVar != "")
		V1_SetVar(HwndVar, Ctrl.Hwnd)
	if (Label != "")
		V1_Label(Obj, Ctrl, Label)
}

V1_Label(Obj, Ctrl, Label)	;gLabel
{
	local Info := Obj.Info[Ctrl.Hwnd], Name
	Info.Label := Label = "" ? "" : V1_Fn(Label)
	if (Info.Wired or Label = "")
		return
	Info.Wired := true
	switch Ctrl.Type
	{
		case "Button", "CheckBox", "Radio", "Text", "Pic", "Link", "GroupBox":
			Ctrl.OnEvent("Click", V1_Clicked.Bind(Obj, "Normal"))
			if (Ctrl.Type = "Text" or Ctrl.Type = "Pic")	;the second of two quick clicks is another event, otherwise it would be lost
				Ctrl.OnEvent("DoubleClick", V1_Clicked.Bind(Obj, "DoubleClick"))
		case "ListView":
			for Name in ["Click", "DoubleClick", "ItemFocus", "ItemSelect", "ColClick"]
				Ctrl.OnEvent(Name, V1_ListViewEvent.Bind(Obj, Name))
			Ctrl.OnNotify(-155, V1_ListViewKey.Bind(Obj))	;LVN_KEYDOWN
		case "ListBox":
			Ctrl.OnEvent("Change", V1_Clicked.Bind(Obj, "Normal"))
			Ctrl.OnEvent("DoubleClick", V1_Clicked.Bind(Obj, "DoubleClick"))
		default:
			Ctrl.OnEvent("Change", V1_Clicked.Bind(Obj, "Normal"))
	}
}

V1_Clicked(Obj, Event, Ctrl, Item := 0, *)
{
	global V1_A_EventInfo
	local Info := Obj.Info[Ctrl.Hwnd]
	if (Info.Label = "")
		return
	V1_A_EventInfo := IsObject(Item) ? 0 : Item	;row of ListView or code of the pressed key
	V1_InThread(Obj.Name, Info.Var != "" ? Info.Var : Ctrl.Text, Event, Info.Label, [Ctrl.Hwnd, Event, IsObject(Item) ? 0 : Item])
}

V1_ListViewEvent(Obj, Event, Ctrl, Item := 0, Selected := 0, *)
{
	local Alt := Obj.Info[Ctrl.Hwnd].Alt
	switch Event
	{
		case "ItemFocus": Event := Alt ? "F" : ""
		case "ItemSelect": Event := Alt ? "I" : ""
		case "Click": Event := "Normal"
	}
	if (Event != "")
		V1_Clicked(Obj, Event, Ctrl, Item)
}

V1_ListViewKey(Obj, Ctrl, lParam)
{
	if (Obj.Info[Ctrl.Hwnd].Alt)
		SetTimer(V1_Clicked.Bind(Obj, "K", Ctrl, NumGet(lParam, 3 * A_PtrSize, "UShort")), -1)
}

V1_Value(Obj, Ctrl)	;content of control as in v1
{
	switch Ctrl.Type
	{
		case "DDL", "ListBox", "ComboBox", "Tab", "Tab2", "Tab3": return Obj.Info[Ctrl.Hwnd].Alt ? Ctrl.Value : Ctrl.Text
		case "Text", "Button", "GroupBox", "Link": return Ctrl.Text
		case "ListView": return ""
		default: return Ctrl.Value
	}
}

V1_Submit(Obj, Options)
{
	local i := 1, n := Obj.Controls.Length, Ctrl, Var, Group, c, Vars, Chosen
	while (i <= n)
	{
		Ctrl := Obj.Controls[i]
		if (Ctrl.Type = "Radio")	;group with one variable gives number of the chosen button
		{
			Group := [Ctrl]
			while (++i <= n and Obj.Controls[i].Type = "Radio" and !(WinGetStyle(Obj.Controls[i]) & 0x20000))	;WS_GROUP
				Group.Push(Obj.Controls[i])
			Vars := [], Chosen := 0
			for c in Group
			{
				if (Obj.Info[c.Hwnd].Var != "")
					Vars.Push(c)
				if (c.Value)
					Chosen := A_Index
			}
			if (Vars.Length = 1)
				V1_SetVar(Obj.Info[Vars[1].Hwnd].Var, Chosen)
			else
				for c in Vars
					V1_SetVar(Obj.Info[c.Hwnd].Var, c.Value)
			continue
		}
		i++, Var := Obj.Info[Ctrl.Hwnd].Var
		if (Var = "")
			continue
		switch Ctrl.Type
		{
			case "Text", "Pic", "GroupBox", "Button", "Progress", "ListView", "Link": continue
		}
		V1_SetVar(Var, V1_Value(Obj, Ctrl))
	}
	if (!InStr(Options, "NoHide"))
		Obj.Gui.Hide()
}

; - - - - - - - - - - - - - - GuiControl - - - - - - - - - - - - - -
V1_Ctrl(Name, Id, &Obj := "")	;by handle, variable or text; "" if it does not exist
{
	local Ctrl
	Obj := ""
	if (IsInteger(Id) and Id and Ctrl := GuiCtrlFromHwnd(Integer(Id)))
	{
		for , Name in T_V1.Guis	;AutoHotkey 2 restores the loop variable after the loop, so Obj cannot be used here
			if (Name.Info.Has(Ctrl.Hwnd))
			{
				Obj := Name
				return Ctrl
			}
		return ""
	}
	Obj := V1_Obj(Name, false)
	if (!Obj or Id = "")
		return ""
	if (Obj.Vars.Has(Id))
		return Obj.Vars[Id]
	for Ctrl in Obj.Controls
		if (Ctrl.Type != "ListView" and Ctrl.Text = Id)
			return Ctrl
	for Ctrl in Obj.Controls
		if (Ctrl.ClassNN = Id)
			return Ctrl
	return ""
}

V1_GuiControl(Params*)
{
	try
		return V1_GuiControlNow(Params*)
	catch as e
		if (!V1_IsGone(e))
			throw e
	return 0
}

V1_GuiControlNow(Sub, Id, P3 := "")	;returns false if control does not exist (ErrorLevel in v1)
{
	local Name, Command, Obj, Ctrl, M, Selected
	V1_Split(Sub, &Name, &Command)
	if (!(Ctrl := V1_Ctrl(Name, Id, &Obj)))
		return false
	if (Command = "" or Command = "Text")
		V1_SetContent(Obj, Ctrl, P3)
	else if (Command = "Move" or Command = "MoveDraw")
	{
		Name := V1_Position(P3), M := V1_TabOrigin(Obj, Ctrl)
		if (Name.Has(1))
			Name[1] += M.X
		if (Name.Has(2))
			Name[2] += M.Y
		Ctrl.Move(Name*)
		if (Command = "MoveDraw")
			Ctrl.Redraw()
	}
	else if (RegExMatch(Command, "i)^(Enable|Disable|Show|Hide)([01]?)$", &M))
	{
		Selected := M[2] = "" ? 1 : Integer(M[2])
		switch M[1]
		{
			case "Enable": Ctrl.Enabled := Selected
			case "Disable": Ctrl.Enabled := !Selected
			case "Show": Ctrl.Visible := Selected
			case "Hide": Ctrl.Visible := !Selected
		}
	}
	else if (Command = "Focus")
		Ctrl.Focus()
	else if (Command = "Font")
		Ctrl.SetFont(V1_FontOptions(Obj.Font), Obj.Font.Face = "" ? unset : Obj.Font.Face)
	else if (Command = "Choose" or Command = "ChooseString")
	{
		P3 := LTrim(P3, "|")
		try
			Ctrl.Choose(Command = "Choose" and IsNumber(P3) ? V1_Number(P3) : String(P3))	;v1 accepted text also for Choose
		catch	;such position or text does not exist
			return false
	}
	else if (RegExMatch(Command, "^[+-]g(\w*)$", &M))
		V1_Label(Obj, Ctrl, M[1] = "" ? P3 : M[1])	;name or function object
	else
		Ctrl.Opt(Command)
	return true
}

V1_TabOrigin(Obj, Ctrl)	;in v1 position of a control placed on Tab3 is counted from the page of the tab, in v2 from the window
{
	local Parent := DllCall("GetParent", "Ptr", Ctrl.Hwnd, "Ptr"), Point := Buffer(8, 0), Scale := A_ScreenDPI / 96
	if (Parent = Obj.Gui.Hwnd)
		return {X: 0, Y: 0}
	DllCall("MapWindowPoints", "Ptr", Parent, "Ptr", Obj.Gui.Hwnd, "Ptr", Point, "UInt", 1)
	return {X: Round(NumGet(Point, 0, "Int") / Scale), Y: Round(NumGet(Point, 4, "Int") / Scale)}
}

V1_Position(Text)	;"x10 y+20 w30.5" -> [10, 20, 30, unset]; plus is only a sign, as in GuiControl, Move
{
	local Out := [], M, Axis
	Out.Length := 4
	for Axis in ["x", "y", "w", "h"]
		if (RegExMatch(Text, "i)" Axis "\s*([+-]*\d+)", &M))
			Out[A_Index] := Integer(StrReplace(M[1], "+", ""))
	return Out
}

V1_SetContent(Obj, Ctrl, Text)
{
	local Items, Selected
	switch Ctrl.Type
	{
		case "CheckBox", "Radio":
			if (Text = "0" or Text = "1" or Text = "-1")
				Ctrl.Value := Integer(Text)
			else
				Ctrl.Text := Text
		case "Slider", "Progress": Ctrl.Value := InStr("+-", SubStr(Text, 1, 1)) ? Ctrl.Value + V1_Number(Text) : V1_Number(Text)
		case "DDL", "ListBox", "ComboBox", "Tab", "Tab2", "Tab3":
			if (SubStr(Text, 1, 1) = Obj.Delimiter)	;separator at the beginning: replace the list
				Ctrl.Delete(), Text := SubStr(Text, 2)
			Items := V1_Items(Text, Obj.Delimiter, &Selected)
			local Before := Ctrl.Type = "ListBox" or Ctrl.Type = "DDL" ? SendMessage(Ctrl.Type = "DDL" ? 0x146 : 0x18B, 0, 0, Ctrl) : 0	;CB_GETCOUNT, LB_GETCOUNT
			if (Items.Length)
				Ctrl.Add(Items)
			if (Selected)
				Ctrl.Choose(Before + Selected)
		case "ListView": return
		case "Edit", "Hotkey", "Pic": Ctrl.Value := Text
		default: Ctrl.Text := Text
	}
}

V1_GuiControlGet(Params*)
{
	try
		return V1_GuiControlGetNow(Params*)
	catch as e
		if (!V1_IsGone(e))
			throw e
	return ""
}

V1_GuiControlGetNow(Sub := "", Id := "", P3 := "")
{
	local Name, Command, Obj, Ctrl, h
	V1_Split(Sub, &Name, &Command)
	if (Command = "Focus" or Command = "FocusV")
	{
		Obj := V1_Obj(Name, false)
		if (!Obj or !(h := Obj.Gui.FocusedCtrl))
			return ""
		return Command = "Focus" ? h.ClassNN : Obj.Info[h.Hwnd].Var
	}
	if (!(Ctrl := V1_Ctrl(Name, Id, &Obj)))
		return ""
	switch Command
	{
		case "": return V1_Value(Obj, Ctrl)
		case "Enabled": return Ctrl.Enabled
		case "Visible": return Ctrl.Visible
		case "Hwnd": return Ctrl.Hwnd
		case "Name": return Obj.Info[Ctrl.Hwnd].Var
	}
	throw ValueError("Unknown GuiControlGet command", -1, Sub)
}

V1_ControlPos(Params*)
{
	try
		return V1_ControlPosNow(Params*)
	catch as e
		if (!V1_IsGone(e))
			throw e
	return {X: "", Y: "", W: "", H: ""}
}

V1_ControlPosNow(Sub, Id := "")
{
	local Name, Command, Ctrl, Obj, Origin, X, Y, W, H
	V1_Split(Sub, &Name, &Command)
	if (!(Ctrl := V1_Ctrl(Name, Id, &Obj)))
		return {X: "", Y: "", W: "", H: ""}
	Ctrl.GetPos(&X, &Y, &W, &H), Origin := V1_TabOrigin(Obj, Ctrl)
	return {X: X - Origin.X, Y: Y - Origin.Y, W: W, H: H}
}

; - - - - - - - - - - - - - - ListView of the default window - - - - - - - - - - - - - -
V1_LV()
{
	local Obj := V1_Obj("", false)
	if (!Obj or !Obj.ListView)
		throw TargetError("Default window has no ListView", -2, T_V1.Default)
	return Obj.ListView
}
V1_LV_Add(Options := "", Columns*) => V1_LV().Add(Options, Columns*)
V1_LV_Delete(Row := unset) => V1_LV().Delete(Row?)
V1_LV_GetCount(Mode := unset) => V1_LV().GetCount(Mode?)
V1_LV_GetNext(Start := 0, Mode := "") => V1_LV().GetNext(V1_Number(Start), Mode)
V1_LV_Modify(Row, Options := "", Columns*) => (Row = "" ? 0 : V1_LV().Modify(Row, Options, Columns*))
V1_LV_ModifyCol(Column := unset, Options := unset, Title := unset) => V1_LV().ModifyCol(Column?, Options?, Title?)
V1_LV_GetText(Row, Column := 1)
{
	try
		return V1_LV().GetText(Row, Column)
	return ""
}

; - - - - - - - - - - - - - - Menu - - - - - - - - - - - - - -
V1_MenuObject(Name)
{
	if (Name = "Tray")
		return A_TrayMenu
	if (!T_V1.Menus.Has(Name))
		T_V1.Menus[Name] := T_V1.MenuBars.Has(Name) ? MenuBar() : Menu()
	return T_V1.Menus[Name]
}

V1_Menu(Name, Command, P3 := "", P4 := "", P5 := "")	;returns false if item does not exist (UseErrorLevel in v1)
{
	local M := V1_MenuObject(Name)
	try
		switch Command
		{
			case "Add": P3 = "" ? M.Add() : M.Add(P3, V1_MenuTarget(Name, P4 = "" ? P3 : P4), P5)
			case "Insert": P4 = "" ? M.Insert(P3) : M.Insert(P3, P4, V1_MenuTarget(Name, P5 = "" ? P4 : P5))
			case "Check": M.Check(P3)
			case "UnCheck": M.Uncheck(P3)
			case "ToggleCheck": M.ToggleCheck(P3)
			case "Enable": M.Enable(P3)
			case "Disable": M.Disable(P3)
			case "ToggleEnable": M.ToggleEnable(P3)
			case "Default": M.Default := P3
			case "Rename": M.Rename(P3, P4)
			case "Delete": P3 = "" ? M.Delete() : M.Delete(P3)
			case "Show": P3 = "" ? M.Show() : M.Show(V1_Number(P3), V1_Number(P4))
			case "NoStandard": M.Delete()
			case "NoIcon": A_IconHidden := true
			case "Icon": V1_MenuIcon(Name, M, P3, P4, P5)
			case "UseErrorLevel": return true
			default: throw ValueError("Unknown Menu command", -1, Command)
		}
	catch TargetError
		return false
	return true
}

V1_MenuIcon(Name, M, P3, P4, P5)
{
	if (Name != "Tray")
		M.SetIcon(P3, P4, P5 = "" ? 1 : V1_Number(P5))
	else if (P3 = "")
		A_IconHidden := false
	else if (P5 = "")
		TraySetIcon(P3, P4 = "" ? unset : V1_Number(P4))
	else
		TraySetIcon(P3, P4 = "" ? 1 : V1_Number(P4), V1_Number(P5))	;1 = the icon does not change when hotkeys are suspended
}

V1_MenuTarget(Name, Target)
{
	if (IsObject(Target))
		return V1_MenuCall.Bind(Name, Target)
	return SubStr(Target, 1, 1) = ":" ? V1_MenuObject(SubStr(Target, 2)) : V1_MenuCall.Bind(Name, V1_Fn(Target))
}

V1_MenuCall(Name, Fn, Item, Pos, *)
{
	global V1_A_ThisMenu, V1_A_ThisMenuItem, V1_A_ThisMenuItemPos
	V1_A_ThisMenu := Name, V1_A_ThisMenuItem := Item, V1_A_ThisMenuItemPos := Pos
	V1_InThread(V1_ActiveGui(), "", "Normal", Fn, [Item, Pos, Name])
}

V1_ActiveGui()	;name of the active window with menu bar: in v1 A_Gui contained it if item of the bar was chosen
{
	local Name, Obj
	for Name, Obj in T_V1.Guis
		if (Obj.Gui.MenuBar and WinActive(Obj.Gui.Hwnd))
			return Obj.Name
	return ""
}
