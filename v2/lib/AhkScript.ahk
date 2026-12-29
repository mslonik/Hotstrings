/*
	Purpose:	Export of definitions to a script for AutoHotkey 2 and import of hotstrings from .ahk files.
	Notes:	Three forms of the same text are used here:
			library = as in .csv files: `n `r `t `b `v `a `f are special characters, any other ` is just a character, blanks at the end are kept only if ` follows them,
			real = characters which are really there,
			script = source code of AutoHotkey 2, static (:*:btw/::by the way) or in quotes (Hotstring(":*:btw/", "by the way")).
			What a static hotstring cannot do (empty text, date and time, run of an application) is exported as a function.
*/
#Requires AutoHotkey v2.0

class T_AhkScript
{
	static MenuDelimiter := "¦", Delimiter := "‖"
	static Special := [["``n", "`n"], ["``r", "`r"], ["``b", "`b"], ["``t", "`t"], ["``v", "`v"], ["``a", "`a"], ["``f", "`f"]]
	static Constants := "A_(YYYY|Year|MMMM|MMM|MM|Mon|DDDD|DDD|DD|MDay|WDay|YDay|YWeek|Hour|Min|Sec|MSec|NowUTC|Now|TickCount)"
	static Header := "; This file is result of export from the Hotstrings application (https://github.com/mslonik/Hotstrings). It requires AutoHotkey 2.`r`n"
		. "#Requires AutoHotkey v2.0`r`n"
		. "#SingleInstance Force		`; Only one instance of this script may run at a time.`r`n"
		. "#Warn					`; Enable warnings to assist with detection of common errors.`r`n"
		. "SendMode(`"Input`")			`; Recommended for new scripts due to its superior speed and reliability.`r`n"
		. "SetWorkingDir(A_ScriptDir)	`; Ensures a consistent starting directory.`r`n"

	; - - - - - - - - - - - - - - export - - - - - - - - - - - - - -
	;Items: objects with Options, Trigger, Function, Enabled, Hotstring, Comment. OnProgress(number of exported definitions) is optional.
	static Export(Items, IsDynamic, MenuNote := "", OnProgress := "")
	{
		local Out := this.Header, Item
		if (IsDynamic)
			Out .= "Persistent()`r`n"
		Out .= "`r`n"
		for Item in Items
		{
			Out .= this.ExportItem(Item, IsDynamic, MenuNote)
			if (OnProgress)
				OnProgress(A_Index)
		}
		return Out
	}

	static ExportItem(Item, IsDynamic, MenuNote := "")
	{
		local Code := "", Text, Comment := this.OneLine(Item.Comment), IsMenu := Item.Function = "MSI" or Item.Function = "MCL"
			, Options := this.CleanOptions(Item.Options) (Item.Function = "SR" ? "R" : Item.Function = "SE" or Item.Function = "SP" ? Item.Function : "")
			, Trigger := this.ToReal(Item.Trigger)
		if (IsMenu)	;only one position may be active
		{
			for Text in StrSplit(Item.Hotstring, this.MenuDelimiter)
				Code .= A_Index = 1 ? this.Definition(Options, Trigger, "SI", this.ToReal(Text), Trim(Comment (MenuNote = "" ? "" : " `;" MenuNote)), IsDynamic)
					: this.Disable(this.Definition(Options, Trigger, "SI", this.ToReal(Text), "", IsDynamic))
		}
		else
			Code := this.Definition(Options, Trigger, Item.Function, this.ToOutput(Item.Hotstring), Comment, IsDynamic)
		return Item.Enabled ? Code : this.Disable(Code)
	}

	static Definition(Options, Trigger, Fun, Text, Comment, IsDynamic)	;Trigger, Text: real
	{
		local Body := "", Raw := InStr(Options, "R") > 0, Note := Comment = "" ? "" : "	`;" Comment
			, EndChar := InStr(Options, "*") or InStr(Options, "O") or InStr(Options, "B0") ? "" : "Send(`"{Raw}`" A_EndChar)"	;function has to send it by itself; with B0 it is already on the screen
		if (Fun = "R")
			Body := "Run(" this.Quote(Text) ")", EndChar := ""
		else if (Fun = "P")
			Body := "Run(" this.Quote("mspaint.exe `"" Text "`"") ")", EndChar := ""
		else if (RegExMatch(Text, "i)" this.Constants))
			Body := "Send(" (Raw ? "`"{Raw}`" " : "") this.Expression(Text) ")"
		else if (Text = "")
			Body := ""
		else if (IsDynamic)
			return "Hotstring(" this.Quote(":" Options ":" Trigger) ", " this.Quote(Text) ")" Note "`r`n"
		else if (Text != "{")
			return ":" Options ":" this.Static(Trigger, true) "::" this.Static(Text) Note "`r`n"
		else
			Body := "Send(" this.Quote(Text) ")"

		if (IsDynamic)
			return "Hotstring(" this.Quote(":" Options ":" Trigger) ", (*) => " (Body = "" ? EndChar = "" ? "0" : EndChar : EndChar = "" ? Body : "(" Body ", " EndChar ")") ")" Note "`r`n"
		return ":" Options ":" this.Static(Trigger, true) "::{" Note "`r`n" (Body = "" ? "" : "	" Body "`r`n") (EndChar = "" ? "" : "	" EndChar "`r`n") "}`r`n"
	}

	static Disable(Code) => RegExReplace(Code, "m)^(?=.)", "; ")

	static OneLine(Text) => Trim(RegExReplace(Text, "[\r\n]+", " "))

	static CleanOptions(Options) => RegExReplace(StrReplace(Options, "C2", ""), "[^\x21-\x7E]")	;C2 exists only in Hotstrings; invisible characters are an error in AutoHotkey 2

	; - - - - - - - - - - - - - - forms of text - - - - - - - - - - - - - -
	static ToReal(Text)	;library -> real
	{
		local Pair
		for Pair in this.Special
			Text := StrReplace(Text, Pair[1], Pair[2], true)
		return Text
	}

	static ToOutput(Text)	;library -> real, as it is displayed by Hotstrings: blanks at the end are removed, unless ` follows them. Escape sequences, e.g. `t, stay
	{
		local Last := SubStr(Text, -1)
		Text := this.ToReal(Text)
		if (Last = "``" and RegExMatch(Text, "[ \t]``\z"))
			return SubStr(Text, 1, -1)
		return Last = " " or Last = "`t" ? RTrim(Text, " `t") : Text
	}

	static ToLibrary(Text)	;real -> library
	{
		local Pair
		for Pair in this.Special
			Text := StrReplace(Text, Pair[2], Pair[1], true)
		return Text
	}

	static Escape(Text)	;characters which have to be escaped in each form of script
	{
		local Pair
		Text := StrReplace(Text, "``", "````")
		for Pair in this.Special
			Text := StrReplace(Text, Pair[2], Pair[1], true)
		return StrReplace(Text, ";", "``;")	;otherwise " ;" begins a comment, also in quotes
	}

	static Quote(Text) => "`"" StrReplace(this.Escape(Text), "`"", "```"") "`""

	static Static(Text, IsTrigger := false)
	{
		local M
		Text := this.Escape(Text)
		if (IsTrigger)
			Text := StrReplace(Text, ":", "``:")
		if (RegExMatch(Text, "^ +", &M))	;blanks at both ends are otherwise omitted
			Text := StrReplace(M[0], " ", "``s") SubStr(Text, M.Len + 1)
		if (RegExMatch(Text, " +\z", &M))
			Text := SubStr(Text, 1, -M.Len) StrReplace(M[0], " ", "``s")
		return Text
	}

	static Expression(Text)	;"Today is " A_YYYY "!"
	{
		local Out := "", Pos := 1, M
		while (RegExMatch(Text, "i)" this.Constants, &M, Pos))
		{
			if (M.Pos > Pos)
				Out .= this.Quote(SubStr(Text, Pos, M.Pos - Pos)) " "
			Out .= M[0] " ", Pos := M.Pos + M.Len
		}
		return Trim(Out (Pos <= StrLen(Text) ? this.Quote(SubStr(Text, Pos)) : ""))
	}

	; - - - - - - - - - - - - - - import - - - - - - - - - - - - - -
	;Returns {Rows: as in T_HotstringStore.ParseCsv, Skipped: array of {Line, Text}}. Scripts for AutoHotkey 1.1 are read as well, if hotstrings are written in the same way.
	static Import(Source)
	{
		local Lines := StrSplit(Source, "`n", "`r"), Out := {Rows: [], Skipped: []}, i := 0, Line, D, IsComment := false
		while (++i <= Lines.Length)
		{
			Line := Trim(Lines[i])
			if (IsComment or SubStr(Line, 1, 2) = "/*")
			{
				IsComment := SubStr(Line, 1, 2) != "*/" and SubStr(Line, -2) != "*/"
				continue
			}
			if (Line = "" or SubStr(Line, 1, 1) = ";")
				continue
			D := ""
			if (RegExMatch(Line, "^:[^:]*:.+::"))
				D := this.ReadStatic(Lines, &i)
			else if (RegExMatch(Line, "i)^Hotstring\(\s*`"\s*:"))
				D := this.ReadDynamic(Line)
			else
				continue
			if (D and this.ReadOptions(D) and !InStr(D.Trigger D.Text D.Comment, this.Delimiter) and D.Trigger != "")
				Out.Rows.Push([D.Options, this.ToLibrary(D.Trigger), D.Fun, D.Enabled ? "En" : "Dis", this.ToLibrary(D.Text) (SubStr(D.Text, -1) = " " and D.Fun != "R" ? "``" : ""), D.Comment, 0])
			else
				Out.Skipped.Push({Line: i, Text: Line})
		}
		return Out
	}

	static ReadStatic(Lines, &i)	;"" if it is a function which cannot be a definition
	{
		local Line := LTrim(Lines[i]), M, Cut, D, j, Body
		RegExMatch(Line, "^:([^:]*):(.*)$", &M)
		if (!(Cut := this.FindEnd(M[2])))
			return ""
		D := {Options: M[1], Trigger: this.Unescape(SubStr(M[2], 1, Cut - 1)), Text: "", Comment: "", Fun: "SI", Enabled: true}
		Line := this.CutComment(SubStr(M[2], Cut + 2), &Comment := ""), D.Comment := Comment
		if (Trim(Line, " `t") = "{")
		{
			Body := []
			while (++i <= Lines.Length and Trim(Lines[i], " `t") != "}")
				if (Trim(Lines[i], " `t") != "")
					Body.Push(Trim(this.CutComment(Lines[i], &Comment := ""), " `t"))
			return this.ReadBody(D, Body) ? D : ""
		}
		D.Text := this.Unescape(this.TrimBlanks(Line))
		if (D.Text != "")
			return D
		j := i	;AutoHotkey 1.1: definition without text is a label, code follows until "return"
		while (++j <= Lines.Length)
		{
			Line := Trim(Lines[j], " `t")
			if (Line = "" or SubStr(Line, 1, 1) = ";" or RegExMatch(Line, "^:[^:]*:.+::\s*(;.*)?$"))	;several labels one after another
				continue
			if (Line = "(")
				return this.ReadSection(D, Lines, &i, j)
			return RegExMatch(Line, "i)^(return\b|:[^:]*:.+::)") ? D : ""
		}
		return D
	}

	static ReadSection(D, Lines, &i, j)	;text in many lines: ( ... )
	{
		local Text := "", n := 0
		while (++j <= Lines.Length and SubStr(LTrim(Lines[j]), 1, 1) != ")")
			Text .= (++n > 1 ? "`n" : "") RTrim(Lines[j], " `t")
		i := j, D.Text := this.Unescape(Text)
		return D
	}

	static ReadBody(D, Body)	;Run("..."), Send("Today is " A_YYYY); true if it is known
	{
		local M, Text := ""
		if (Body.Length and Body[Body.Length] = "Send(`"{Raw}`" A_EndChar)")
			Body.Pop()
		if (!Body.Length)
			return true
		if (Body.Length > 1 or !RegExMatch(Body[1], "i)^(Run|Send|SendInput|SendText)\((.*)\)$", &M))
			return false
		D.Fun := M[1] = "Run" ? "R" : M[1] = "SendText" ? "SR" : "SI"
		return this.ReadExpression(M[2], &Text) ? (D.Text := Text, true) : false
	}

	static ReadExpression(Code, &Text)	;texts in quotes and date constants, one after another
	{
		local M
		Text := ""
		while ((Code := LTrim(Code, " `t.")) != "")
		{
			if (RegExMatch(Code, "s)^`"((?:[^`"``]++|``.|`"`")*+)`"", &M))
				Text .= this.Unescape(StrReplace(M[1], "`"`"", "```""))
			else if (RegExMatch(Code, "i)^" this.Constants "\b", &M))
				Text .= M[0]
			else
				return false
			Code := SubStr(Code, M.Len + 1)
		}
		return true
	}

	static ReadDynamic(Line)	;Hotstring(":*:btw/", "by the way", "On")
	{
		local M, Text := "", Comment := "", D, Name, Rest, Body
		Line := RTrim(this.CutComment(Line, &Comment), " `t")
		if (!RegExMatch(Line, "si)^Hotstring\(\s*`"((?:[^`"``]++|``.|`"`")*+)`"\s*,\s*(.*)\)$", &M))
			return ""
		Name := this.Unescape(StrReplace(M[1], "`"`"", "```"")), Rest := M[2]
		if (!RegExMatch(Name, "s)^:([^:]*):(.+)$", &M))
			return ""
		D := {Options: M[1], Trigger: M[2], Text: "", Comment: Comment, Fun: "SI", Enabled: true}
		if (RegExMatch(Rest, "i),\s*(`"?(On|Off|En|Dis|true|false|1|0)`"?)\s*$", &M))
			D.Enabled := !RegExMatch(M[2], "i)^(Off|Dis|false|0)$"), Rest := RTrim(SubStr(Rest, 1, -M.Len))
		if (RegExMatch(Rest, "s)^\(\*\)\s*=>\s*(.*)$", &M))
		{
			Body := M[1]
			if (RegExMatch(Body, "s)^\((.*), Send\(`"\{Raw\}`" A_EndChar\)\)$", &M))
				Body := M[1]
			return this.ReadBody(D, Body = "0" or Body = "`"`"" ? [] : [Body]) ? D : ""
		}
		return this.ReadExpression(Rest, &Text) ? (D.Text := Text, D) : ""
	}

	static ReadOptions(D)	;leaves options known to Hotstrings; false if the definition runs code
	{
		local Pos := 1, M, Out := "", Options := D.Options, One
		while (Pos <= StrLen(Options))
		{
			if (!RegExMatch(Options, "i)\G(SI|SE|SP|S0?|C[01]?|K-?\d+|P\d+|[*?BOZRTX]0?|\s+)", &M, Pos))
				return false
			Pos += M.Len, One := StrUpper(Trim(M[1]))
			switch One
			{
				case "X": return false
				case "SE", "SP": D.Fun := One
				case "R", "T": D.Fun := "SR"
				case "*", "?", "B0", "O", "Z", "C", "C1": Out .= One
			}
		}
		D.Options := Out
		return true
	}

	; - - - - - - - - - - - - - - source code - - - - - - - - - - - - - -
	static FindEnd(Text)	;position of :: after triggerstring
	{
		local i := 1, Length := StrLen(Text)
		while (i < Length)
		{
			if (SubStr(Text, i, 1) = "``")
				i++
			else if (SubStr(Text, i, 2) = "::")
				return i	;AutoHotkey takes the first one, colons of a triggerstring are escaped
			i++
		}
		return 0
	}

	static CutComment(Line, &Comment)	;comment begins with ; after a blank, if it is not escaped
	{
		local i := 0, Length := StrLen(Line), Char
		Comment := ""
		while (++i <= Length)
		{
			Char := SubStr(Line, i, 1)
			if (Char = "``")
				i++
			else if (Char = ";" and (i = 1 or InStr(" `t", SubStr(Line, i - 1, 1))))
				return (Comment := Trim(SubStr(Line, i + 1)), SubStr(Line, 1, i - 1))
		}
		return Line
	}

	static TrimBlanks(Text)	;blanks at both ends are not a part of static text, unless they are escaped
	{
		Text := LTrim(Text, " `t")
		while (Text != "" and InStr(" `t", SubStr(Text, -1)) and !this.IsEscaped(Text, StrLen(Text)))
			Text := SubStr(Text, 1, -1)
		return Text
	}

	static IsEscaped(Text, Pos)	;odd number of ` before the character
	{
		local n := 0
		while (Pos - n > 1 and SubStr(Text, Pos - n - 1, 1) = "``")
			n++
		return Mod(n, 2)
	}

	static Unescape(Text)	;script -> real
	{
		local Out := "", i := 0, Length := StrLen(Text), Char, Next, Pos
		while (++i <= Length)
		{
			Char := SubStr(Text, i, 1)
			if (Char != "``")
			{
				Out .= Char
				continue
			}
			Next := SubStr(Text, ++i, 1)
			Out .= (Pos := InStr("nrbtvafs", Next, true)) and Next != "" ? ["`n", "`r", "`b", "`t", "`v", "`a", "`f", " "][Pos] : Next
		}
		return Out
	}
}
