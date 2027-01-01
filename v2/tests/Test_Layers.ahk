#Requires AutoHotkey v2.0
#Include TestCommon.ahk
#Include ..\lib\Layers.ahk
T_RunAll()

;Layers as used by the author: Layer 1 (texts) -> Layer 2 (first capital) -> Layer 3 (keys)
T_Make(Text := "", Keys := "")
{
	local All := T_Layers(3), D, c
	for D in (Text is Array ? Text : [])
		All.List[1].Set(D[1], D[2], D[3], D[4])
	for D in ["np.", "tj."]
		All.List[2].Set("*B0Z", D, "SI", "")
	for D in [". ", "! ", "? "]
		loop 26
			c := Chr(96 + A_Index), All.List[2].Set("Z*CB0?", D c, "S2", "{BS}{U+" Format("{:04X}", 64 + A_Index) "}")
	for D in (Keys is Array ? Keys : [])
		All.List[3].Set(D[1], D[2], D[3], D[4])
	All.Screen := "", All.Fired := []
	All.Writer := T_Write.Bind(All)
	return All
}

T_Write(All, M, Back, EndChar, Tail)	;simulates an editor: what the application really sends
{
	local Out
	All.Screen := SubStr(All.Screen, 1, StrLen(All.Screen) - Back), All.Fired.Push(M.Def.Trigger)
	if (M.Def.Fun = "MSI" or M.Def.Fun = "MCL")
		return (All.Screen .= "[menu]", {Pending: true})
	Out := T_Layer.Render(T_Layer.FollowCase(M.Def.Hotstring, M.Typed, M.Def.Opt.Case), M.Def.Fun)
	All.Screen := SubStr(All.Screen, 1, StrLen(All.Screen) - Out.Back) Out.Text EndChar Tail
	return Out
}

T_Screen(All, Text)
{
	loop parse, Text
		All.Screen .= A_LoopField, All.Type(A_LoopField)
	T_Equal(All.IsWaiting() or All.Text = "" or SubStr(All.Screen, -StrLen(All.Text)) == All.Text, 1)	;common text = end of the screen
	return All.Screen
}

T_Api() => [["Z", "api", "SI", "Application Programming Interface"], ["*Z", "btw/", "SI", "by the way"]]
T_Keys() => [["*?Z", "[", "S2", "{U+0021}"], ["*?Z", "]", "S2", "{U+003F}"], ["*?Z", "---", "SI", "_"], ["*?Z", "; ", "SI", ":"], ["*?Z", ";;", "SI", ";"]]

Test_ApiDotCat()	;the case from the request
{
	T_Equal(T_Screen(T_Make(T_Api()), "api. cat"), "Application Programming Interface. Cat")
}

Test_OtherEndChars()
{
	T_Equal(T_Screen(T_Make(T_Api()), "api! cat"), "Application Programming Interface! Cat")
	T_Equal(T_Screen(T_Make(T_Api()), "api, cat"), "Application Programming Interface, cat")
}

Test_LaterLayerIsVisibleForThePreviousOnes()	;order 1, 2, 3 and the common text: Layer 3 changes "[" into "!", "]" into "?"
{
	T_Equal(T_Screen(T_Make(T_Api(), T_Keys()), "yes[ cat] dog"), "yes! Cat? Dog")
	T_Equal(T_Screen(T_Make(T_Api(), T_Keys()), "api[ cat"), "Application Programming Interface! Cat")
	T_Equal(T_Screen(T_Make(T_Api(), T_Keys()), "np[ cat"), "np! Cat")
}

Test_KeysOfTheThirdLayer()
{
	T_Equal(T_Screen(T_Make(T_Api(), T_Keys()), "a---b"), "a_b"), T_Equal(T_Screen(T_Make(T_Api(), T_Keys()), "api---b"), "Application Programming Interface_b")
	T_Equal(T_Screen(T_Make(T_Api(), T_Keys()), "a; b"), "a:b"), T_Equal(T_Screen(T_Make(T_Api(), T_Keys()), "a;; b"), "a; b")
}

Test_EndCharBeginsNextTriggerInTheSameLayer()
{
	T_Equal(T_Screen(T_Make([["Z", "api", "SI", "API"], ["*Z?", ". x", "SI", ". y"]]), "api. x"), "API. y")
}

Test_ReplacementDoesNotTriggerItsOwnLayer()
{
	T_Equal(T_Screen(T_Make([["Z", "a", "SI", "b"], ["Z", "b", "SI", "a"]]), "a. "), "b. ")
}

Test_NextWordAfterReplacement()	;as in AutoHotkey: after a replacement the recognition begins again
{
	T_Equal(T_Screen(T_Make([["*Z", "x/", "SI", "one"], ["*Z", "y/", "SI", "two"]]), "x/y/"), "onetwo")
}

Test_ExceptionsWork()
{
	T_Equal(T_Screen(T_Make(T_Api()), "np. cat"), "np. cat")
	T_Equal(T_Screen(T_Make(T_Api()), "end. cat"), "end. Cat")
}

Test_ExceptionAppliesToReplacedText()
{
	T_Equal(T_Screen(T_Make([["Z", "xx", "SI", "np"]]), "xx. cat"), "np. cat")
}

Test_ImmediateDefinition()
{
	T_Equal(T_Screen(T_Make(T_Api()), "btw/ x"), "by the way x")
}

Test_WordBoundary()
{
	T_Equal(T_Screen(T_Make(T_Api()), "rapi. "), "rapi. ")
	T_Equal(T_Screen(T_Make([["?", "api", "SI", "X"]]), "rapi "), "rX ")
}

Test_CaseConformity()
{
	local D := [["", "abc", "SI", "north-east wind"], ["C1", "abd", "SI", "low"], ["C2", "abe", "SI", "north-east wind"], ["C", "Abf", "SI", "exact"]]
	T_Equal(T_Screen(T_Make(D), "Abc "), "North-east wind "), T_Equal(T_Screen(T_Make(D), "ABC "), "NORTH-EAST WIND ")
	T_Equal(T_Screen(T_Make(D), "ABD "), "low "), T_Equal(T_Screen(T_Make(D), "Abe "), "North-East Wind ")
	T_Equal(T_Screen(T_Make(D), "abf "), "abf "), T_Equal(T_Screen(T_Make(D), "Abf "), "exact ")
}

Test_OptionO()
{
	T_Equal(T_Screen(T_Make([["O", "abc", "SI", "x"]]), "abc "), "x")
}

Test_OptionB0WithText()
{
	T_Equal(T_Screen(T_Make([["*B0", "<b>", "SI", "</b>"]]), "<b>"), "<b></b>")
}

Test_SameDefinitionIsReplaced()	;as in AutoHotkey: the same triggerstring, C and ? = the same definition, wherever it comes from
{
	local All := T_Make([["", "abc", "SI", "1"], ["", "abc", "SI", "2"]])
	T_Equal(T_Screen(All, "abc "), "2 ")
	All := T_Make([["C", "abc", "SI", "small"], ["C", "ABC", "SI", "BIG"]]), T_Equal(T_Screen(All, "abc ABC "), "small BIG ")
}

Test_FirstDefinedWins()	;two different definitions match
{
	T_Equal(T_Screen(T_Make([["?", "bc", "SI", "1"], ["", "abc", "SI", "2"]]), "abc "), "a1 ")
	T_Equal(T_Screen(T_Make([["", "abc", "SI", "2"], ["?", "bc", "SI", "1"]]), "abc "), "2 ")
}

Test_DefinitionOffAndOn()
{
	local All := T_Make(T_Api())
	All.List[1].Set("*0Z0", "btw/", "SI", "by the way", false), T_Equal(T_Screen(All, "btw/ "), "btw/ ")	;options are changed before switching off, see F_SwitchOff
	All.List[1].Set("*Z", "btw/", "SI", "by the way", true), All.Screen := "", All.Reset(), T_Equal(T_Screen(All, "btw/ "), "by the way ")
	All.List[1].Set("*Z", "unknown/", "SI", "x", false), T_Equal(All.List[1].Count(), 2)
}

Test_LayerOff()
{
	local All := T_Make(T_Api(), T_Keys())
	All.List[2].On := false, T_Equal(T_Screen(All, "api[ cat"), "Application Programming Interface! cat")
}

Test_BackspaceAndReset()
{
	local All := T_Make(T_Api())
	T_Screen(All, "apx"), All.Screen := "ap", All.Backspace(), T_Equal(T_Screen(All, "i."), "Application Programming Interface.")
	T_Screen(All, " ap"), All.Reset(), All.Screen := "", T_Equal(T_Screen(All, "i."), "i.")
}

Test_Menu()	;the text comes later, then the next layers continue
{
	local All := T_Make([["Z", "msc", "MSI", "MSc¦Master of Science"]])
	T_Equal(T_Screen(All, "x msc."), "x [menu]"), T_Equal(All.Text, "x "), T_Equal(All.IsWaiting(), 1)
	All.Screen := "x MSc.", All.MenuWritten("MSc"), T_Equal(All.IsWaiting(), 0), T_Equal(All.Text, "x MSc."), T_Equal(T_Screen(All, " cat"), "x MSc. Cat")
	All := T_Make([["*Z", "m/", "MSI", "one¦two"]]), T_Screen(All, "m/")
	All.Screen := "m/", All.MenuCancelled("m/"), T_Equal(All.Text, "m/"), T_Equal(T_Screen(All, "x"), "m/x")
}

Test_TextIsForgottenAfterMoveOfCursor()
{
	local All := T_Make([["*Z", "tag/", "SI", "<b></b>{left 4}"], ["", "b", "SI", "wrong"]])
	T_Screen(All, "tag/"), T_Equal(All.Text, "")
}

Test_Emoji()	;RegExMatch of AutoHotkey never ends, if it begins inside of an emoji
{
	local All := T_Make([["Z*", "facepalm/", "SI", "🤦"], ["", "x", "SI", "y"]])
	T_Equal(T_Screen(All, "facepalm/. cat"), "🤦. Cat"), T_Equal(T_Layer.CharCount("a🤦b"), 3)
	All := T_Make([["Z*", "facepalm/", "SI", "🤦"]]), T_Screen(All, "facepalm/"), All.Backspace(), T_Equal(All.Text, "")
}

Test_S1FeedsOnlyTheLastCharacter()
{
	T_Equal(T_Screen(T_Make([["*Z", "d/", "S1", "end."]]), "d/ cat"), "end. Cat")
	T_Equal(T_Screen(T_Make([["Z", "d", "S2", "tj."]]), "d cat"), "tj. cat")	;the last character of the replaced text completes the exception "tj."
}

Test_LongTextStaysShort()
{
	local All := T_Make(T_Api())
	loop 100
		T_Screen(All, "lorem ")
	T_Equal(StrLen(All.Text) <= T_Layers.MaxText, 1), T_Equal(SubStr(T_Screen(All, "btw/"), -10), "by the way")
}

Test_EndCharsCanBeChanged()
{
	local All := T_Make([["", "abc", "SI", "x"]])
	All.EndChars := " ", T_Equal(T_Screen(All, "abc.abc "), "abc.x ")
}

Test_TabOrEnterMayEndTriggerstring()	;only then these keys are held back
{
	local L := T_Make([["*Z", "im`t", "SI", "I'm"], ["*Z", "osi`n", "SI", "model"], ["Z", "rgb", "SI", "RGB"], ["B0*", "ex26`t", "SI", "text"], ["*B0", "qq`t", "SI", ""]]), P
	for P in [["im", 1], ["i", 0], ["aim", 0], ["osi", 1], ["rgb", 1], ["rg", 0], ["rgb ", 0], ["ex26", 0], ["qq", 0], ["", 0]]
		L.Reset(), T_Screen(L, P[1]), T_Equal(L.IsKeyNeeded(), P[2], "[" P[1] "]")
	L.Reset(), T_Screen(L, "imx"), T_Equal(L.IsKeyNeeded(), 0), L.Backspace(), T_Equal(L.IsKeyNeeded(), 1, "after Backspace"), L.List[1].On := false, T_Equal(L.IsKeyNeeded(), 0, "layer is off")
}

Test_SameTriggerstringInTwoLibraries()	;request 43: LaTeX in a LaTeX editor, Unicode everywhere else
{
	local All := T_Make(), L := All.List[1], With := (Names*) => (L.Skip := Map(), T_ForEach(Names, (Name) => L.Skip[Name] := true), All.Screen := "", All.Reset(), T_Screen(All, "alpha/ "))
	L.Set("*", "alpha/", "SI", "α", true, "mathematical"), L.Set("*", "alpha/", "SR", "\alpha", true, "latex"), L.Set("*", "beta/", "SI", "β", true, "mathematical")
	T_Equal(With(), "\alpha ", "the last one, as in AutoHotkey"), T_Equal(With("latex"), "α "), T_Equal(With("mathematical"), "\alpha "), T_Equal(With("latex", "mathematical"), "alpha/ "), T_Equal(With("other"), "\alpha "), T_Equal(L.Count(), 2)
	L.Set("*", "alpha/", "SR", "\alpha", false, "latex"), T_Equal(With(), "α ", "the other library stays when one of them is switched off"), L.Set("*", "alpha/", "SI", "α", false, "mathematical"), T_Equal(With(), "alpha/ "), T_Equal(L.Count(), 1)
}
T_ForEach(List, Fn)
{
	local Item
	for Item in List
		Fn(Item)
}

Test_SkippedLibraryDoesNotHideAnotherDefinition()	;with other options
{
	local All := T_Make(), L := All.List[1]
	L.Set("*", "ab", "SI", "1", true, "one"), L.Set("", "xab", "SI", "2", true, "two"), T_Equal(T_Screen(All, "ab"), "1"), L.Skip := Map("one", true), All.Screen := "", All.Reset(), T_Equal(T_Screen(All, "ab xab "), "ab 2 ")
}
