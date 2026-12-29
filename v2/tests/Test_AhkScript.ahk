#Requires AutoHotkey v2.0
#Include TestCommon.ahk
#Include ..\lib\SQLite.ahk
#Include ..\lib\HotstringStore.ahk
#Include ..\lib\AhkScript.ahk
T_RunAll()

T_Item(Options, Trigger, Text, Fun := "SI", Comment := "", Enabled := true) => {Options: Options, Trigger: Trigger, Function: Fun, Enabled: Enabled, Hotstring: Text, Comment: Comment}

T_Static(Item) => RTrim(T_AhkScript.ExportItem(Item, false), "`r`n")
T_Dynamic(Item) => RTrim(T_AhkScript.ExportItem(Item, true), "`r`n")

T_Import(Lines*)	;definitions in format of .csv, separated with |
{
	local Text := "", Line, Out := "", R, D := T_AhkScript.Import((for_(Lines)))
	for R in D.Rows
		Out .= (A_Index > 1 ? "|" : "") R[1] "‖" R[2] "‖" R[3] "‖" R[4] "‖" R[5] "‖" R[6]
	return Out (D.Skipped.Length ? "|skipped " D.Skipped.Length : "")
	for_(L)
	{
		for Line in L
			Text .= Line "`r`n"
		return Text
	}
}

T_Run(Script)	;AutoHotkey 2 loads and runs the script, hotstrings are suspended; returns "loaded" or its complaint
{
	static No := 0
	local F := A_Temp "\hotstrings_export_" DllCall("GetCurrentProcessId") "_" (++No) ".ahk", Log := F ".txt", Ending, Out := ""
	Ending := "FileAppend(`"loaded`", `"" Log "`", `"UTF-8`"), ExitApp(0)`r`n"
	FileAppend("#NoTrayIcon`r`nSuspend(true)`r`nOnError((e, *) => (FileAppend(e.Message `" `" e.Extra, `"" Log "`", `"UTF-8`"), ExitApp(3)))`r`n" Script "`r`n" Ending, F, "UTF-8")
	try
	{
		RunWait(A_ComSpec " /c `"`"" A_AhkPath "`" /ErrorStdOut=utf-8 `"" F "`" >`"" Log ".err`" 2>&1`"", , "Hide")
		Out := FileExist(Log) ? FileRead(Log, "UTF-8") : ""
		if (Out != "loaded")
			Out .= " " FileRead(Log ".err", "UTF-8")
	}
	finally
		try FileDelete(F "*")
	return Out
}

Test_HeaderIsForV2()
{
	local Text := T_AhkScript.Export([T_Item("*Z", "btw/", "by the way")], false)
	T_Equal(InStr(Text, "#Requires AutoHotkey v2.0") > 0, 1), T_Equal(InStr(Text, "#NoEnv"), 0), T_Equal(InStr(Text, "`r`n:*Z:btw/::by the way`r`n") > 0, 1)
}

Test_StaticSyntax()
{
	T_Equal(T_Static(T_Item("*Z", "btw/", "by the way", , "note")), ":*Z:btw/::by the way	`;note")
	T_Equal(T_Static(T_Item("*", "ex20 `;", "semicolon `; as text")), ":*:ex20 ``;::semicolon ``; as text")
	T_Equal(T_Static(T_Item("*", "a::", "b::c")), ":*:a``:``:::b::c")
	T_Equal(T_Static(T_Item("*", "ex21``", "back-tick `` here")), ":*:ex21````::back-tick ```` here")
	T_Equal(T_Static(T_Item("*", "t``t", "a``nb")), ":*:t``t::a``nb")
	T_Equal(T_Static(T_Item("*", "x", "  two  ``")), ":*:x::``s``stwo``s``s")
	T_Equal(T_Static(T_Item("*", "x", "blanks are cut   ")), ":*:x::blanks are cut")
	T_Equal(T_Static(T_Item("*", "x", "tab stays: ``t")), ":*:x::tab stays: ``t"), T_Equal(T_Import(":*:x::tab stays: ``t"), "*‖x‖SI‖En‖tab stays: ``t‖")
	T_Equal(T_Static(T_Item("*C2Z", "x", "y")), ":*Z:x::y"), T_Equal(T_Static(T_Item(Chr(0x200D) "*C1?Z", "x", "y")), ":*C1?Z:x::y")
	T_Equal(T_Static(T_Item("Z", "x", "{b}", "SR")), ":ZR:x::{b}"), T_Equal(T_Static(T_Item("", "x", "y", "SE")), ":SE:x::y")
	T_Equal(T_Static(T_Item("Z", "x", "y", , , false)), "; :Z:x::y")
}

Test_FunctionInsteadOfText()	;what static hotstrings cannot do
{
	T_Equal(T_Static(T_Item("ZB0?", ".ahk", "", , "only for extensions")), ":ZB0?:.ahk::{	`;only for extensions`r`n}")
	T_Equal(T_Static(T_Item("Z", "nothing", "")), ":Z:nothing::{`r`n	Send(`"{Raw}`" A_EndChar)`r`n}")
	T_Equal(T_Static(T_Item("*", "np/", "C:\a b.exe", "R")), ":*:np/::{`r`n	Run(`"C:\a b.exe`")`r`n}")
	T_Equal(T_Static(T_Item("*", "d/", "A_YYYY-A_MM `"x`"")), ":*:d/::{`r`n	Send(A_YYYY `"-`" A_MM `" ```"x```"`")`r`n}")
	T_Equal(T_Static(T_Item("B0", "x", "", , , false)), "; :B0:x::{`r`n; }")
	T_Equal(T_Dynamic(T_Item("ZB0?", ".ahk", "")), "Hotstring(`":ZB0?:.ahk`", (*) => 0)")
	T_Equal(T_Dynamic(T_Item("*", "np/", "C:\a.exe", "R")), "Hotstring(`":*:np/`", (*) => Run(`"C:\a.exe`"))")
	T_Equal(T_Dynamic(T_Item("Z", "d", "A_DD")), "Hotstring(`":Z:d`", (*) => (Send(A_DD), Send(`"{Raw}`" A_EndChar)))")
}

Test_DynamicSyntax()
{
	T_Equal(T_Dynamic(T_Item("*Z", "btw/", "by `"the`" way `;", , "note")), "Hotstring(`":*Z:btw/`", `"by ```"the```" way ``;`")	`;note")
	T_Equal(T_Dynamic(T_Item("*", "a:", "b", , , false)), "; Hotstring(`":*:a:`", `"b`")")
}

Test_MenuHasOneActivePosition()
{
	T_Equal(StrReplace(T_AhkScript.ExportItem(T_Item("*Z", "m/", "one {+}¦two¦A_DD", "MSI", "c"), false, "menu"), "`r`n", "|"), ":*Z:m/::one {+}	`;c `;menu|; :*Z:m/::two|; :*Z:m/::{|; 	Send(A_DD)|; }|")
}

Test_ImportStatic()
{
	T_Equal(T_Import(":*Z:btw/::by the way  `;note", "::a::b;c", "; :*:no::x", "/*", ":*:no::x", "*/", ":*:x/::see https://a.b/c: ok"), "*Z‖btw/‖SI‖En‖by the way‖note|‖a‖SI‖En‖b;c‖|*‖x/‖SI‖En‖see https://a.b/c: ok‖")
	T_Equal(T_Import(":*:ex20 ``;::a ``; b", ":*:q``:``:::x", ":*:ex21````::t``n````"), "*‖ex20 `;‖SI‖En‖a `; b‖|*‖q::‖SI‖En‖x‖|*‖ex21``‖SI‖En‖t``n``‖")
	T_Equal(T_Import(":*:s::``s``stwo``s``s"), "*‖s‖SI‖En‖  two  ``‖")
}

Test_ImportOptions()
{
	T_Equal(T_Import(":*C1 K-1 SE Z:a::b", ":R:c::d", ":T O:e::f", ":SI*0:g::h", ":X:i::MsgBox(1)", ":*:x::"), "*C1Z‖a‖SE‖En‖b‖|‖c‖SR‖En‖d‖|O‖e‖SR‖En‖f‖|‖g‖SI‖En‖h‖|*‖x‖SI‖En‖‖|skipped 1")
}

Test_ImportFunctions()
{
	T_Equal(T_Import(":B0:.ahk::{	`;ext", "}", ":*:np/::{", "	Run(`"a.exe`")", "}", ":*:d/::{", "	Send(`"x `" A_DD `".`")", "}", ":*:f/::{", "	MsgBox(1)", "	if (x) {", "	}", "}"), "B0‖.ahk‖SI‖En‖‖ext|*‖np/‖R‖En‖a.exe‖|*‖d/‖SI‖En‖x A_DD.‖|skipped 1")
	T_Equal(T_Import(":B0:Alice::", ":B0:Bob::	`;comment", "return", ":*:run/::", "Run, x.exe", "return"), "B0‖Alice‖SI‖En‖‖|B0‖Bob‖SI‖En‖‖comment|skipped 1")
	T_Equal(T_Import(":*:many/::", "(", "first", "  second", ")"), "*‖many/‖SI‖En‖first``n  second‖")
}

Test_ImportDynamic()
{
	T_Equal(T_Import("Hotstring(`":*Z:btw/`", `"by ```"the```" way ``;`")	`;note", "Hotstring(`":*:v1`", `"say `"`"hi`"`"`", Off)", "Hotstring(`":B0:e`", (*) => 0)", "Hotstring(`":*:r`", (*) => Run(`"a.exe`"))", "Hotstring(`":*:f`", MyFunction)", "Hotstring(`"Reset`")")
		, "*Z‖btw/‖SI‖En‖by `"the`" way `;‖note|*‖v1‖SI‖Dis‖say `"hi`"‖|B0‖e‖SI‖En‖‖|*‖r‖R‖En‖a.exe‖|skipped 1")
}

Test_AutoHotkeyAcceptsDifficultTexts()
{
	local Items := [T_Item("*", "ex20 `;", "a `; b"), T_Item("*", "a::", "b::c"), T_Item("*", "ex21``", "x ``"), T_Item("*Z", "q`"q", "say `"hi`" % %x% {{} {}}"), T_Item("*", "x", "  blanks  ``"), T_Item("ZB0?", ".ahk", ""), T_Item("ZB0?", ".ahk", "")
		, T_Item("*C2Z", "c2", "x"), T_Item("*", "d/", "A_YYYY `"x`" `; y"), T_Item("*", "br", "{"), T_Item("*", "br2", "({x"), T_Item("*", "nl``t", "a``n``r``b``v``a``fb"), T_Item("*", "np/", "C:\`"a`" b.exe", "R"), T_Item("*Z", "m/", "one¦two `;¦{", "MSI", "comment { `; x"), T_Item("Z", "n", "", , "x", false)]
	T_Equal(T_Run(T_AhkScript.Export(Items, false, "menu note")), "loaded", "static"), T_Equal(T_Run(T_AhkScript.Export(Items, true, "menu note")), "loaded", "dynamic")
}

Test_AllLibraries()	;each library: AutoHotkey 2 loads both kinds of export, import gives the same definitions
{
	local Items, P, R, All := "", Dynamic := "", Count := 0, Back, i, D, Kind, Script, Wrong := "", Libraries := 0
	if (!A_Args.Length or !DirExist(A_Args[1]))
		return T_Out("      no libraries, omitted")
	loop files, A_Args[1] "\*.csv"
	{
		P := T_HotstringStore.ParseCsv(T_HotstringStore.ReadUtf8(A_LoopFileFullPath)), Items := [], Libraries++
		for R in P.Rows
			Items.Push(T_Item(R[1], R[2], R[5], R[3], R[6], true))	;disabled ones are checked as well
		for Kind in [false, true]
		{
			Script := T_AhkScript.Export(Items, Kind), Back := T_AhkScript.Import(Script)
			if (Back.Skipped.Length or Back.Rows.Length != Items.Length)
				throw Error(A_LoopFileName " " Kind ": " Back.Rows.Length " of " Items.Length ", skipped " Back.Skipped.Length (Back.Skipped.Length ? " " Back.Skipped[1].Text : ""), -1)
			for i, D in Back.Rows
				T_Equal(T_Meaning(D[1], D[2], D[3], D[5]), T_Meaning(Items[i].Options, Items[i].Trigger, Items[i].Function, Items[i].Hotstring), A_LoopFileName " " i), Count++
			if (Kind)
				Dynamic .= SubStr(Script, InStr(Script, "`r`n`r`n"))
			else
				All .= SubStr(Script, InStr(Script, "`r`n`r`n"))
		}
	}
	T_Equal(T_Run(T_AhkScript.Header All), "loaded", "static"), T_Equal(T_Run(T_AhkScript.Header Dynamic), "loaded", "dynamic")
	T_Out("      " Libraries " libraries, " Count " definitions compared")
}

T_Meaning(Options, Trigger, Fun, Text)	;what the user gets; functions and options which do not exist in AutoHotkey are replaced
{
	local Char, Out := "", IsMenu := Fun = "MSI" or Fun = "MCL"
	Options := T_AhkScript.CleanOptions(Options)
	for Char in ["*", "?", "B0", "O", "Z", "C1"]
		Out .= InStr(Options, Char) ? Char : ""
	Out .= InStr(StrReplace(Options, "C1"), "C") ? "C" : ""
	Fun := Fun = "R" or Fun = "SR" or Fun = "SE" or Fun = "SP" ? Fun : "SI"
	return Out "‖" T_AhkScript.ToReal(Trigger) "‖" Fun "‖" (IsMenu ? T_AhkScript.ToReal(StrSplit(Text, "¦")[1]) : T_AhkScript.ToOutput(Text))
}
