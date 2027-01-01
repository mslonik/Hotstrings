/*
	Purpose:	Rules for chosen programs: everything is paused there, or single libraries do not work there, or they work only there. Design: docs\ExcludedPrograms.md.
	Notes:	T_ExcludedPrograms: pure logic, so it can be tested alone. T_ActiveWindow: what the user works with now. The pause and windows: src\Excluded.ahk. Save this file as UTF-8 with BOM.
			This file belongs to Hotstrings (folder v2\lib). ShiftFunctions uses a copy of it, only with the kind All.
			Rule: {On, Exe, Title, Kind, Libraries}. Exe: name of the .exe file. Title: a part of the title of the window, "" = any. Kind: All, Not (libraries do not work there), Only (they work only there).
*/
#Requires AutoHotkey v2.0

class T_ExcludedPrograms
{
	static Keys := ["On", "Program", "Title", "Kind", "Libraries"]	;in Config.ini with the number of the rule, e.g. Program1=game.exe. Libraries are separated with "|", which cannot be a part of a file name

	__New(Rules := [])
	{
		this.Rules := Rules
	}

	static Rule(Exe, Title := "", Kind := "All", Libraries := [], On := true) => {On: On, Exe: Exe, Title: Title, Kind: Kind, Libraries: Libraries}

	static Hits(Rule, Exe, Title) => StrCompare(Rule.Exe, Exe) = 0 and (Rule.Title = "" or InStr(Title, Rule.Title))

	Match(Exe, Title)	;what applies to this window: {IsAll: everything is paused, Skip: libraries which do not work (small letters, without .csv)}
	{
		local Rule := "", Library := "", IsAll := false, Skip := Map(), Allowed := Map(), Hit := 0
		for Rule in this.Rules
		{
			if (!Rule.On)
				continue
			Hit := T_ExcludedPrograms.Hits(Rule, Exe, Title)
			if (Rule.Kind = "All")
				IsAll := IsAll or Hit
			else
				for Library in Rule.Libraries
				{
					Library := StrLower(Library)
					if (Rule.Kind = "Not" and Hit)
						Skip[Library] := true
					else if (Rule.Kind = "Only" and (Hit or !Allowed.Has(Library)))	;there may be several programs for one library
						Allowed[Library] := Hit or Allowed.Has(Library) and Allowed[Library]
				}
		}
		for Library, Hit in Allowed
			if (!Hit)
				Skip[Library] := true
		return {IsAll: IsAll ? true : false, Skip: Skip}
	}

	IsTitleNeeded(Exe)	;the title may change without a change of the window, e.g. another page in a web browser
	{
		local Rule := ""
		for Rule in this.Rules
			if (Rule.On and Rule.Title != "" and StrCompare(Rule.Exe, Exe) = 0)
				return true
		return false
	}

	HasLibraries()
	{
		local Rule := ""
		for Rule in this.Rules
			if (Rule.On and Rule.Kind != "All")
				return true
		return false
	}

	static Problem(Rule)	;"" or the reason why a rule cannot be used: Program, Libraries
	{
		if (!RegExMatch(Rule.Exe, 'i)^[^\\/:*?"<>|]+\.exe$'))
			return "Program"
		return Rule.Kind != "All" and !Rule.Libraries.Length ? "Libraries" : ""
	}

	static Same(A, B) => T_ExcludedPrograms.Text(A) == T_ExcludedPrograms.Text(B)	;two lists of rules

	static Text(Rules)
	{
		local Rule := "", Out := "", Library := ""
		for Rule in Rules
		{
			Out .= (Rule.On ? 1 : 0) "`t" Rule.Exe "`t" Rule.Title "`t" Rule.Kind "`t"
			for Library in Rule.Libraries
				Out .= Library "|"
			Out .= "`n"
		}
		return Out
	}

	static Load(File, Section)
	{
		local Rules := [], n := 1, Exe := "", Libraries := [], Kind := ""
		while ((Exe := this.Decode(IniRead(File, Section, "Program" n, ""))) != "")
		{
			Libraries := []
			loop parse, this.Decode(IniRead(File, Section, "Libraries" n, "")), "|"
				if (A_LoopField != "")
					Libraries.Push(A_LoopField)
			Kind := IniRead(File, Section, "Kind" n, "All")
			Rules.Push(T_ExcludedPrograms.Rule(Exe, this.Decode(IniRead(File, Section, "Title" n, "")), Kind = "Not" or Kind = "Only" ? Kind : "All", Libraries, IniRead(File, Section, "On" n, "1") = "1")), n++
		}
		return Rules
	}

	static Encode(Text)	;"ą" -> "{U+0105}": then it does not matter in which encoding the file is saved
	{
		local Out := "", Char := ""
		loop parse, Text
			Out .= Ord(A_LoopField) > 126 ? Format("{{}U+{:04X}{}}", Ord(A_LoopField)) : A_LoopField
		return Out
	}

	static Decode(Text)	;text without codes, e.g. from an older version, does not change
	{
		local M := "", Pos := 1
		while (Pos := RegExMatch(Text, "i)\{U\+([0-9A-F]{4,6})\}", &M, Pos))
			Text := SubStr(Text, 1, Pos - 1) Chr("0x" M[1]) SubStr(Text, Pos + M.Len[0]), Pos += StrLen(Chr("0x" M[1]))
		return Text
	}

	static Save(Rules, File, Section)
	{
		local n := 0, Rule := "", Library := "", Names := ""
		try IniDelete(File, Section)
		for n, Rule in Rules
		{
			Names := ""
			for Library in Rule.Libraries
				Names .= (Names = "" ? "" : "|") Library
			IniWrite(Rule.On ? 1 : 0, File, Section, "On" n), IniWrite(this.Encode(Rule.Exe), File, Section, "Program" n), IniWrite('"' this.Encode(Rule.Title) '"', File, Section, "Title" n), IniWrite(Rule.Kind, File, Section, "Kind" n), IniWrite(this.Encode(Names), File, Section, "Libraries" n)	;quotation marks keep spaces at the ends
		}
	}
}

class T_ActiveWindow	;replaced in tests
{
	static Hwnd() => DllCall("GetForegroundWindow", "Ptr")
	static Title(Hwnd) => this.Safe(() => WinGetTitle(Hwnd), "")
	static IsOwn(Hwnd) => this.Safe(() => WinGetPID(Hwnd), 0) = DllCall("GetCurrentProcessId")

	static Process(Hwnd) => this.Safe(() => WinGetProcessName(Hwnd), "")	;a method: an arrow function does not see a variable of the loop "for"

	static Safe(Fn, OnFail)	;the window may be closed in the meantime
	{
		try
			return Fn()
		return OnFail
	}

	static Exe(Hwnd)
	{
		local Exe := this.Process(Hwnd), Child := 0, Name := ""
		if (Exe = "ApplicationFrameHost.exe")	;common frame of programs from Microsoft Store: the real program is inside
			for Child in this.Safe(() => WinGetControlsHwnd(Hwnd), [])
				if ((Name := this.Process(Child)) != "" and Name != Exe)
					return Name
		return Exe
	}

	static Programs()	;which have a window now
	{
		local Hwnd := 0, Exe := "", Names := Map(), List := []
		for Hwnd in WinGetList()
			if (this.Title(Hwnd) != "") and ((Exe := this.Exe(Hwnd)) != "") and (!this.IsOwn(Hwnd))
				Names[StrLower(Exe)] := Exe
		for , Exe in Names
			List.Push(Exe)
		return List
	}
}
