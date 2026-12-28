/*
	Purpose:	One recognizer instead of separate instances (Hotstrings, Hotstrings2, Hotstrings3) which depend on start-up order.
	Notes:	Pure logic: no hook and no Send, so it can be tested without keyboard.
			Layers run in fixed order. Each one sees the text as it is on the screen after the previous layer, including EndChar.
			AutoHotkey itself removes triggerstring AND EndChar from its recognizer if a hotstring runs a function, so e.g. in "api. cat"
			the dot is lost for the next triggerstring ". c". Here it is kept.
*/
#Requires AutoHotkey v2.0

class T_Pipeline
{
	__New(Layers*)
	{
		this.Layers := Layers
	}

	;Returns array of edits to be sent, in order: {Back, Text, Action}. The pressed character itself is always included.
	Type(Char)
	{
		local Edits := [{Back: 0, Text: Char, Action: ""}]
		this.Process(1, Char, true, Edits)
		return Edits
	}

	Process(From, Char, Live, Edits)
	{
		local i := From, Fired
		while (i <= this.Layers.Length)
		{
			Fired := Live ? this.Layers[i].Type(Char) : ""
			if (Fired and (Fired.Back or Fired.Text != "" or Fired.Action))	;empty B0 definition only protects its own layer
			{
				Edits.Push({Back: Fired.Back, Text: Fired.Text, Action: Fired.Action})
				this.Forward(i + 1, Fired, Char, Edits)
				return
			}
			if (!Live)
				this.Layers[i].Append(Char)
			i++
		}
	}

	Forward(From, Fired, Char, Edits)	;the next layers did not see Char yet
	{
		local i := From, Text := Fired.Text, EndChar := Fired.EndChar, Last, L
		while (i <= this.Layers.Length)
		{
			L := this.Layers[i++]
			L.Append(Char)
			L.Back(Fired.Back)
			L.Append(SubStr(Text, 1, StrLen(Text) - StrLen(EndChar) - (Fired.Feed ? 1 : 0)))
		}
		if (From > this.Layers.Length)
			return
		Last := Fired.Feed ? SubStr(SubStr(Text, 1, StrLen(Text) - StrLen(EndChar)), -1) : ""	;S1, S2: last character may trigger the next layer
		if (Last != "")
			this.Process(From, Last, true, Edits)
		if (EndChar != "")
			this.Process(From, EndChar, true, Edits)
	}

	Backspace()
	{
		local L
		for L in this.Layers
			L.Back(1)
	}

	Reset()	;mouse click, arrows, change of window...
	{
		local L
		for L in this.Layers
			L.Reset()
	}
}

class T_Layer
{
	static MaxBuffer := 200

	__New(EndChars := "-_()[]{}:;'`"\,.?!`n `t")	;the same set as in Config.ini
	{
		this.EndChars := EndChars, this.Index := Map(), this.Lengths := Map(), this.Order := 0
		this.Reset()
	}

	Reset()
	{
		this.Buffer := "", this.Floor := 0	;characters up to Floor are only a context: triggerstring cannot start there
	}

	Add(Options, Trigger, Fun, Hotstring)
	{
		local T := T_Layer.Unescape(Trigger), O := T_Layer.ParseOptions(Options), Key := StrLower(T)
		if (!this.Index.Has(Key))
			this.Index[Key] := []
		this.Index[Key].Push({Trigger: T, Opt: O, Fun: Fun, Hotstring: Hotstring, Order: ++this.Order})
		this.Lengths[StrLen(T)] := true
	}

	Append(Text)
	{
		this.Buffer .= Text
		local Extra := StrLen(this.Buffer) - T_Layer.MaxBuffer
		if (Extra > 0)
			this.Buffer := SubStr(this.Buffer, Extra + 1), this.Floor := Max(0, this.Floor - Extra)
	}

	Back(Count)
	{
		this.Buffer := SubStr(this.Buffer, 1, Max(0, StrLen(this.Buffer) - Count))
		this.Floor := Min(this.Floor, StrLen(this.Buffer))
	}

	Type(Char)	;returns "" or {Back, Text, EndChar, Feed, Action}
	{
		this.Append(Char)
		local M := this.Match()
		return M ? this.Fire(M) : ""
	}

	Match()
	{
		local Total := StrLen(this.Buffer), IsEnd := InStr(this.EndChars, SubStr(this.Buffer, -1), true), Best := "", Len, Cut, Start, Typed, Key, D
		for Len in this.Lengths
			loop 2	;1: immediate definitions (*), 2: definitions which require EndChar
			{
				Cut := A_Index - 1, Start := Total - Cut - Len
				if (Cut and !IsEnd or Start < this.Floor)
					continue
				Typed := SubStr(this.Buffer, Start + 1, Len), Key := StrLower(Typed)
				if (!this.Index.Has(Key))
					continue
				for D in this.Index[Key]
				{
					if (D.Opt.Immediate = Cut)
						continue
					if (D.Opt.Case = "C" and !(D.Trigger == Typed))
						continue
					if (!D.Opt.Inside and Start > 0 and T_Layer.IsWordChar(SubStr(this.Buffer, Start, 1)))
						continue
					if (Best = "" or D.Order < Best.Def.Order)	;the first defined wins, as in AutoHotkey
						Best := {Def: D, Typed: Typed, Cut: Cut}
				}
			}
		return Best
	}

	Fire(M)
	{
		local D := M.Def, O := D.Opt, EndChar := M.Cut and !O.OmitEnd ? SubStr(this.Buffer, -1) : ""
			, IsText := D.Fun != "MSI" and D.Fun != "MCL" and D.Fun != "P" and D.Fun != "R"
			, Out := IsText ? T_Layer.Render(T_Layer.FollowCase(D.Hotstring, M.Typed, O.Case), D.Fun) : {Back: 0, Text: "", Known: true}
			, Back := O.Backspace ? StrLen(M.Typed) + M.Cut : 0
			, Empty := O.Backspace = false and Out.Text = "" and Out.Back = 0
		if (O.Backspace)
			Back += Out.Back
		else
			Back := Out.Back, EndChar := ""	;B0: everything what was typed is already on the screen
		this.Back(Back)
		this.Append(Out.Text EndChar)
		this.Floor := StrLen(this.Buffer) - StrLen(EndChar)	;EndChar may begin the next triggerstring
		if (!O.Backspace and M.Cut and !O.Reset)
			this.Floor := StrLen(this.Buffer) - 1
		if (!Out.Known)	;e.g. {Left}: position of cursor is not known any more
			this.Reset()
		return {Back: Back, Text: Out.Text EndChar, EndChar: EndChar, Feed: !Empty and (D.Fun = "S1" or D.Fun = "S2") and Out.Text != ""
			, Action: IsText ? (Out.Known ? "" : {Fun: D.Fun, Hotstring: D.Hotstring, Raw: true}) : {Fun: D.Fun, Hotstring: D.Hotstring, Raw: false}}
	}

	; - - - - - - - - - - - - - - helpers - - - - - - - - - - - - - -
	static ParseOptions(Options)
	{
		local O := {Immediate: 0, Inside: 0, Backspace: 1, Case: "", OmitEnd: 0, Reset: 0}, Pos := 1, M
		while (Pos := RegExMatch(Options, "i)([*?BOZ])(0?)|C([0-2]?)", &M, Pos))
		{
			local On := M[2] = "" ? 1 : 0
			switch StrUpper(M[1])
			{
				case "*": O.Immediate := On
				case "?": O.Inside := On
				case "B": O.Backspace := On
				case "O": O.OmitEnd := On
				case "Z": O.Reset := On
				default: O.Case := M[3] = "0" ? "" : "C" M[3]
			}
			Pos += M.Len
		}
		return O
	}

	static FollowCase(Text, Typed, CaseOpt)	;the same rules as F_FollowCaseConformity
	{
		if (CaseOpt = "C" or CaseOpt = "C1" or !RegExMatch(Typed, "^\p{Lu}"))
			return Text
		if (RegExMatch(Typed, "^[^\p{Ll}]*$"))
			return StrReplace(StrUpper(Text), "``N", "``n", true)
		if (CaseOpt = "C2")
			return RegExReplace(Text, "(^|\s|-)([a-z])", "$1$U2")
		return StrUpper(SubStr(Text, 1, 1)) SubStr(Text, 2)
	}

	static Unescape(Text)
	{
		local Pair
		for Pair in [["``n", "`n"], ["``r", "`r"], ["``b", "`b"], ["``t", "`t"], ["``v", "`v"], ["``a", "`a"], ["``f", "`f"]]
			Text := StrReplace(Text, Pair[1], Pair[2], true)
		return Text
	}

	static Render(Text, Fun)	;what will be visible on the screen; Known = false if it cannot be determined
	{
		local Out := {Back: 0, Text: "", Known: true}, Pos := 1, M, Name, N, Add
		Text := T_Layer.Unescape(Text)
		if (Fun = "CL" or Fun = "SR")	;clipboard and raw mode: braces have no special meaning
		{
			Out.Text := Text
			return Out
		}
		while (Pos <= StrLen(Text))
		{
			if (RegExMatch(Text, "\G\{(.[^}\s]*)(?:\s+(\d+))?\}", &M, Pos))
			{
				Name := M[1], N := M[2] = "" ? 1 : Integer(M[2]), Add := "", Pos += M.Len
				if (Name = "BS" or Name = "Backspace")
				{
					local Own := Min(N, StrLen(Out.Text))
					Out.Text := SubStr(Out.Text, 1, StrLen(Out.Text) - Own), Out.Back += N - Own
					continue
				}
				if (RegExMatch(Name, "i)^U\+([0-9a-f]+)$", &M))
					Add := Chr(Integer("0x" M[1]))
				else if (StrLen(Name) = 1)
					Add := Name
				else
					switch Name
					{
						case "Enter": Add := "`n"
						case "Tab": Add := "`t"
						case "Space": Add := " "
						default: Out.Known := false
					}
				loop N
					Out.Text .= Add
				continue
			}
			local c := SubStr(Text, Pos++, 1)
			if (InStr("^!+#", c))	;modifiers of Send
				Out.Known := false
			Out.Text .= c
		}
		return Out
	}

	static IsWordChar(c) => RegExMatch(c, "^[\p{L}\p{N}]$") > 0
}
