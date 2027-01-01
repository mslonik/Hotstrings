;InputHookManager is switched on, but it is simulated here: characters are typed into a simulated screen, and everything what the application sends is written there, too.
class T_Client	;stands for T_InputHookClient and for the manager; keys typed during a replacement are in Early (already on the screen) and During (blocked)
{
	__New(Name, Position, On, Level) => (this.On := On, this.Level := Level, this.IsWriting := false, this.IsMenu := false, this.IsPaused := false, this.HookTime := 1, this.Early := "", this.During := "", this.Held := "", this.Log := "", this.Result := 1, this.Answers := 0, this.IsConnected := false)
	Prepare() => 0
	Connect(Time := 0) => this.IsConnected := true
	Close() => this.IsConnected := false
	Answer() => this.Answers++
	CatchKeys(IsOn) => this.IsKeyCaught := IsOn
	SetLevel(Level) => this.Level := Level
	Begin(Back := 0)
	{
		if (this.IsWriting)
			return Back ? this.Write("{BackSpace " Back "}") : 1
		this.Log .= "begin ", this.IsMenu := false
		if (this.Result != 1)
			return this.Result
		this.IsWriting := true, Back += StrLen(this.Early), this.Held := this.Early . this.Held . this.During, this.Early := "", this.During := ""
		if (Back)
			this.Write("{BackSpace " Back "}")
		return 1
	}
	Write(Text, Mode := "Input", Level := 0)
	{
		if (this.Result = 0)
			return 0
		this.Log .= Mode = "Input" ? "" : Mode " ", T_Send(Text)
		return 1
	}
	Menu(IsOpen) => (this.Log .= "menu ", this.IsMenu := true, this.IsWriting := false)
	End()
	{
		if (!this.IsWriting and !this.IsMenu)
			return
		this.IsWriting := false, this.IsMenu := false, this.Log .= "end "
	}
	Key(Char, Early := "")	;held keys come later, one after another. Early: keys pressed just after Char
	{
		global Screen
		static IsReplay := false
		local IsMenu := this.IsMenu
		if (!IsMenu)
			Screen .= Char Early
		if (this.IsPaused)
			return
		this.Early := Early, this.On.Char.Call(Char, IsMenu)
		if (IsReplay)
			return
		IsReplay := true
		while (this.Held != "")
			Char := SubStr(this.Held, 1, 1), this.Held := SubStr(this.Held, 2), this.Key(Char)
		IsReplay := false
	}
}
global Screen := "", T_Clipboard := "before"
T_OnSend := ScreenSend
ScreenSend(Text)
{
	global Screen
	local Out
	if (SubStr(Text, 1, 5) = "{Raw}")
		Screen .= SubStr(Text, 6)
	else if (Text = "^v")
		Screen .= T_Clipboard
	else
		Out := T_Layer.Render(Text, "SI"), Screen := T_Layer.CutChars(Screen, Out.Back) Out.Text
}
Type(Text)	;returns the screen; ← = Backspace, ↖ = mouse click
{
	global Screen
	loop parse, Text
		switch A_LoopField
		{
			case "←": Screen := T_Layer.CutChars(Screen, 1), o_Client.On.KeyDown.Call(8, 14, 1), o_Client.On.KeyUp.Call(8, 14)
			case "↖": o_Client.On.Forget.Call()
			default: o_Client.Key(A_LoopField)
		}
	return Screen
}
Types(Pairs*)	;typed text, expected screen, ...
{
	global Screen
	loop Pairs.Length // 2
	{
		Screen := "", o_Layers.Reset(), v_InputString := "", Type(Pairs[2 * A_Index - 1])
		Expect(Screen, Pairs[2 * A_Index], "[" Pairs[2 * A_Index - 1] "]")
		if (!o_Layers.IsWaiting() and o_Layers.Text != "")
			Expect(o_Layers.Text == SubStr(Screen, -StrLen(o_Layers.Text)), 1, "common text [" o_Layers.Text "]")
	}
}
NewLibrary(Name, Layer, Lines*)
{
	local L
	FileAppend("", ini_HADL "\" Name ".csv", "UTF-8")
	for L in Lines
		FileAppend(L "`r`n", ini_HADL "\" Name ".csv", "UTF-8")
	o_Store.ImportCsv(ini_HADL "\" Name ".csv", false, Layer), o_Store.MarkSynchronized(Name, ini_HADL "\" Name ".csv")
	F_ReadLayersOfLibraries(), F_LoadDefinitionsFromFile(Name ".csv"), F_RefreshLibraries()
}
Prepare()
{
	local i, Capital := [], c
	Expect(ini_UseManager, 1), Expect(o_Layers.List[1].Count() > 100, 1), Expect(T_States.Count, 0, "definitions known to AutoHotkey")
	for c in [". ", "! ", "? "]
		loop 26
			Capital.Push("Z*CB0?‖" c Chr(96 + A_Index) "‖S2‖En‖{BS}{U+" Format("{:04X}", 64 + A_Index) "}‖")
	for c in ["np.", "godz."]
		Capital.Push("*B0Z‖" c "‖SI‖En‖‖")
	NewLibrary("Texts", 1, "Z‖api‖SI‖En‖Application Programming Interface‖", "*Z‖btw/‖SI‖En‖by the way‖", "Z‖long‖CL‖En‖long text {Enter}‖", "*Z‖raw/‖SR‖En‖a{b}+c‖", "*Z‖br/‖SI‖En‖Best regards,{Enter}John‖", "*OZ‖tag/‖SI‖En‖<b></b>{left 4}‖"
		, "Z‖deg‖MSI‖En‖MSc¦Master of Science¦np‖", "Z‖pas‖MCL‖En‖one¦two‖", "O‖sp‖SI‖En‖x‖", "?*‖🙂‖SI‖En‖🤦‖", "*Z‖end/‖S1‖En‖end.‖", "*B0‖<i>‖SI‖En‖</i>‖", "*Z‖date/‖SI‖En‖A_YYYY‖")
	NewLibrary("Capital", 2, Capital*), NewLibrary("Keys", 3, "*?Z‖[‖S2‖En‖{U+0021}‖", "*?Z‖]‖S2‖En‖{U+003F}‖", "*?Z‖---‖SI‖En‖_‖", "*?Z‖; ‖SI‖En‖:‖", "*?Z‖;;‖SI‖En‖;‖")
	Expect(o_Layers.List[2].Count(), 80), Expect(o_Layers.List[3].Count(), 5), Expect(F_LayerOf("Keys.csv"), 3), Expect(F_LayerOf("AcademicDegrees"), 1)
	F_GUIInit()
}
Step("layers: definitions are loaded", Prepare)
CaughtKeys()	;Tab and Enter have to wait only if they would end a triggerstring now
{
	global
	local Item
	F_ModifyHDef("zzt``t", "*Z", "done", "SI", true, "AcademicDegrees"), F_ModifyHDef("zzb``t", "B0*", "text", "SI", true, "AcademicDegrees")
	for Item in [["zzt", 1], ["zz", 0], ["btw", 0], ["zzb", 0]]
	{
		F_ForgetText(), Screen := ""
		loop parse, Item[1]
			o_Client.Key(A_LoopField)
		Expect(o_Client.IsKeyCaught, Item[2], Item[1])
	}
	F_ForgetText(), Screen := "", o_Client.Key("z"), o_Client.Key("z"), o_Client.Key("t"), o_Client.Key("`t"), Expect(Screen, "done"), Expect(o_Client.IsKeyCaught, 0, "after the replacement")
	o_Client.Key(" "), o_Client.Key("z"), o_Client.Key("z"), o_Client.Key("t"), Expect(o_Client.IsKeyCaught, 1), F_ForgetText(), o_Client.Key("x"), Expect(o_Client.IsKeyCaught, 0, "another word"), F_ForgetText(), Screen := ""
	F_ModifyHDef("zzt``t", "*Z", "done", "SI", false, "AcademicDegrees"), F_ModifyHDef("zzb``t", "B0*", "text", "SI", false, "AcademicDegrees")
}
Step("Tab and Enter wait only if they are needed", CaughtKeys)
TriggerKeyKeepsText()	;e.g. Insert: usually the program forgets the text after it, because the cursor may be moved
{
	global
	local Old := ini_HK_TriggerDef, Key, n
	for Key, n in Map("Insert", 2, "#Insert", 2, "none", 0, "~Insert", 0, "F8", 0, "+Home", 0)
		ini_HK_TriggerDef := Key, F_ForgetText(), o_Client.Key("z"), o_Client.Key("z"), F_OnManagerKeyDown(0x2D, 0x152, 1), Expect(StrLen(o_Layers.Text), n, "key " Key)
	ini_HK_TriggerDef := Old, F_ForgetText(), Screen := ""
}
Step("the trigger key keeps the text", TriggerKeyKeepsText)
Step("api. cat", () => Types("api. cat", "Application Programming Interface. Cat", "Api. cat", "Application Programming Interface. Cat", "API, cat", "APPLICATION PROGRAMMING INTERFACE, cat", "rapi. cat", "rapi. Cat"))
Step("exceptions", () => Types("np. cat", "np. cat", "godz. cat", "godz. cat", "end. cat", "end. Cat"))
Step("order 1, 2, 3 and the common text", () => Types("yes[ cat] dog", "yes! Cat? Dog", "api[ cat", "Application Programming Interface! Cat", "a---b", "a_b", "a; b;; c", "a:b; c"))
Step("immediate definitions", () => Types("btw/ x", "by the way x", "btw/btw/", "by the wayby the way", "end/ cat", "end. Cat"))
Step("output functions", () => Types("long, x", "long text {Enter}, x", "raw/ x", "a{b}+c x", "br/x", "Best regards,`nJohnx", "sp x", "xx", "<i>x", "<i></i>x", "date/", A_YYYY))
Step("emoji", () => Types("🙂. cat", "🤦. Cat"))
Step("backspace and mouse", () => Types("apx←i. cat", "Application Programming Interface. Cat", "ap↖i. ", "api. ", "api.← cat", "Application Programming Interface cat"))
MoveOfCursor()
{
	Types("tag/", "<b></b>"), Expect(o_Layers.Text, "", "position of the cursor is not known")
	Types("ap", "ap"), o_Client.On.KeyDown.Call(0x25, 0x14B, 1), Expect(Type("i. "), "api. ", "after the key Left")
	Types("ap", "ap"), o_Client.On.Lost.Call(), Expect(Type("i. "), "api. ", "after the manager was closed")
	Types("ap", "ap"), HK63_Control(), Expect(Type("i. "), "api. ", "after Control"), Types("ap", "ap"), HK64_Esc(), Expect(Type("i. "), "api. ", "after Esc")
}
Step("text is forgotten", MoveOfCursor)
WaitForRow(Row)	;the key is sent to the list of the menu, so it takes a moment
{
	loop 100
		if (SendMessage(0x0188, 0, 0, Id_LB_HMenu) = Row - 1)	;LB_GETCURSEL
			return
		else
			Sleep(20)
	throw Error("row " Row " of the menu was not selected", -1)
}
MenuInLayer()	;the next layers continue after the choice
{
	global Screen
	Types("x deg. ", "x "), Expect(o_Layers.IsWaiting(), 1), Expect(DllCall("IsWindow", "Ptr", HMenuAHKHwnd), 1)
	F_HMenu_Keyboard("MSI", "2"), Expect(Screen, "x Master of Science."), Expect(Type(" cat"), "x Master of Science. Cat")
	Types("deg.", ""), F_HMenu_Keyboard("MSI", "3"), Expect(Type(" cat"), "np. cat", "exception in a text from the menu")
	Types("deg.", ""), F_HMenu_Keyboard("MSI", "Down"), WaitForRow(2), Expect(o_Layers.IsWaiting(), 1), F_HMenu_Keyboard("MSI", "Enter"), Expect(Screen, "Master of Science.")
	Types("x deg.", "x "), HK1_Esc(), Expect(Screen, "x deg"), Expect(o_Layers.IsWaiting(), 0), Expect(Type("x"), "x degx")
	Types("pas,", ""), F_HMenu_Keyboard("MCL", "1"), Expect(Type(" x"), "one, x"), Expect(o_Client.IsMenu, 0), Expect(v_InputH.InProgress, 0, "own InputHook is not used")
}
Step("menus", MenuInLayer)
Undo()
{
	global Screen
	Types("btw/", "by the way"), F_Undo(), Expect(Screen, "btw/"), Expect(o_Layers.Text, "")
	Types("api.", "Application Programming Interface."), F_Undo(), Expect(Screen, "api")
}
Step("undo", Undo)
MenuKeys()	;they come from the manager, because it blocks them
{
	global Screen, T_Messages
	Types("deg.", ""), Type("9x"), Expect(o_Layers.IsWaiting(), 1), Type("2 c"), Expect(Screen, "Master of Science. C"), Expect(DllCall("IsWindow", "Ptr", HMenuAHKHwnd), 0)
	Types("deg.", ""), Type("`t"), WaitForRow(2), Type("`n"), Expect(Screen, "Master of Science.")
	Types("x deg.", "x "), Type(Chr(27)), Expect(Screen, "x deg"), Expect(o_Client.IsMenu, 0), Expect(Type("y"), "x degy")
	T_Messages := "", Types("deg.", ""), Type("?"), Sleep(60), Expect(InStr(T_Messages, "Shift + Tab") > 0, 1), Type("1"), Expect(Screen, "MSc.")
}
Step("keys of a menu", MenuKeys)
HeldKeys()	;typed during the replacement
{
	o_Client.Log := "", o_Client.During := " cat. d", Types("api.", "Application Programming Interface. Cat. D"), Expect(o_Client.Log, "begin end begin end begin end ")
	o_Client.During := "2 c", Types("deg.", "Master of Science. C")
}
Step("keys typed during the replacement", HeldKeys)
KeysBeforeHolding()	;pressed after EndChar, before the manager started to hold keys back: they are on the screen already
{
	global Screen
	loop 2
	{
		Screen := "", o_Layers.Reset(), v_InputString := "", Type(A_Index = 1 ? "api" : "deg"), o_Client.Key(".", A_Index = 1 ? " c" : "2"), Expect(Screen, A_Index = 1 ? "Application Programming Interface. C" : "Master of Science.")
	}
}
Step("keys typed before holding", KeysBeforeHolding)
Refused()	;the manager says that it is too late, or it is not running
{
	global T_Sent
	o_Client.Result := 2, Types("btw/", "btw/"), Expect(o_Layers.Text, ""), o_Client.Result := 1, Types("btw/", "by the way")
	o_Client.Result := 0, T_Sent := "", Types("btw/ x", "by the way x"), Expect(SubStr(T_Sent, 1, 30), "<0>{BackSpace 4}<0>by the way", "written by the application itself"), o_Client.Result := 1
}
Step("manager refuses or is not running", Refused)
AnswerIsQuick()	;before tips are searched
{
	local Before := o_Client.Answers
	Types("ab", "ab"), Expect(o_Client.Answers >= Before + 2, 1)
}
Step("answer before tips", AnswerIsQuick)
OtherOutput()	;undo, choice from tips, Caps Lock, program
{
	global Screen, T_Messages, T_Sent, v_InputString, v_Qinput
	Types("btw/", "by the way"), o_Client.Log := "", F_Undo(), Expect(o_Client.Log, "begin end ")
	T_Messages := "", NewLibrary("Other", 1, "*Z‖run/‖R‖En‖C:\Windows\notepad.exe‖", "*Z‖cl/‖S2‖En‖{CapsLock}‖"), Types("run/", ""), Sleep(60), Expect(InStr(T_Messages, "RUN C:\Windows\notepad.exe") > 0, 1), Expect(o_Client.IsWriting, 0)
	o_Client.Log := "", Screen := "", o_Layers.Reset(), Type("cl/"), Expect(o_Client.Log, "begin CapsLock end ")
	Screen := "", o_Layers.Reset(), v_InputString := "", v_Qinput := "", Type("x bt"), T_Sent := "", F_BackFeed("btw/"), Expect(o_Layers.Text, "", "the full triggerstring is typed from the beginning")
}
Step("other output", OtherOutput)
LastCharacter()	;ShiftFunctions has to know which character is the last one on the screen: ". s" gives ". S", and then Shift gives the capital diacritic. T_Posted: new character, the last typed character
{
	global c_ShiftFunctions, T_Posted, T_Sent
	local Old := c_ShiftFunctions, T
	T_Posted := "", Types("btw/", "by the way"), Expect(T_Posted, "", "without ShiftFunctions")
	c_ShiftFunctions := SubStr(A_ScriptName, 1, -4)	;this script is running for sure
	try
	{
		for T in [["btw/", "by the way", "y/ "], ["ok. s", "ok. S", "Ss "], ["api ", "Application Programming Interface ", ""], ["tag/", "<b></b>", ""], ["pas ", "", ""]]
			T_Posted := "", T_Sent := "", T[2] = "" ? Type(T[1]) : Types(T[1], T[2]), Expect(T_Posted, T[3], T[1]), Expect(InStr(T_Sent, "<2>"), 0, "nothing is sent twice")
		F_HMenu_Keyboard("MCL", "1"), Expect(T_Posted, "", "EndChar is the last one")
	}
	finally
		c_ShiftFunctions := Old
}
Step("last character for ShiftFunctions", LastCharacter)
ConnectedShiftFunctions()	;it uses InputHookManager, too, so it does not have to be restarted. A dummy script stands for it, so no real program can be found
{
	global c_ShiftFunctions
	local File := A_ScriptDir "\HotstringsTestDummy.ahk", Text := "was started before", Time := o_Client.HookTime, Pid := 0, Script := ""
	Expect(c_ShiftFunctions, "HotstringsTestDummy"), FileAppend("#NoTrayIcon`nSetTimer(() => ExitApp(), -20000)", File), Run('"' A_AhkPath '" "' File '"', , , &Pid)
	try
	{
		loop 50
			if (Script := F_FindScript(c_ShiftFunctions))
				break
			else
				Sleep(100)
		Expect(Script.PID, Pid), o_Client.HookTime := 0x7FFFFFFFFFFFFFFF, V1_SetVar("T_Answer", "No"), Told(Text, F_CheckShiftFunctions)
		DllCall("SetPropW", "Ptr", Script.Hwnd, "Str", "InputHookManager", "Ptr", 1), Told("", F_CheckShiftFunctions, "!" Text), Expect(F_CheckShiftFunctions(), 1)
	}
	finally
		ProcessClose(Pid), o_Client.HookTime := Time, V1_SetVar("T_Answer", "Yes")
}
Step("ShiftFunctions connected with the manager", ConnectedShiftFunctions)
Suspending()
{
	global T_Suspended
	local t := A_TickCount
	F_SuspendTipsAndHotkeys(), Expect(o_Client.IsPaused, 1), Types("api. cat", "api. cat"), F_SuspendTipsAndHotkeys(), Expect(o_Client.IsPaused, 0), Expect(v_InputH.InProgress, 0), Types("api. cat", "Application Programming Interface. Cat")
	T_Suspended := true, Types("api. ", "api. "), T_Suspended := false
}
Step("F10 and the search window", Suspending)
AddOne(Trigger, Text)
{
	V1_GuiControl("", IdEdit1, Trigger), V1_GuiControl("", IdEdit2, Text), V1_GuiControl("", IdCheckBox1, 1), F_AddHotstring()
}
Editing()
{
	V1_GuiControl("ChooseString", IdDDL2, "Texts.csv"), F_SelectLibrary()
	AddOne("zz1/", "first"), Types("zz1/", "first"), AddOne("zz1/", "second"), Types("zz1/", "second")
	V1_Gui("HS3: Default")
	loop V1_LV_GetCount()
		if (V1_LV_GetText(A_Index, 2) = "zz1/")
			V1_LV_Modify(A_Index, "+Select +Focus")
	F_LV1_EnDisDefinition(), Types("zz1/", "zz1/"), F_LV1_EnDisDefinition(), Types("zz1/", "second"), F_DeleteHotstring(), Types("zz1/", "zz1/")
}
Step("add, change, disable, delete", Editing)
LibrariesOffOn()	;switched off and on; the same triggerstring in two libraries
{
	global V1_A_ThisMenuItem
	NewLibrary("Second", 1, "*Z‖btw/‖SI‖En‖other text‖"), Types("btw/", "other text")
	V1_A_ThisMenuItem := "Second.csv", F_ToggleLibrary(), Types("btw/", "by the way"), F_ToggleLibrary(), Types("btw/", "other text"), F_ToggleLibrary(), Types("btw/", "by the way")
}
Step("libraries off and on", LibrariesOffOn)
State(Menu, Item)	;1 = ticked, 2 = not available
{
	local M := T_V1.Menus[Menu], Text := Buffer(1024), S := 0
	loop DllCall("GetMenuItemCount", "Ptr", M.Handle)
	{
		DllCall("GetMenuStringW", "Ptr", M.Handle, "UInt", A_Index - 1, "Ptr", Text, "Int", 500, "UInt", 0x400)
		if (StrGet(Text, "UTF-16") = Item)
			return (S := DllCall("GetMenuState", "Ptr", M.Handle, "UInt", A_Index - 1, "UInt", 0x400, "UInt"), (S & 8 ? 1 : 0) + (S & 3 ? 2 : 0))
	}
	return "no such position"
}
LayersMenu()
{
	Expect(State("Configuration", "Use InputHookManager and layers"), 1), Expect(State("Configuration", "Layers configuration"), 0), Expect(State("Configuration", "Output (SendLevel) value"), 2), Expect(State("Configuration", "Input (MinSendLevel) value"), 2), Expect(State("Configuration", "Sequences"), "no such position")
	IniWrite("UseInputHookManager=1`nActive3=0", ini_HADConfig, "OldName"), F_RenameIniSection("OldName", "NewName"), Expect(Saved("NewName", "Active3"), 0), Expect(IniRead(ini_HADConfig, "OldName", , ""), "")
	Expect(o_Client.Level, 1), Set("ini_MinSendLevel", 3), Expect(F_InputLevel(), 1, "the setting which is not available is not used"), Set("ini_MinSendLevel", 1)
	Told("Layers will not be used", F_ToggleManager), V1_IniWrite(1, ini_HADConfig, "Layers", "UseInputHookManager")
}
Step("menu Configuration", LayersMenu)
Ticked(List)	;names and numbers of layers of the selected libraries
{
	local Row := 0, Out := ""
	while (Row := List.GetNext(Row, "Checked"))
		Out .= List.GetText(Row) " " List.GetText(Row, 2) "|"
	return Out
}
RowOf(List, Library)
{
	loop List.GetCount()
		if (List.GetText(A_Index) = Library)
			return A_Index
}
ClickRow(i, Library, IsBox := false)	;as a mouse does it: on the name or on its box
{
	local List := o_LayersWindow.Lists[i], R := Buffer(16, 0), x, y
	List.Modify(RowOf(List, Library), "Vis"), NumPut("Int", IsBox ? 0 : 2, R), SendMessage(0x100E, RowOf(List, Library) - 1, R, List)	;LVM_GETITEMRECT, LVIR_LABEL
	x := IsBox ? 8 : NumGet(R, 0, "Int") + 5, y := (NumGet(R, 4, "Int") + NumGet(R, 12, "Int")) // 2
	PostMessage(0x201, 1, x | y << 16, List), PostMessage(0x202, 0, x | y << 16, List), Sleep(150)
}
LayersWindow()
{
	local W, i, List
	F_GuiLayers(), W := o_LayersWindow
	Expect(SendMessage(0x1304, 0, 0, W.Tab), 3, "tabs"), Expect(W.Tab.Text, "Layer 1"), Expect(W.Lists.Count, 2), Expect(W.Tips.Count, 2), Expect(W.On[1].Value W.On[2].Value W.On[3].Value, "111"), Expect(W.Apply.Enabled, 0)
	for i, List in W.Lists
		Expect(List.GetCount(), ini_LoadLib.Count, "all libraries"), Expect(Ticked(List), i = 2 ? "Capital.csv 2|" : "Keys.csv 3|")
	Expect(DllCall("IsWindowEnabled", "Ptr", HS3GuiHwnd), 0), Expect(StrCompare(W.Lists[2].GetText(1), W.Lists[2].GetText(2)) < 0, 1, "alphabetical order")
	Press(W.On[2].Hwnd), Expect(W.Apply.Enabled, 1), Press(W.On[2].Hwnd), Expect(W.Apply.Enabled, 0, "nothing is different"), Press(W.On[2].Hwnd), Press(W.Cancel.Hwnd)
	Expect(o_LayersWindow, ""), Expect(DllCall("IsWindowEnabled", "Ptr", HS3GuiHwnd), 1), Expect(o_Layers.List[2].On, 1, "after Cancel")
}
Step("window Layers configuration", LayersWindow)
PictureWithManager()	;the menu reads its keys itself, so the manager has to be paused in the meantime
{
	local File := A_ScriptDir "\hotstrings.ico", Copied := ""
	T_ClipboardPicture.DefineProp("Copy", {Call: (This, File) => (Copied := File, "")})
	F_ModifyHDef("zqlogo/", "*", File, "P", true, "AcademicDegrees.csv"), Type("zqlogo/"), T_Settle(), Sleep(30), Expect(IsObject(o_PictureMenu) ? 1 : 0, 1, "menu"), Expect(o_Client.IsPaused, 1)
	F_PictureKey("2"), Expect(Copied, File), Expect(o_Client.IsPaused, 0), F_ModifyHDef("zqlogo/", "*", File, "P", false, "AcademicDegrees.csv")
}
Step("picture", PictureWithManager)
;Requests 20 and 14 together with the manager
SortedMenu()
{
	Set("ini_MenuByUsage", true), Types("deg.", ""), F_HMenu_Keyboard("MSI", "2"), Expect(Screen, "Master of Science."), Types("deg.", ""), F_HMenu_Keyboard("MSI", "1"), Expect(Screen, "Master of Science.", "the chosen one is the first now"), Set("ini_MenuByUsage", false)
	Types("deg.", ""), F_HMenu_Keyboard("MSI", "2"), Expect(Screen, "Master of Science.", "order of the definition")
}
Step("menu sorted by usage", SortedMenu)
Temporary()
{
	T_OneDayOnly.DefineProp("Recycle", {Call: (This, File) => FileDelete(File)}), o_Store.CreateLibrary("OneDayOnly"), F_ModifyHDef("zqtmp/", "*", "temporary", "SI", true, "OneDayOnly.csv"), F_AddToTables(o_Store.Add("OneDayOnly", "*", "zqtmp/", "SI", "temporary"), "OneDayOnly", "*", "zqtmp/", "SI", "En", "temporary", "")
	Types("zqtmp/", "temporary"), Expect(F_EmptyOneDayOnly(true), 1), Types("zqtmp/", "zqtmp/")
}
Step("library OneDayOnly is emptied", Temporary)
;Request 43: "I'd like to be able to exclude certain windows from executing specific libraries": LaTeX symbols in a LaTeX editor, Unicode symbols everywhere else
T_Front := {Hwnd: 1, Exe: "winword.exe"}, T_ActiveWindow.DefineProp("Hwnd", {Call: (*) => T_Front.Hwnd}), T_ActiveWindow.DefineProp("Exe", {Call: (*) => T_Front.Exe}), T_ActiveWindow.DefineProp("Title", {Call: (*) => "x"}), T_ActiveWindow.DefineProp("IsOwn", {Call: (*) => false})
InProgram(Exe, Text)	;the user activates a window and types at once: the message of Windows may come later
{
	static n := 100
	Set("Screen", ""), F_ForgetText(), T_Front.Hwnd := ++n, T_Front.Exe := Exe
	return Type(Text)
}
TipsNow()
{
	local Text := "", Tip
	for Tip in a_TipsHS
		Text .= Tip "|"
	return Text
}
TwoLibraries()
{
	global
	local Rules := T_ExcludedPrograms, Name, n := 0
	for Name in ["AcademicDegrees", "CircledNumbers"]	;they stand for the libraries with Unicode and LaTeX symbols
		F_ModifyHDef("zqalpha/", "*", n ? "\alpha" : "α", "SR", true, Name ".csv"), F_AddToTables(9000000 + ++n, Name, "*", "zqalpha/", "SR", "En", n = 2 ? "\alpha" : "α", "")
	F_RefreshTips(), Expect(InProgram("winword.exe", "zqalpha/"), "\alpha", "no rules: the last one")
	o_Excluded.Rules := [Rules.Rule("texstudio.exe", , "Only", ["CircledNumbers"]), Rules.Rule("texstudio.exe", , "Not", ["AcademicDegrees"])], F_RefreshTips(), F_StartExcluded()
	Expect(InProgram("winword.exe", "zqalpha/"), "α", "Unicode in Word"), Expect(InProgram("texstudio.exe", "zqalpha/"), "\alpha", "LaTeX in TeXstudio"), Expect(InProgram("notepad.exe", "zqalpha/"), "α", "and back")
	InProgram("winword.exe", "zqalph"), Expect(TipsNow(), "α|", "tips in Word"), InProgram("texstudio.exe", "zqalph"), Expect(TipsNow(), "\alpha|", "tips in TeXstudio")
	o_Excluded.Rules := [Rules.Rule("game.exe")], F_RefreshTips(), F_StartExcluded(), Expect(InProgram("game.exe", "zqalpha/"), "zqalpha/", "nothing in a game"), Expect(T_Suspended, 1), Expect(InProgram("winword.exe", "zqalpha/"), "\alpha", "after the game")
	F_GuiExcluded(), Press(o_ExcludedWindow.Add.Hwnd), Expect(o_ExcludedWindow.Editor.Kinds["Only"].Enabled, 1, "with the manager libraries can be chosen"), Expect(o_ExcludedWindow.Editor.List.Enabled, 0), Press(o_ExcludedWindow.Editor.Kinds["Only"].Hwnd), Expect(o_ExcludedWindow.Editor.List.Enabled, 1)
	o_ExcludedWindow.Editor.Exe.Text := "texstudio.exe", Told("at least one library", () => Press(o_ExcludedWindow.Editor.Ok.Hwnd)), o_ExcludedWindow.Editor.List.Modify(1, "Check"), Name := o_ExcludedWindow.Editor.List.GetText(1), Press(o_ExcludedWindow.Editor.Ok.Hwnd), Expect(o_ExcludedWindow.List.GetText(2, 3), "these libraries work only there: " Name)
	Press(o_ExcludedWindow.Apply.Hwnd), Expect(Saved("ExcludedPrograms", "Libraries2"), Name), Expect(Saved("ExcludedPrograms", "Kind2"), "Only"), Press(o_ExcludedWindow.Close.Hwnd)
	o_Excluded.Rules := [], F_StartExcluded()
	for Name in ["AcademicDegrees", "CircledNumbers"]
		F_ModifyHDef("zqalpha/", "*", "", "SR", false, Name ".csv")
	a_Id.Length -= 2, a_Options.Length -= 2, a_Triggerstring.Length -= 2, a_OutputFunction.Length -= 2, a_EnableDisable.Length -= 2, a_Hotstring.Length -= 2, a_Comment.Length -= 2, a_Library.Length -= 2, F_RefreshTips(), Expect(InProgram("winword.exe", "zqalpha/"), "zqalpha/")
}
Step("single libraries in chosen programs", TwoLibraries)
SwitchLayer()
{
	F_GuiLayers(), Press(o_LayersWindow.On[2].Hwnd), Press(o_LayersWindow.Apply.Hwnd), Expect(o_LayersWindow.Apply.Enabled, 0), Types("api. cat", "Application Programming Interface. cat"), Expect(Saved("Layers", "Active2"), 0)
	Press(o_LayersWindow.On[2].Hwnd), Press(o_LayersWindow.Close.Hwnd), Expect(o_LayersWindow, ""), Types("api. cat", "Application Programming Interface. Cat"), Expect(Saved("Layers", "Active2"), 1)
}
Step("layer off and on", SwitchLayer)
MoveLibraries()	;by clicks
{
	local W
	F_GuiLayers(), W := o_LayersWindow, W.Tab.Choose(2), Sleep(30)
	ClickRow(2, "Keys.csv"), Expect(Ticked(W.Lists[2]), "Capital.csv 2|Keys.csv 2|", "click on the name"), Expect(Ticked(W.Lists[3]), "", "a library belongs to one layer"), Expect(W.Apply.Enabled, 1), Expect(o_Store.Layer("Keys"), 3, "before Apply")
	Press(W.Apply.Hwnd), Expect(o_Store.Layer("Keys"), 2), Expect(o_Layers.List[2].Count(), 85), Expect(o_Layers.List[3].Count(), 0), Expect(W.Apply.Enabled, 0)
	ClickRow(2, "Keys.csv", true), Expect(Ticked(W.Lists[2]), "Capital.csv 2|", "click on the box"), Expect(W.LayerOf["Keys.csv"], 1), Press(W.Apply.Hwnd), Expect(o_Store.Layer("Keys"), 1), Types("yes[ cat", "yes! Cat")
	W.Tab.Choose(3), Sleep(30), ClickRow(3, "Keys.csv"), ClickRow(3, "Texts.csv", true), ClickRow(3, "Texts.csv"), Expect(Ticked(W.Lists[3]), "Keys.csv 3|"), Press(W.Close.Hwnd), Expect(o_Store.Layer("Keys"), 3), Expect(o_Store.Layer("Texts"), 1), Expect(o_Layers.List[3].Count(), 5), Types("yes[ cat", "yes! Cat")
}
Step("libraries are moved to another layer", MoveLibraries)
Tips()
{
	local n := a_Combined.Length
	Expect(n < a_Id.Length, 1), F_GuiLayers(), Press(o_LayersWindow.Tips[2].Hwnd), Press(o_LayersWindow.Close.Hwnd), Expect(a_Combined.Length - n, 80), Expect(Saved("Layers", "Tips2"), 1)
	F_GuiLayers(), Expect(o_LayersWindow.Tips[2].Value, 1), Press(o_LayersWindow.Tips[2].Hwnd), Press(o_LayersWindow.Close.Hwnd), Expect(a_Combined.Length, n)
	global Screen := "", v_InputString := "", v_Qinput := ""
	o_Layers.Reset(), Type("ap"), Expect(a_Tips.Length > 0, 1, "tips enabled " ini_TTTtEn ", input [" v_InputString "], q [" v_Qinput "], combined " a_Combined.Length), Expect(v_InputString, "ap")
}
Step("tips of layers", Tips)
;Words of the user: 'Ala ma kota. A', after 'A' no triggerstring tip; after 'p' "the triggerstring tips start from p, when actually they should display those which start from 'ap'"; after 'i' only those "which start from 'pi', when actually I am just one character from triggering the 'api' one"
TipList()
{
	local Text := "", Tip
	for Tip in a_Tips
		Text .= (A_Index = 1 ? "" : " ") Tip
	return Text
}
Begins(What)	;all displayed tips begin with this text, and there is at least one
{
	local Tip
	Expect(a_Tips.Length > 0, 1, "tips for " What ", remembered [" v_InputString "]")
	for Tip in a_Tips
		Expect(SubStr(Tip, 1, StrLen(What)) = What, 1, "tip [" Tip "] for " What)
	return a_Tips.Length
}
AfterLayer2()
{
	local Out := ""
	Set("Screen", "", "v_InputString", "", "v_Qinput", ""), o_Layers.Reset(), Type("Ala ma kota. a"), Expect(Screen, "Ala ma kota. A")
	for Char in ["", "p", "i"]
		Type(Char), T_Log("   after [" SubStr(Screen, 14) "]: " a_Tips.Length " tips: " SubStr(TipList(), 1, 90))
	Set("Screen", "", "v_InputString", "", "v_Qinput", ""), o_Layers.Reset(), Type("Ala ma kota. a")
	Out .= Begins("a") " ", Type("p"), Out .= Begins("ap") " ", Type("i"), Out .= Begins("api"), Expect(InStr(" " TipList() " ", " api ") > 0, 1, TipList())
	Type(" "), Expect(Screen, "Ala ma kota. Application Programming Interface ", "the hotstring itself")
	return Out
}
Step("tips after a hotstring of Layer 2", AfterLayer2)
StillTheSame()	;cases in which nothing should change
{
	Types("btw/", "by the way"), Expect(v_InputString, "", "the text of Layer 1 cannot trigger Layer 1 again"), Expect(Type("ap"), "by the wayap"), Begins("ap")
	Types("api. ", "Application Programming Interface. "), Expect(Trim(v_InputString), "", "EndChar"), Types("np. ap", "np. ap"), Begins("ap"), Types("xx. ap←", "xx. A"), Expect(v_InputString, "A", "Backspace"), Begins("a"), Types("xx. ap↖", "xx. Ap"), Expect(v_InputString, "", "mouse click"), Types("ab", "ab")
}
Step("tips: other cases", StillTheSame)
KeysBeforeTips()	;keys pressed during the replacement are released before tips are searched
{
	local AtEnd := "?"
	o_Client.DefineProp("End", {Call: (This) => (AtEnd := "[" v_InputString "]", T_Client.Prototype.End.Call(This))})
	Types("xx. a", "xx. A"), o_Client.DeleteProp("End"), Expect(AtEnd, "[]", "remembered text when keys are released"), Expect(v_InputString, "A", "remembered text later"), Begins("a")
}
Step("tips: keys first", KeysBeforeTips)
;Words of the user: "tips below the message 'hotstring was issued', but conditionally: if this tooltip is not displayed (e.g. It was disabled), then show this tooltip in the default location"
Shown(Text)	;types the text, returns places of both windows: {Message, Tips}, 0 = it is not displayed
{
	local Tips := 0, Name := "TT_C" ini_TTCn "Hwnd"
	Set("Screen", "", "v_InputString", "", "v_Qinput", ""), o_Layers.Reset(), F_DestroyTriggerstringTips(ini_TTCn), V1_Gui("Tt_HWT: Hide"), Type(Text), Sleep(150)
	return {Message: IsShown(Tt_HWTHwnd) ? Box(Tt_HWTHwnd) : 0, Tips: %Name% and IsShown(%Name%) ? Box(%Name%) : 0}
}
Place(B) => IsObject(B) ? B.L "," B.T " - " B.R "," B.B : "none"
BelowTheMessage()
{
	local Usual, W, Old := ini_TTCn, Columns, L, Top, R, Bottom, Out := ""
	Set("T_KeepPlace", true), MonitorGetWorkArea(MonitorGetPrimary(), &L, &Top, &R, &Bottom)
	for Columns in [1, 2, 3]
	{
		Set("ini_TTCn", Columns, "ini_OHTtEn", 1), Usual := Shown("x a"), Expect(Usual.Message, 0, "no hotstring, no message"), Expect(IsObject(Usual.Tips), 1, "ordinary tips")
		W := Shown("xx. a"), Expect(IsObject(W.Message) and IsObject(W.Tips), 1, "both are displayed, columns " Columns), Expect(W.Tips.T, W.Message.B, "directly below the message: " Place(W.Message) " and " Place(W.Tips)), Expect(W.Tips.L, W.Message.L, "the same left edge"), Out .= Place(W.Message) " / " Place(W.Tips) "; "
		Type("p"), Sleep(150), W := {Message: IsShown(Tt_HWTHwnd), Tips: Box(TT_C%Columns%Hwnd)}, Expect(W.Message, 0, "the next character hides the message"), Expect(W.Tips.B, Usual.Tips.B, "usual place again"), Expect(W.Tips.L, Usual.Tips.L)
		Set("ini_OHTtEn", 0), W := Shown("xx. a"), Expect(W.Message, 0, "message is disabled"), Expect(Place(W.Tips), Place(Usual.Tips), "usual place"), Set("ini_OHTtEn", 1)
	}
	Set("ini_TTCn", 2), Usual := Shown("x a"), Set("ini_TTTP", 2), W := Shown("xx. a"), Expect(Place(W.Tips), Place(Usual.Tips), "tips and the message have different places in the settings"), Set("ini_TTTP", 1)
	Set("T_MouseY", Bottom - 40), Usual := Shown("x a"), W := Shown("xx. a"), Expect(Place(W.Tips), Place(Usual.Tips), "no space under the message at the bottom of the screen"), Expect(W.Tips.B <= W.Message.T, 1, "the message is not covered"), Set("T_MouseY", 500)
	Set("T_MouseX", R - 60), W := Shown("xx. a"), Expect(W.Tips.T, W.Message.B), Expect(W.Tips.R <= R, 1, "right edge of the screen " Place(W.Tips)), Set("T_MouseX", 600)
	F_DestroyTriggerstringTips(ini_TTCn), V1_Gui("Tt_HWT: Hide"), Set("ini_TTCn", Old, "T_KeepPlace", false)
	return Out
}
Step("tips below the message", BelowTheMessage)
Reimport()	;a changed .csv file stays in its layer
{
	FileAppend("*?Z‖[[‖SI‖En‖x‖`r`n", ini_HADL "\Keys.csv", "UTF-8"), F_ImportChangedLibraries("menu"), Expect(o_Store.Layer("Keys"), 3), Expect(o_Layers.List[3].Count(), 6), Types("yes[ cat", "yes! Cat")
}
Step("import keeps the layer", Reimport)
Counting() => (InfoWindow("Application statistics", F_AppStats), Expect(v_LogCounter > 50, 1), v_LogCounter " hotstrings")
Step("statistics", Counting)
