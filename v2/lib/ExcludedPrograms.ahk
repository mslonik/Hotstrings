/*
	Purpose:	Rules for chosen programs: everything is paused there, or single libraries do not work there, or they work only there. Design: docs\ExcludedPrograms.md.
	Notes:	Pure logic, without windows, so it can be tested alone. The active window and the pause: src\Excluded.ahk. Save this file as UTF-8 with BOM.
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
		while ((Exe := IniRead(File, Section, "Program" n, "")) != "")
		{
			Libraries := []
			loop parse, IniRead(File, Section, "Libraries" n, ""), "|"
				if (A_LoopField != "")
					Libraries.Push(A_LoopField)
			Kind := IniRead(File, Section, "Kind" n, "All")
			Rules.Push(T_ExcludedPrograms.Rule(Exe, IniRead(File, Section, "Title" n, ""), Kind = "Not" or Kind = "Only" ? Kind : "All", Libraries, IniRead(File, Section, "On" n, "1") = "1")), n++
		}
		return Rules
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
			IniWrite(Rule.On ? 1 : 0, File, Section, "On" n), IniWrite(Rule.Exe, File, Section, "Program" n), IniWrite('"' Rule.Title '"', File, Section, "Title" n), IniWrite(Rule.Kind, File, Section, "Kind" n), IniWrite(Names, File, Section, "Libraries" n)	;quotation marks keep spaces at the ends
		}
	}
}
