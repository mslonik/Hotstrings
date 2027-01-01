#Requires AutoHotkey v2.0
#Include TestCommon.ahk
#Include ..\lib\ExcludedPrograms.ahk
/*
	Purpose:	Rules for chosen programs. Cases from the requests on GitHub: 44 (games: nothing should be replaced), 43 (LaTeX symbols only in a LaTeX editor, Unicode symbols everywhere else).
*/
global R := T_ExcludedPrograms, T_File := A_Temp "\hotstrings_test_excluded_" ProcessExist() ".ini"
OnExit((*) => FileExist(T_File) ? FileDelete(T_File) : 0)
T_RunAll()

T_Result(Rules, Exe, Title := "")	;"all" and names of skipped libraries
{
	local M := T_ExcludedPrograms(Rules).Match(Exe, Title), Library, Text := M.IsAll ? "all" : ""
	for Library in M.Skip
		Text .= (Text = "" ? "" : " ") Library
	return Text
}

Test_NoRules() => T_Equal(T_Result([], "notepad.exe", "x"), "")

Test_Game()
{
	local Rules := [R.Rule("Game.exe")]
	T_Equal(T_Result(Rules, "game.exe", "My game"), "all", "size of letters does not matter"), T_Equal(T_Result(Rules, "notepad.exe"), ""), T_Equal(T_Result(Rules, "mygame.exe"), ""), Rules[1].On := false, T_Equal(T_Result(Rules, "game.exe"), "", "switched off")
}

Test_TitleOfAWebPage()
{
	local Rules := [R.Rule("chrome.exe", "My Bank")]
	T_Equal(T_Result(Rules, "chrome.exe", "Account - my bank - Google Chrome"), "all"), T_Equal(T_Result(Rules, "chrome.exe", "News - Google Chrome"), ""), T_Equal(T_Result(Rules, "firefox.exe", "My Bank"), "")
	T_Equal(T_ExcludedPrograms(Rules).IsTitleNeeded("Chrome.exe"), true), T_Equal(T_ExcludedPrograms(Rules).IsTitleNeeded("notepad.exe"), false)
}

Test_LibrariesDoNotWorkThere()
{
	local Rules := [R.Rule("texstudio.exe", , "Not", ["Mathematical", "PhysicsHotstrings"])]
	T_Equal(T_Result(Rules, "texstudio.exe"), "mathematical physicshotstrings"), T_Equal(T_Result(Rules, "winword.exe"), "")
}

Test_LibraryWorksOnlyThere()
{
	local Rules := [R.Rule("texstudio.exe", , "Only", ["LaTeX"]), R.Rule("code.exe", ".tex", "Only", ["latex"])]
	T_Equal(T_Result(Rules, "texstudio.exe"), ""), T_Equal(T_Result(Rules, "code.exe", "thesis.tex - Code"), "", "the second program"), T_Equal(T_Result(Rules, "code.exe", "main.py - Code"), "latex"), T_Equal(T_Result(Rules, "winword.exe"), "latex"), T_Equal(T_Result(Rules, ""), "latex", "unknown program")
	Rules[2].On := false, T_Equal(T_Result(Rules, "code.exe", "thesis.tex - Code"), "latex"), Rules[1].On := false, T_Equal(T_Result(Rules, "winword.exe"), "", "no rule any more")
}

Test_LatexAndUnicode()	;request 43: one of both libraries, depending on the program
{
	local Rules := [R.Rule("texstudio.exe", , "Only", ["LaTeX"]), R.Rule("texstudio.exe", , "Not", ["Mathematical"])]
	T_Equal(T_Result(Rules, "texstudio.exe"), "mathematical"), T_Equal(T_Result(Rules, "winword.exe"), "latex"), T_Equal(T_ExcludedPrograms(Rules).HasLibraries(), true), T_Equal(T_ExcludedPrograms([R.Rule("x.exe")]).HasLibraries(), false)
}

Test_NotIsStrongerThanOnly()
{
	T_Equal(T_Result([R.Rule("a.exe", , "Only", ["X"]), R.Rule("a.exe", "secret", "Not", ["X"])], "a.exe", "secret file"), "x")
}

Test_CorrectRule()
{
	local Name
	for Name in ["", "notepad", "C:\x\notepad.exe", "a*.exe", ".exe"]
		T_Equal(R.Problem(R.Rule(Name)), "Program", Name)
	T_Equal(R.Problem(R.Rule("my program.exe")), ""), T_Equal(R.Problem(R.Rule("a.exe", , "Not", [])), "Libraries"), T_Equal(R.Problem(R.Rule("a.exe", , "Only", ["X"])), "")
}

Test_AnyEncodingOfTheFile()	;configuration files of ShiftFunctions are UTF-8 without BOM, where Windows would write Polish letters in another encoding
{
	local Rules := [R.Rule("żółw.exe", "Mój Bank 🐘 — x", "Only", ["Zażółć"])], Encoding
	for Encoding in ["UTF-8-RAW", "UTF-8", "UTF-16", "CP1250"]
	{
		FileAppend("; ąć`r`n[Other]`r`nx=1`r`n", T_File, Encoding), R.Save(Rules, T_File, "ExcludedPrograms"), T_Equal(R.Text(R.Load(T_File, "ExcludedPrograms")), R.Text(Rules), Encoding), T_Equal(InStr(FileRead(T_File, Encoding = "UTF-8-RAW" ? "UTF-8" : Encoding), "; ąć") > 0, 1, "the rest of the file, " Encoding), FileDelete(T_File)
	}
}

Test_CopyInShiftFunctionsIsTheSame()
{
	local Path := A_ScriptDir "\..\..\..\ShiftFunctions\ExcludedPrograms.ahk", Source := StrReplace(FileRead(A_ScriptDir "\..\lib\ExcludedPrograms.ahk", "UTF-8"), "`r")
	T_Equal(FileExist(Path) ? StrReplace(FileRead(Path, "UTF-8"), "`r") == Source : 1, 1, Path), T_Out("      compared copies: " (FileExist(Path) ? 1 : 0))
}

Test_OldFile()	;rules saved by version 4.2.0
{
	FileAppend("[X]`r`nOn1=1`r`nProgram1=chrome.exe`r`nTitle1=`"Mój Bank {U} {U+12`"`r`nKind1=All`r`nLibraries1=`r`n", T_File, "UTF-16"), T_Equal(R.Load(T_File, "X")[1].Title, "Mój Bank {U} {U+12"), FileDelete(T_File)
}

Test_SaveAndLoad()
{
	local Rules := [R.Rule("game.exe"), R.Rule("chrome.exe", ' "Mój Bank" | ‖ ', "All", [], false), R.Rule("texstudio.exe", , "Only", ["LaTeX", "Zażółć gęślą"])], Again
	FileAppend("[Other]`r`nx=1`r`n", T_File, "UTF-16"), R.Save(Rules, T_File, "ExcludedPrograms"), Again := R.Load(T_File, "ExcludedPrograms")
	T_Equal(R.Text(Again), R.Text(Rules)), T_Equal(R.Same(Again, Rules), 1), T_Equal(IniRead(T_File, "Other", "x"), 1), Rules.RemoveAt(1, 2), R.Save(Rules, T_File, "ExcludedPrograms"), T_Equal(R.Load(T_File, "ExcludedPrograms").Length, 1, "deleted rules"), R.Save([], T_File, "ExcludedPrograms"), T_Equal(R.Load(T_File, "ExcludedPrograms").Length, 0)
}
