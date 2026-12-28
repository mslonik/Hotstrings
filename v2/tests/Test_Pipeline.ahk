#Requires AutoHotkey v2.0
#Include TestCommon.ahk
#Include ..\lib\Pipeline.ahk
T_RunAll()

;Layers as in the current set-up: Hotstrings3 (keys) -> Hotstrings (text) -> Hotstrings2 (first capital)
T_Pipe(Text := "", Keys := "")
{
	local Third := T_Layer(), First := T_Layer(), Second := T_Layer(), D, c
	for D in (Keys is Array ? Keys : [])
		Third.Add(D*)
	for D in (Text is Array ? Text : [])
		First.Add(D*)
	for D in ["np.", "tj."]
		Second.Add("*B0Z", D, "SI", "")
	for D in [". ", "! ", "? "]
		loop 26
			c := Chr(96 + A_Index), Second.Add("Z*CB0?", D c, "S2", "{BS}{U+" Format("{:04X}", 64 + A_Index) "}")
	return T_Pipeline(Third, First, Second)
}

T_Screen(P, Text)	;simulates an editor
{
	local Screen := "", E
	loop parse, Text
		for E in P.Type(A_LoopField)
			Screen := SubStr(Screen, 1, StrLen(Screen) - E.Back) E.Text
	return Screen
}

T_Api() => [["Z", "api", "SI", "Application Programming Interface"], ["*Z", "btw/", "SI", "by the way"]]

Test_ApiDotCat()	;the case from the request
{
	T_Equal(T_Screen(T_Pipe(T_Api()), "api. cat"), "Application Programming Interface. Cat")
}

Test_OtherEndChars()
{
	T_Equal(T_Screen(T_Pipe(T_Api()), "api! cat"), "Application Programming Interface! Cat")
	T_Equal(T_Screen(T_Pipe(T_Api()), "api, cat"), "Application Programming Interface, cat")
}

Test_EndCharBeginsNextTriggerInTheSameLayer()
{
	T_Equal(T_Screen(T_Pipe([["Z", "api", "SI", "API"], ["*Z?", ". x", "SI", ". y"]]), "api. x"), "API. y")
}

Test_ReplacementDoesNotTriggerItsOwnLayer()
{
	T_Equal(T_Screen(T_Pipe([["Z", "a", "SI", "b"], ["Z", "b", "SI", "a"]]), "a. "), "b. ")
}

Test_ExceptionsWork()
{
	T_Equal(T_Screen(T_Pipe(T_Api()), "np. cat"), "np. cat")
	T_Equal(T_Screen(T_Pipe(T_Api()), "end. cat"), "end. Cat")
}

Test_ExceptionAppliesToReplacedText()
{
	T_Equal(T_Screen(T_Pipe([["Z", "xx", "SI", "np"]]), "xx. cat"), "np. cat")
}

Test_KeyLayerFeedsNextLayers()	;Hotstrings3: "[" is changed into "!", "]" into "?"
{
	local Keys := [["*?Z", "[", "S2", "{U+0021}"], ["*?Z", "]", "S2", "{U+003F}"]]
	T_Equal(T_Screen(T_Pipe(T_Api(), Keys), "yes[ cat] dog"), "yes! Cat? Dog")
	T_Equal(T_Screen(T_Pipe(T_Api(), Keys), "api[ cat"), "Application Programming Interface! Cat")
}

Test_ImmediateDefinition()
{
	T_Equal(T_Screen(T_Pipe(T_Api()), "btw/ x"), "by the way x")
}

Test_WordBoundary()
{
	T_Equal(T_Screen(T_Pipe(T_Api()), "rapi. "), "rapi. ")
	T_Equal(T_Screen(T_Pipe([["?", "api", "SI", "X"]]), "rapi "), "rX ")
}

Test_CaseConformity()
{
	local D := [["", "abc", "SI", "north-east wind"], ["C1", "abd", "SI", "low"], ["C2", "abe", "SI", "north-east wind"], ["C", "Abf", "SI", "exact"]]
	T_Equal(T_Screen(T_Pipe(D), "Abc "), "North-east wind "), T_Equal(T_Screen(T_Pipe(D), "ABC "), "NORTH-EAST WIND ")
	T_Equal(T_Screen(T_Pipe(D), "ABD "), "low "), T_Equal(T_Screen(T_Pipe(D), "Abe "), "North-East Wind ")
	T_Equal(T_Screen(T_Pipe(D), "abf "), "abf "), T_Equal(T_Screen(T_Pipe(D), "Abf "), "exact ")
}

Test_OptionO()
{
	T_Equal(T_Screen(T_Pipe([["O", "abc", "SI", "x"]]), "abc "), "x")
}

Test_FirstDefinedWins()
{
	T_Equal(T_Screen(T_Pipe([["", "abc", "SI", "1"], ["", "abc", "SI", "2"]]), "abc "), "1 ")
}

Test_BackspaceAndReset()
{
	local P := T_Pipe(T_Api()), E
	T_Screen(P, "apx"), P.Backspace(), T_Screen(P, "i"), E := P.Type(".")
	T_Equal(E.Length, 2), T_Equal(E[2].Text, "Application Programming Interface.")
	T_Screen(P, " ap"), P.Reset()
	T_Equal(T_Screen(P, "i."), "i.")
}

Test_MenuIsReturnedAsAction()
{
	local P := T_Pipe([["*Z", "m/", "MSI", "one¦two"]]), E
	T_Screen(P, "m"), E := P.Type("/")
	T_Equal(E[2].Back, 2), T_Equal(E[2].Action.Fun, "MSI"), T_Equal(E[2].Action.Hotstring, "one¦two")
}

Test_LongTextKeepsBufferShort()
{
	local P := T_Pipe(T_Api())
	loop 100
		T_Screen(P, "lorem ")
	T_Equal(StrLen(P.Layers[1].Buffer) <= T_Layer.MaxBuffer, 1)
	T_Equal(T_Screen(P, "btw/"), "by the way")
}
