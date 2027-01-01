/*
	Purpose:	Recognition of triggerstrings in several layers: Layer 1 -> Layer 2 -> Layer 3. Design: docs\InputHookManager.md.
	Notes:	Pure logic: no hook and no Send, so it can be tested without keyboard.
			All layers see one common text: exactly what is on the screen. So "api. cat" gives "Application Programming Interface. Cat",
			and "yes[ cat" gives "yes! Cat", although "[" is changed into "!" by the last layer.
			AutoHotkey itself removes triggerstring AND EndChar from its recognizer if a hotstring runs a function, so the dot was lost for ". c".
*/
#Requires AutoHotkey v2.0

class T_Layers
{
	static MaxText := 200

	__New(Count := 3)
	{
		this.List := [], this.Text := "", this.Writer := "", this.Waiting := ""
		this.EndChars := "-_()[]{}:;'`"\,.?!`n `t"	;the same set as in Config.ini
		loop Count
			this.List.Push(T_Layer("Hotstrings" A_Index))
	}

	;Writer(Match, Back, EndChar, Tail) erases Back characters, writes the hotstring, EndChar and Tail, and returns what was written:
	;{Back, Text, Known}: Text without EndChar, Back = characters erased by {BS}, Known = false if position of the cursor is not known; or {Pending: true}: menu is displayed
	Type(Char)	;the character is already on the screen; returns true if anything was changed
	{
		local Result := false, Extra := 0, S
		this.Text .= Char, Result := this.Process(1, ""), Extra := StrLen(this.Text) - T_Layers.MaxText
		if (Extra > 0)
		{
			this.Text := SubStr(this.Text, Extra + 1)
			for S in this.List
				S.Floor := Max(0, S.Floor - Extra)
		}
		return Result
	}

	Process(From, Tail)	;Tail: characters which are on the screen after the last character of the examined text
	{
		local i := From, S, M := ""
		while (i <= this.List.Length)
		{
			S := this.List[i++], M := S.On ? S.Match(SubStr(this.Text, 1, StrLen(this.Text) - StrLen(Tail)), this.EndChars) : ""
			if (!M)
				continue
			if (M.IsException)	;empty B0 definition, e.g. "np.": nothing is written, the text cannot begin a triggerstring of this layer any more
				S.Floor := StrLen(this.Text) - StrLen(Tail) - (M.Cut and !M.Def.Opt.Reset ? 1 : 0)
			else
				return this.Fire(i - 1, M, Tail)
		}
		return false
	}

	IsKeyNeeded()	;true if Tab or Enter would end a triggerstring now and would be erased together with it
	{
		local Key, S, M
		if (this.Text != "" and !this.IsWaiting())
			for Key in ["`t", "`n"]
				for S in this.List
					if (S.On and (M := S.Match(this.Text Key, this.EndChars)) and M.Def.Opt.Backspace)
						return true
		return false
	}

	Unfinished(IsUsed)	;the last word of the text, if it may still begin a triggerstring. IsUsed: list of layers, e.g. those which have tips
	{
		local i, S, First := StrLen(this.Text)
		for i, S in this.List
			if (S.On and IsUsed[i])
				First := Min(First, S.Floor)
		return RegExReplace(SubStr(this.Text, First + 1), "s)^.*[" RegExReplace(this.EndChars, "[\\\]\[^-]", "\$0") "]")
	}

	Fire(Index, M, Tail)
	{
		local O := M.Def.Opt, Erase := O.Backspace ? StrLen(M.Typed) + M.Cut : 0, EndChar := M.Cut and O.Backspace and !O.OmitEnd ? M.EndChar : ""
			, Base := SubStr(this.Text, 1, StrLen(this.Text) - StrLen(Tail) - Erase), Feed := M.Def.Fun = "S1" or M.Def.Fun = "S2"
			, W := (this.Writer)(M, T_Layer.CharCount((O.Backspace ? M.Typed : "") Tail) + (O.Backspace ? M.Cut : 0), EndChar, Tail)
		if (W.HasProp("Pending"))
			this.Waiting := {Index: Index, EndChar: EndChar, Tail: Tail, Fun: M.Def.Fun}, this.SetText(Base)
		else
			this.Settle(Index, Base, W, EndChar, Tail, Feed)
		return true
	}

	Settle(Index, Base, W, EndChar, Tail, Feed)	;the next layers see the new text
	{
		if (!W.Known)
			return this.Reset()
		if (W.Back)
			Base := T_Layer.CutChars(Base, W.Back)
		this.SetText(Base), this.Text .= W.Text EndChar Tail
		this.List[Index].Floor := StrLen(Base W.Text)	;the replaced text cannot trigger its own layer again, but EndChar may begin the next triggerstring
		if (Feed and W.Text != "")	;S1, S2: the last character may trigger the next layer
			this.Process(Index + 1, EndChar Tail)
		if (EndChar != "")
			this.Process(Index + 1, Tail)
	}

	SetText(Text)	;shorter text
	{
		local S
		this.Text := Text
		for S in this.List
			S.Floor := Min(S.Floor, StrLen(Text))
	}

	; - - - - - - - - - - - - - - menu: its text is known later - - - - - - - - - - - - - -
	IsWaiting() => this.Waiting != ""

	MenuWritten(Text, Known := true)	;user has chosen a position, Text and EndChar are already on the screen
	{
		local W := this.Waiting
		if (W = "")
			return
		this.Waiting := "", this.Settle(W.Index, this.Text, {Back: 0, Text: Text, Known: Known}, W.EndChar, W.Tail, false)
	}

	MenuCancelled(Text)	;the triggerstring was written again
	{
		local S
		this.Waiting := "", this.Text .= Text
		for S in this.List
			S.Floor := StrLen(this.Text)
	}

	; - - - - - - - - - - - - - - keyboard and mouse - - - - - - - - - - - - - -
	Backspace() => this.SetText(T_Layer.CutChars(this.Text, 1))

	Reset()	;mouse click, arrows, change of window: position of the cursor is not known any more
	{
		this.Waiting := "", this.SetText("")
	}
}

class T_Layer
{
	__New(Name)
	{
		this.Name := Name, this.On := true, this.Index := Map(), this.Lengths := Map(), this.Order := 0, this.Floor := 0	;Floor: triggerstring cannot begin before this position
		this.Skip := Map()	;libraries which do not work in the active program (small letters, without .csv), see ExcludedPrograms.ahk
	}

	Set(Options, Trigger, Fun, Hotstring, IsOn := true, Library := "")	;as the function Hotstring(): the same triggerstring, the same options C and ? = the same definition (group). If it comes from several libraries, the last one is used, as in AutoHotkey, but the other ones are remembered: they are used if this library is switched off or skipped
	{
		local O := T_Layer.ParseOptions(Options), Key := StrLower(Trigger), G := "", D := "", i := 0, Found := ""
		if (this.Index.Has(Key))
			for G in this.Index[Key]
				if (G.Inside = O.Inside and G.IsC = (O.Case = "C") and (!G.IsC or G.Trigger == Trigger))
				{
					Found := G
					break
				}
		if (Found)
			for i, D in Found.List
				if (D.Library = Library)
				{
					Found.List.RemoveAt(i)
					break
				}
		if (!IsOn)
			return
		if (!this.Index.Has(Key))
			this.Index[Key] := []
		if (!Found)
			this.Index[Key].Push(Found := {Trigger: Trigger, Inside: O.Inside, IsC: O.Case = "C", Order: ++this.Order, List: []}), this.Lengths[StrLen(Trigger)] := true
		Found.List.Push({Trigger: Trigger, Options: Options, Opt: O, Fun: Fun, Hotstring: Hotstring, Order: Found.Order, Library: Library})
	}

	Used(G)	;the definition of the group which is used now, or ""
	{
		local i := G.List.Length
		if (!this.Skip.Count)
			return i ? G.List[i] : ""
		while (i and this.Skip.Has(G.List[i].Library))
			i--
		return i ? G.List[i] : ""
	}

	Clear() => (this.Index := Map(), this.Lengths := Map(), this.Order := 0)

	Count()	;definitions which are on
	{
		local List, G, n := 0
		for , List in this.Index
			for G in List
				n += G.List.Length > 0
		return n
	}

	Match(Text, EndChars)	;definition which is completed by the last character of Text, or ""
	{
		local Total := StrLen(Text), Last := SubStr(Text, -1), IsEnd := InStr(EndChars, Last, true), Best := "", Len, Cut, Start, Typed, Key, G, D
		for Len in this.Lengths
			loop 2	;1: immediate definitions (*), 2: definitions which require EndChar
			{
				Cut := A_Index - 1, Start := Total - Cut - Len
				if (Cut and !IsEnd or Start < this.Floor)
					continue
				Typed := SubStr(Text, Start + 1, Len), Key := StrLower(Typed)
				if (!this.Index.Has(Key))
					continue
				for G in this.Index[Key]
				{
					if ((D := this.Used(G)) = "" or D.Opt.Immediate = Cut)
						continue
					if (D.Opt.Case = "C" and !(D.Trigger == Typed))
						continue
					if (!D.Opt.Inside and Start > this.Floor and T_Layer.IsWordChar(SubStr(Text, Start, 1)))	;at Floor recognition begins again, as in AutoHotkey after a replacement
						continue
					if (Best = "" or D.Order < Best.Def.Order)	;the first defined wins, as in AutoHotkey
						Best := {Def: D, Typed: Typed, Cut: Cut, EndChar: Cut ? Last : "", IsException: !D.Opt.Backspace and D.Hotstring = "" and D.Fun != "MSI" and D.Fun != "MCL"}
				}
			}
		return Best
	}

	; - - - - - - - - - - - - - - helpers - - - - - - - - - - - - - -
	static CharCount(Text) => StrLen(RegExReplace(Text, "[\x{10000}-\x{10FFFF}]", "x"))	;emoji = 2 units of text, but one key Backspace

	static CutChars(Text, Count)	;what is left after Count keys Backspace
	{
		local Code := 0
		loop Count
			Code := Text = "" ? 0 : NumGet(StrPtr(Text), 2 * (StrLen(Text) - 1), "UShort"), Text := SubStr(Text, 1, Max(0, StrLen(Text) - (Code >= 0xDC00 and Code <= 0xDFFF ? 2 : 1)))
		return Text
	}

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

	static Render(Text, Fun)	;what is visible on the screen after the command Send; Known = false if position of the cursor is not known
	{
		local Out := {Back: 0, Text: "", Known: true}, Pos := 1, M, Name, N, Add, c, Own
		Text := T_Layer.Unescape(Text)
		if (Fun = "CL" or Fun = "MCL" or Fun = "SR")	;clipboard and raw mode: braces have no special meaning
			return (Out.Text := Text, Out)
		while (Pos <= StrLen(Text))
		{
			c := SubStr(Text, Pos, 1)
			if (c != "{" or !RegExMatch(Text, "\G\{(.[^}\s]*)(?:\s+(\d+))?\}", &M, Pos))	;only at "{": RegExMatch never ends if it begins inside of an emoji
			{
				if (InStr("^!+#", c))	;modifiers of Send
					Out.Known := false
				Out.Text .= c, Pos++
				continue
			}
			Name := M[1], N := M[2] = "" ? 1 : Integer(M[2]), Add := "", Pos += M.Len
			if (Name = "BS" or Name = "Backspace")
			{
				loop N
					if (Out.Text = "")
						Out.Back++
					else
						Out.Text := T_Layer.CutChars(Out.Text, 1)
				continue
			}
			if (RegExMatch(Name, "i)^U\+([0-9a-f]+)$", &M))
				Add := Chr(Integer("0x" M[1]))
			else if (T_Layer.CharCount(Name) = 1)
				Add := Name
			else
				switch Name
				{
					case "Enter": Add := "`n"
					case "Tab": Add := "`t"
					case "Space": Add := " "
					case "NumLock", "ScrollLock", "CapsLock", "Del", "Delete": Add := ""	;the text before the cursor is not changed
					default: Out.Known := false
				}
			loop N
				Out.Text .= Add
		}
		return Out
	}

	static IsWordChar(c) => RegExMatch(c, "^[\p{L}\p{N}]$") > 0
}
