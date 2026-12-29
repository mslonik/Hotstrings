;InputHookManager is switched on, but it is simulated here: characters are typed into a simulated screen, and everything what the application sends is written there, too.
class T_Client	;stands for T_InputHookClient and for the manager; keys typed during a replacement are in Early (already on the screen) and During (blocked)
{
	__New(Name, Position, On, Level) => (this.On := On, this.Level := Level, this.IsWriting := false, this.IsMenu := false, this.IsPaused := false, this.HookTime := 1, this.Early := "", this.During := "", this.Held := "", this.Log := "", this.Result := 1, this.Answers := 0, this.IsConnected := false)
	Prepare() => 0
	Connect(Time := 0) => this.IsConnected := true
	Close() => this.IsConnected := false
	Answer() => this.Answers++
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
		Out := T_Sequence.Render(Text, "SI"), Screen := T_Sequence.CutChars(Screen, Out.Back) Out.Text
}
Type(Text)	;returns the screen; ← = Backspace, ↖ = mouse click
{
	global Screen
	loop parse, Text
		switch A_LoopField
		{
			case "←": Screen := T_Sequence.CutChars(Screen, 1), o_Client.On.KeyDown.Call(8, 14, 1), o_Client.On.KeyUp.Call(8, 14)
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
		Screen := "", o_Sequences.Reset(), v_InputString := "", Type(Pairs[2 * A_Index - 1])
		Expect(Screen, Pairs[2 * A_Index], "[" Pairs[2 * A_Index - 1] "]")
		if (!o_Sequences.IsWaiting() and o_Sequences.Text != "")
			Expect(o_Sequences.Text == SubStr(Screen, -StrLen(o_Sequences.Text)), 1, "common text [" o_Sequences.Text "]")
	}
}
NewLibrary(Name, Sequence, Lines*)
{
	local L
	FileAppend("", ini_HADL "\" Name ".csv", "UTF-8")
	for L in Lines
		FileAppend(L "`r`n", ini_HADL "\" Name ".csv", "UTF-8")
	o_Store.ImportCsv(ini_HADL "\" Name ".csv", false, Sequence), o_Store.MarkSynchronized(Name, ini_HADL "\" Name ".csv")
	F_ReadSequencesOfLibraries(), F_LoadDefinitionsFromFile(Name ".csv"), F_RefreshLibraries()
}
Prepare()
{
	local i, Capital := [], c
	Expect(ini_UseManager, 1), Expect(o_Sequences.List[1].Count() > 100, 1), Expect(T_States.Count, 0, "definitions known to AutoHotkey")
	for c in [". ", "! ", "? "]
		loop 26
			Capital.Push("Z*CB0?‖" c Chr(96 + A_Index) "‖S2‖En‖{BS}{U+" Format("{:04X}", 64 + A_Index) "}‖")
	for c in ["np.", "godz."]
		Capital.Push("*B0Z‖" c "‖SI‖En‖‖")
	NewLibrary("Texts", 1, "Z‖api‖SI‖En‖Application Programming Interface‖", "*Z‖btw/‖SI‖En‖by the way‖", "Z‖long‖CL‖En‖long text {Enter}‖", "*Z‖raw/‖SR‖En‖a{b}+c‖", "*Z‖br/‖SI‖En‖Best regards,{Enter}John‖", "*OZ‖tag/‖SI‖En‖<b></b>{left 4}‖"
		, "Z‖deg‖MSI‖En‖MSc¦Master of Science¦np‖", "Z‖pas‖MCL‖En‖one¦two‖", "O‖sp‖SI‖En‖x‖", "?*‖🙂‖SI‖En‖🤦‖", "*Z‖end/‖S1‖En‖end.‖", "*B0‖<i>‖SI‖En‖</i>‖", "*Z‖date/‖SI‖En‖A_YYYY‖")
	NewLibrary("Capital", 2, Capital*), NewLibrary("Keys", 3, "*?Z‖[‖S2‖En‖{U+0021}‖", "*?Z‖]‖S2‖En‖{U+003F}‖", "*?Z‖---‖SI‖En‖_‖", "*?Z‖; ‖SI‖En‖:‖", "*?Z‖;;‖SI‖En‖;‖")
	Expect(o_Sequences.List[2].Count(), 80), Expect(o_Sequences.List[3].Count(), 5), Expect(F_SequenceOf("Keys.csv"), 3), Expect(F_SequenceOf("AcademicDegrees"), 1)
	F_GUIInit()
}
Step("sequences: definitions are loaded", Prepare)
Step("api. cat", () => Types("api. cat", "Application Programming Interface. Cat", "Api. cat", "Application Programming Interface. Cat", "API, cat", "APPLICATION PROGRAMMING INTERFACE, cat", "rapi. cat", "rapi. Cat"))
Step("exceptions", () => Types("np. cat", "np. cat", "godz. cat", "godz. cat", "end. cat", "end. Cat"))
Step("order 1, 2, 3 and the common text", () => Types("yes[ cat] dog", "yes! Cat? Dog", "api[ cat", "Application Programming Interface! Cat", "a---b", "a_b", "a; b;; c", "a:b; c"))
Step("immediate definitions", () => Types("btw/ x", "by the way x", "btw/btw/", "by the wayby the way", "end/ cat", "end. Cat"))
Step("output functions", () => Types("long, x", "long text {Enter}, x", "raw/ x", "a{b}+c x", "br/x", "Best regards,`nJohnx", "sp x", "xx", "<i>x", "<i></i>x", "date/", A_YYYY))
Step("emoji", () => Types("🙂. cat", "🤦. Cat"))
Step("backspace and mouse", () => Types("apx←i. cat", "Application Programming Interface. Cat", "ap↖i. ", "api. ", "api.← cat", "Application Programming Interface cat"))
MoveOfCursor()
{
	Types("tag/", "<b></b>"), Expect(o_Sequences.Text, "", "position of the cursor is not known")
	Types("ap", "ap"), o_Client.On.KeyDown.Call(0x25, 0x14B, 1), Expect(Type("i. "), "api. ", "after the key Left")
	Types("ap", "ap"), o_Client.On.Lost.Call(), Expect(Type("i. "), "api. ", "after the manager was closed")
	Types("ap", "ap"), HK63_Control(), Expect(Type("i. "), "api. ", "after Control"), Types("ap", "ap"), HK64_Esc(), Expect(Type("i. "), "api. ", "after Esc")
}
Step("text is forgotten", MoveOfCursor)
MenuInSequence()	;the next sequences continue after the choice
{
	global Screen
	Types("x deg. ", "x "), Expect(o_Sequences.IsWaiting(), 1), Expect(DllCall("IsWindow", "Ptr", HMenuAHKHwnd), 1)
	F_HMenu_Keyboard("MSI", "2"), Expect(Screen, "x Master of Science."), Expect(Type(" cat"), "x Master of Science. Cat")
	Types("deg.", ""), F_HMenu_Keyboard("MSI", "3"), Expect(Type(" cat"), "np. cat", "exception in a text from the menu")
	Types("deg.", ""), F_HMenu_Keyboard("MSI", "Down"), Sleep(80), Expect(o_Sequences.IsWaiting(), 1), F_HMenu_Keyboard("MSI", "Enter"), Expect(Screen, "Master of Science.")
	Types("x deg.", "x "), HK1_Esc(), Expect(Screen, "x deg"), Expect(o_Sequences.IsWaiting(), 0), Expect(Type("x"), "x degx")
	Types("pas,", ""), F_HMenu_Keyboard("MCL", "1"), Expect(Type(" x"), "one, x"), Expect(o_Client.IsMenu, 0), Expect(v_InputH.InProgress, 0, "own InputHook is not used")
}
Step("menus", MenuInSequence)
Undo()
{
	global Screen
	Types("btw/", "by the way"), F_Undo(), Expect(Screen, "btw/"), Expect(o_Sequences.Text, "")
	Types("api.", "Application Programming Interface."), F_Undo(), Expect(Screen, "api")
}
Step("undo", Undo)
MenuKeys()	;they come from the manager, because it blocks them
{
	global Screen, T_Messages
	Types("deg.", ""), Type("9x"), Expect(o_Sequences.IsWaiting(), 1), Type("2 c"), Expect(Screen, "Master of Science. C"), Expect(DllCall("IsWindow", "Ptr", HMenuAHKHwnd), 0)
	Types("deg.", ""), Type("`t"), Sleep(80), Type("`n"), Expect(Screen, "Master of Science.")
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
		Screen := "", o_Sequences.Reset(), v_InputString := "", Type(A_Index = 1 ? "api" : "deg"), o_Client.Key(".", A_Index = 1 ? " c" : "2"), Expect(Screen, A_Index = 1 ? "Application Programming Interface. C" : "Master of Science.")
	}
}
Step("keys typed before holding", KeysBeforeHolding)
Refused()	;the manager says that it is too late, or it is not running
{
	global T_Sent
	o_Client.Result := 2, Types("btw/", "btw/"), Expect(o_Sequences.Text, ""), o_Client.Result := 1, Types("btw/", "by the way")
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
	o_Client.Log := "", Screen := "", o_Sequences.Reset(), Type("cl/"), Expect(o_Client.Log, "begin CapsLock end ")
	Screen := "", o_Sequences.Reset(), v_InputString := "", v_Qinput := "", Type("x bt"), T_Sent := "", F_BackFeed("btw/"), Expect(o_Sequences.Text, "", "the full triggerstring is typed from the beginning")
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
Ticks(Menu)	;ticked positions
{
	local M := T_V1.Menus[Menu], Text := Buffer(1024), Out := ""
	loop DllCall("GetMenuItemCount", "Ptr", M.Handle)
		if (DllCall("GetMenuState", "Ptr", M.Handle, "UInt", A_Index - 1, "UInt", 0x400, "UInt") & 8)
			DllCall("GetMenuStringW", "Ptr", M.Handle, "UInt", A_Index - 1, "Ptr", Text, "Int", 500, "UInt", 0x400), Out .= StrGet(Text, "UTF-16") "|"
	return Out
}
FromMenu(Menu, Item, Fn) => (V1_SetVar("V1_A_ThisMenu", Menu), V1_SetVar("V1_A_ThisMenuItem", Item), Fn())
SequenceMenu()
{
	Expect(Ticks("SequencesSubmenu"), "Use InputHookManager|"), Expect(Ticks("Sequence2"), "Active|Capital.csv|"), Expect(Ticks("Sequence3"), "Active|Keys.csv|"), Expect(InStr(Ticks("Sequence1"), "Active|Triggerstring tips|") = 1, 1)
	FromMenu("Sequence2", "Active", F_ToggleSequence), Expect(Ticks("Sequence2"), "Capital.csv|"), Types("api. cat", "Application Programming Interface. cat")
	FromMenu("Sequence2", "Active", F_ToggleSequence), Types("api. cat", "Application Programming Interface. Cat"), Expect(V1_IniRead(ini_HADConfig, "Sequences", "Active2"), 1)
	FromMenu("Sequence1", "Keys.csv", F_LibraryToSequence), Expect(Ticks("Sequence3"), "Active|"), Expect(o_Store.Layer("Keys"), 1), Expect(o_Sequences.List[3].Count(), 0), Types("yes[ cat", "yes! Cat")
	Told("already belongs", () => FromMenu("Sequence1", "Keys.csv", F_LibraryToSequence)), Told("now belongs to the sequence Hotstrings3", () => FromMenu("Sequence3", "Keys.csv", F_LibraryToSequence)), Expect(o_Sequences.List[3].Count(), 5), Types("yes[ cat", "yes! Cat")
}
Step("menu Sequences", SequenceMenu)
Tips()
{
	local n := a_Combined.Length
	Expect(n < a_Id.Length, 1), FromMenu("Sequence2", "Triggerstring tips", F_ToggleSequenceTips), Expect(a_Combined.Length - n, 80), FromMenu("Sequence2", "Triggerstring tips", F_ToggleSequenceTips), Expect(a_Combined.Length, n)
	global Screen := "", v_InputString := "", v_Qinput := ""
	o_Sequences.Reset(), Type("ap"), Expect(a_Tips.Length > 0, 1, "tips enabled " ini_TTTtEn ", input [" v_InputString "], q [" v_Qinput "], combined " a_Combined.Length), Expect(v_InputString, "ap")
}
Step("tips of sequences", Tips)
Reimport()	;a changed .csv file stays in its sequence
{
	FileAppend("*?Z‖[[‖SI‖En‖x‖`r`n", ini_HADL "\Keys.csv", "UTF-8"), F_ImportChangedLibraries("menu"), Expect(o_Store.Layer("Keys"), 3), Expect(o_Sequences.List[3].Count(), 6), Types("yes[ cat", "yes! Cat")
}
Step("import keeps the sequence", Reimport)
Counting() => (Told("Application statistics", F_AppStats), Expect(v_LogCounter > 50, 1), v_LogCounter " hotstrings")
Step("statistics", Counting)
