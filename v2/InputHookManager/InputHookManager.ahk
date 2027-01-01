/*
	InputHookManager 1.3.0
	Purpose:	The only program which reads the keyboard for connected programs, e.g. Hotstrings. It asks them about each character, holds keys back during a replacement of a text, and writes the new text.
	How to run:	It is started and closed automatically by connected programs, see InputHookClient.ahk. There is no icon and there are no settings.
	Safety:	Keys go directly to the screen, corrections follow. If this program or a connected one stops working, ordinary typing works.
			Keys are held back only when a text is being replaced, a menu is displayed or the next letter has to be a capital, and only as long as the connected program works.
			Tab and Enter do more than a character: Tab moves to the next field, Enter sends a message. They are held back for a moment if they may end a triggerstring.
			Programs which only watch (Position 0) are never asked, so nobody waits for them. They get codes of released keys, no characters.
	Privacy:	Only keys which are not handled yet are kept, in memory. Nothing is saved and nothing is sent anywhere, except of the programs connected on this computer.
	License:	MIT, see LICENSE.
	Repository:	https://github.com/mslonik/InputHookManager
	Notes:	Save this file as UTF-8 with BOM. Tests: folder tests.
*/
#Requires AutoHotkey v2.0
#SingleInstance Off		;see Main()
#NoTrayIcon
if (!IsSet(T_IsTest))	;set only by tests
	T_InputHookManager.Main()

class T_InputHookManager
{
	static Version := "1.3.0", Title := "InputHookManager", Magic := 0x49484D31	;number of the protocol: "IHM1"
	static Event := {Char: 1, KeyDown: 2, KeyUp: 3, Forget: 4, MenuChar: 5, Welcome: 6, HookChanged: 7, Closing: 8}
	static AnswerTime := 100, KeysAnswerTime := 1000, WriteTime := 3000, KeyTime := 40, SilentTime := 5000, EndTime := 5000, StartTime := 15000, ProbeTime := 60000	;ms
	static WatchedKeys := Map(0x08, 1, 0xA0, 1, 0xA1, 1, 0x25, 1, 0x26, 1, 0x27, 1, 0x28, 1, 0x24, 1, 0x23, 1, 0x21, 1, 0x22, 1, 0x2D, 1, 0x2E, 1, 0x1B, 1)	;Backspace, Shifts, arrows, Home, End, PgUp, PgDn, Insert, Delete, Esc
	static WatchedUps := Map(0x08, 1, 0xA0, 1, 0xA1, 1)	;Backspace, Shifts

	; - - - - - - - - - - - - - - start and end - - - - - - - - - - - - - -
	static Main()
	{
		local Mutex
		KeyHistory(0), ListLines(false), A_HotkeyInterval := 0
		try ProcessSetPriority("High")
		DllCall("SetWindowTextW", "Ptr", A_ScriptHwnd, "Str", this.Title " (AutoHotkey)")	;in an executable file the title would be the same as of the program itself, and #SingleInstance would close one of them
		Mutex := DllCall("CreateMutexW", "Ptr", 0, "Int", 0, "Str", "Local\" this.Title, "Ptr")
		if (DllCall("WaitForSingleObject", "Ptr", Mutex, "UInt", 3000, "UInt") = 0x102)	;another one is running; the time is necessary if it is just being replaced by this one
			ExitApp(1)
		this.Instance := this(), this.Instance.Open()
	}

	static Number(Version)	;"1.2.3" -> 1002003
	{
		local P := StrSplit(Version, ".")
		return P[1] * 1000000 + P[2] * 1000 + P[3]
	}

	static Message(Name) => DllCall("RegisterWindowMessageW", "Str", "InputHookManager_" Name, "UInt")

	__New()
	{
		this.Programs := [], this.Queue := [], this.Asked := "", this.Owner := "", this.IsMenu := false, this.LastCommand := 0, this.Seq := 0
		this.Hook := "", this.Holder := "", this.Watcher := "", this.Level := 1, this.LastKey := 0, this.LastShift := 0, this.Shifts := Map(), this.HeldKey := 0, this.OutLevel := 0, this.Active := 0, this.IsPumping := false, this.IsSending := false
		this.EmptySince := this.Now(), this.EndTime := T_InputHookManager.StartTime, this.IsProbed := true, this.LastProbe := 0, this.Told := "", this.IsKeyCaught := false
	}

	Open()
	{
		this.Window := Gui("+ToolWindow"), this.EventMessage := T_InputHookManager.Message("Event"), this.WatchFn := ObjBindMethod(this, "Watch"), this.ProbeFn := ObjBindMethod(this, "Probe")
		OnMessage(0x4A, ObjBindMethod(this, "OnCopyData"), 5)
		OnMessage(T_InputHookManager.Message("Answer"), ObjBindMethod(this, "OnAnswer"), 5)
		OnMessage(T_InputHookManager.Message("Version"), (*) => T_InputHookManager.Number(T_InputHookManager.Version))	;these two do not depend on the protocol
		OnMessage(T_InputHookManager.Message("First"), (*) => (SetTimer(() => this.RestartHook(), -1), 1))	;a program with its own hook, which is not connected, was started later
		OnMessage(T_InputHookManager.Message("Quit"), (*) => (SetTimer(() => ExitApp(), -1), 1))
		this.StartHook()
		DllCall("wtsapi32\WTSRegisterSessionNotification", "Ptr", this.Window.Hwnd, "UInt", 0)
		OnMessage(0x2B1, (W, *) => W = 8 or W = 1 or W = 3 ? (this.ProbeSoon(), this.Forget()) : "")	;Windows was unlocked, connected
		OnMessage(0x218, (W, *) => W = 7 or W = 0x12 ? this.ProbeSoon() : "")		;end of sleep
		OnExit((*) => this.Close())
		SetTimer(this.WatchFn, 500)
		this.Window.Title := T_InputHookManager.Title	;now it can be found: everything is ready
	}

	StartHook()
	{
		local Key
		this.Hook := this.NewHook(false), this.Hook.Start()
		for Key in ["~*LButton", "~*RButton", "~*MButton"]
			Hotkey(Key, ObjBindMethod(this, "OnMouse"))
	}

	Close()
	{
		local Program
		for Program in this.Programs
			this.Post(Program, T_InputHookManager.Event.Closing)
	}

	; - - - - - - - - - - - - - - keyboard and mouse - - - - - - - - - - - - - -
	NewHook(IsHolder)	;the first one reads keys which go to the screen. The second one (holder) blocks characters and Backspace, it works only for a moment.
	{
		local H := InputHook(IsHolder ? "L1023" : "L0")
		H.VisibleText := !IsHolder, H.VisibleNonText := true, H.BackspaceIsUndo := false, H.MinSendLevel := this.Level
		H.OnChar := ObjBindMethod(this, IsHolder ? "OnHeldChar" : "OnChar"), H.OnKeyDown := ObjBindMethod(this, IsHolder ? "OnHeldKeyDown" : "OnKeyDown"), H.OnKeyUp := ObjBindMethod(this, IsHolder ? "OnHeldKeyUp" : "OnKeyUp")
		H.OnEnd := ObjBindMethod(this, "OnHookEnd")
		if (IsHolder)
			H.KeyOpt("{All}", "N"), H.KeyOpt("{Backspace}", "NS")
		else
			H.KeyOpt("{All}", "N")
		return H
	}

	NewWatcher()	;hook for programs which only watch. It has its own level: they may want to see only keys pressed by the user
	{
		local H := InputHook("V L0")
		H.KeyOpt("{All}", "N"), H.OnKeyUp := ObjBindMethod(this, "OnWatchedKeyUp")
		return H
	}

	UpdateWatcher()	;it exists only if it is necessary
	{
		local Program, Lowest := 101
		for Program in this.Programs
			if (Program.IsWatcher)
				Lowest := Min(Lowest, Program.Level)
		if (Lowest = 101 and this.Watcher)
			this.Watcher.Stop(), this.Watcher := ""
		else if (Lowest < 101 and !this.Watcher)
			this.Watcher := this.NewWatcher(), this.Watcher.MinSendLevel := Lowest, this.Watcher.Start()
		else if (this.Watcher)
			this.Watcher.MinSendLevel := Lowest
	}

	OnWatchedKeyUp(Hook, Vk, Sc)	;no queue and no answers: each key is counted, also if it is held back or erased
	{
		local Program
		Critical("On")
		if (Vk = 0xE8)	;see Probe()
			return
		for Program in this.Programs
			if (Program.IsWatcher)
				this.Post(Program, T_InputHookManager.Event.KeyUp, 0, Vk | Sc << 8)
	}

	OnHookEnd(Hook)	;the holder is full
	{
		if (Hook.EndReason = "Max" and !Hook.IsClosed)
			Hook.Start(), Hook.Count := 0
	}

	static Item(Kind, Data := 0, Held := false, After := 0) => {Kind: Kind, Data: Data, Held: Held, IsKnown: false, IsBlocked: false, After: After, IsKey: false}	;Held: it was blocked by the hook. IsBlocked: it is still not on the screen. After: only for programs which are asked after this position

	OnChar(Hook, Char)	;the character goes to the screen
	{
		Critical("On")
		this.CheckWindow()
		this.Queue.Push(T_InputHookManager.Item(T_InputHookManager.Event.Char, T_InputHookManager.Pack(Char))), this.Pump()
	}

	OnKeyDown(Hook, Vk, Sc)
	{
		Critical("On")
		if (Vk = 0xE8)	;see Probe()
			return this.IsProbed := true
		this.CheckWindow()
		this.LastKey := DllCall("GetAsyncKeyState", "Int", Vk, "Short") & 0x8000 ? 0 : Vk	;this call also clears the mark "was pressed" from the past, see WaitForKey()
		if (Vk = 0xA0 or Vk = 0xA1)
			this.Shifts[Vk] := this.Now(), this.LastShift := 0, Sleep(1)	;the physical state is set a moment later
		if (this.IsWanted(T_InputHookManager.WatchedKeys, Vk))
			this.Queue.Push(T_InputHookManager.Item(T_InputHookManager.Event.KeyDown, Vk | Sc << 8 | (GetKeyState(GetKeyName(Format("vk{:x}sc{:x}", Vk, Sc)), "P") ? 1 : 0) << 24)), this.Pump()
	}

	OnKeyUp(Hook, Vk, Sc)
	{
		Critical("On")
		this.LastKey := 0	;keys come one after another, so the last pressed one has already passed all hooks
		if (Vk = 0xA0 or Vk = 0xA1)
			this.LastShift := Vk, this.Shifts.Has(Vk) ? this.Shifts.Delete(Vk) : 0
		if (Vk != 0xE8 and this.IsWanted(T_InputHookManager.WatchedUps, Vk))
			this.Queue.Push(T_InputHookManager.Item(T_InputHookManager.Event.KeyUp, Vk | Sc << 8)), this.Pump()
	}

	IsWanted(Keys, Vk)	;most programs need only a few keys which are not characters
	{
		local Program
		if (Keys.Has(Vk))
			return true
		for Program in this.Programs
			if (Program.IsAllKeys)
				return true
		return false
	}

	OnHeldChar(Hook, Char)	;the character was blocked
	{
		Critical("On")
		if (Hook.IsClosed)
			return
		Hook.Count += StrLen(Char), this.AddHeld(this.WithRealShift(Char))
	}

	WithRealShift(Char)	;AutoHotkey releases Shift for a moment when it writes a text. A letter pressed just then would be small, although the user holds Shift
	{
		local Plain := this.HeldKey ? this.CharOfKey(this.HeldKey, false) : "", Shifted := this.HeldKey ? this.CharOfKey(this.HeldKey, true) : ""
		if (Plain = "" or Shifted = "")
			return Char
		return Char == Plain and this.IsShiftHeld() ? Shifted : Char == Shifted and !this.IsShiftHeld() ? Plain : Char
	}

	IsShiftHeld()	;by the user
	{
		local Vk
		if (!this.IsSending)	;otherwise the present state may be the one made by AutoHotkey
			for Vk in [0xA0, 0xA1]	;its release was not reported, e.g. because Windows was locked, or because it was sent by another script
				if (this.Shifts.Has(Vk) and this.Now() - this.Shifts[Vk] > 2 * T_InputHookManager.KeyTime and !this.IsDown(Vk))	;a moment after pressing Windows does not know about it yet, see WaitForKey()
					this.Shifts.Delete(Vk)
		return this.Shifts.Count > 0
	}

	OnHeldKeyDown(Hook, Vk, Sc)	;all other keys which are not characters are reported also by the first hook
	{
		Critical("On")
		this.HeldKey := Vk | Sc << 8
		if (Vk = 0x08)
			this.Queue.Push(T_InputHookManager.Item(T_InputHookManager.Event.KeyDown, Vk | Sc << 8, true)), this.Pump()
	}

	OnHeldKeyUp(Hook, Vk, Sc) => (Critical("On"), Vk != 0x08 ? 0 : (this.Queue.Push(T_InputHookManager.Item(T_InputHookManager.Event.KeyUp, Vk | Sc << 8)), this.Pump()))

	AddHeld(Char)
	{
		this.Queue.Push(T_InputHookManager.Item(T_InputHookManager.Event.Char, T_InputHookManager.Pack(Char), true)), this.Pump()
	}

	OnCaughtKey(Char, *)	;Tab or Enter was blocked, see CatchKeys()
	{
		local Item := T_InputHookManager.Item(T_InputHookManager.Event.Char, T_InputHookManager.Pack(Char), true)
		Critical("On")
		this.CheckWindow(), Item.IsKey := true, this.Hold(), this.Queue.Push(Item), this.Pump()	;the next keys have to wait, too
	}

	OnMouse(*) => (Critical("On"), this.Forget())

	Forget() => (this.Queue.Push(T_InputHookManager.Item(T_InputHookManager.Event.Forget)), this.Pump())

	CheckWindow()
	{
		local Now := this.Foreground()
		if (Now != this.Active)
			this.Active := Now, this.Forget()
	}

	; - - - - - - - - - - - - - - characters as numbers - - - - - - - - - - - - - -
	static Pack(Char) => (Char = "" ? 0 : NumGet(StrPtr(Char), 0, "UShort") | (StrLen(Char) > 1 ? NumGet(StrPtr(Char), 2, "UShort") << 16 : 0))	;1 or 2 units of UTF-16

	static Unpack(Data)
	{
		local B := Buffer(6, 0)
		NumPut("UInt", Data & 0xFFFFFFFF, B)
		return StrGet(B, "UTF-16")
	}

	static Width(Data)	;how many times Backspace has to be pressed to erase it
	{
		local n := 0, Code
		for Code in [Data & 0xFFFF, Data >> 16]
			if (Code and !(Code >= 0xDC00 and Code <= 0xDFFF) and !(Code < 32 and Code != 9 and Code != 10 and Code != 13))	;the second half of an emoji; Esc
				n++
		return n
	}

	; - - - - - - - - - - - - - - questions, one after another - - - - - - - - - - - - - -
	Pump()
	{
		local Item, Program
		if (this.IsPumping)
			return
		this.IsPumping := true
		while (this.Queue.Length and !this.Asked and (!this.Owner or this.IsMenu))
		{
			Item := this.Queue.RemoveAt(1)
			if (this.IsMenu and Item.Held)	;not written to the screen. One key at a time: after the choice the next ones are an ordinary text
			{
				if (Item.Kind = T_InputHookManager.Event.Char)
				{
					for Program in this.Programs
						if (Program.IsAllKeys and Program != this.Owner and !Program.IsSilent)
							this.Post(Program, T_InputHookManager.Event.KeyDown)	;some key: Shift is not pressed alone
					this.Ask(Item, [this.Owner])
				}
				continue
			}
			Item.IsBlocked := Item.Held
			if (Item.IsKnown or Item.Kind != T_InputHookManager.Event.Char)
				this.WriteItem(Item)
			if (!Item.IsKnown)	;otherwise programs got it before it was erased and written again
				this.Ask(Item, this.Programs.Clone())
		}
		this.IsPumping := false
		if (this.Holder and !this.Queue.Length and !this.Asked and !this.Owner and !this.IsCatching())
			this.Release()
	}

	Ask(Item, Rest)	;Rest: programs which were not asked yet, in fixed order
	{
		local Program
		this.Asked := ""
		while (Rest.Length)
		{
			Program := Rest.RemoveAt(1)
			if (Program.IsWatcher or Program.IsSilent or Program.Position <= Item.After or !this.IsFor(Program, Item))
				continue
			if (!this.IsCaught(Item, Program, Rest))	;a program which holds the next character is asked before the character is written
				this.WriteItem(Item)
			if (!this.IsQuestion(Program, Item))
			{
				if (this.Post(Program, Item.Kind, 0, Item.Data) and Program.Pending.Length)
					Program.Pending.Push({Seq: 0, Time: this.Now(), Item: Item})
				continue
			}
			this.Seq := this.Seq >= 0xFFFFFF ? 1 : this.Seq + 1
			if (!this.Post(Program, this.IsMenu and Item.Kind = T_InputHookManager.Event.Char ? T_InputHookManager.Event.MenuChar : Item.Kind, this.Seq, Item.Data))
				continue
			Program.Pending.Push({Seq: this.Seq, Time: this.Now(), Item: Item})
			if (this.IsMenu or Program.Pending.Length = 1)	;otherwise the program is busy: it gets everything what is typed, but nobody waits for it
			{
				this.Asked := {Program: Program, Seq: this.Seq, Time: this.Now(), Item: Item, Rest: Rest}
				return this.SetWatch(25)
			}
		}
		this.WriteItem(Item), this.SetWatch(25)
	}

	IsCaught(Item, Program, Rest)
	{
		local P
		if (Program.IsCatching)
			return true
		if (Item.IsKey)	;Tab or Enter: it is not written until the last program which may need it has answered
			for P in [Program, Rest*]
				if (P.IsKeyCatching and !P.IsSilent)
					return true
		return false
	}

	IsFor(Program, Item)
	{
		switch Item.Kind
		{
			case T_InputHookManager.Event.KeyDown: return Program.IsAllKeys or T_InputHookManager.WatchedKeys.Has(Item.Data & 0xFF)
			case T_InputHookManager.Event.KeyUp: return Program.IsAllKeys or T_InputHookManager.WatchedUps.Has(Item.Data & 0xFF)
		}
		return true
	}

	IsQuestion(Program, Item) => Item.Kind = T_InputHookManager.Event.Char or Program.IsAllKeys and Item.Kind = T_InputHookManager.Event.KeyUp and (Item.Data & 0xFF = 0xA0 or Item.Data & 0xFF = 0xA1)	;Shift was released: the last letter may have to be changed

	Answer(Hwnd, Seq)	;"nothing to do"
	{
		local A := this.Asked, Program := this.Find(Hwnd)
		if (!Program)
			return
		this.Answered(Program, Seq), this.Revive(Program)
		if (A and A.Seq = Seq and A.Program = Program)
			this.Ask(A.Item, A.Rest), this.Pump()
	}

	Answered(Program, Seq)	;removes this question and the older ones. Returns events which came after it, or "" if the question is not known (any more)
	{
		local i, Entry, Later
		for i, Entry in Program.Pending
			if (Entry.Seq = Seq)
			{
				Program.Pending.RemoveAt(1, i), Later := Program.Pending.Clone()
				while (Program.Pending.Length and !Program.Pending[1].Seq)	;there will be no answer to them
					Program.Pending.RemoveAt(1)
				return Later
			}
		return ""
	}

	Revive(Program)	;a sign of life
	{
		if (!Program.IsSilent)
			return
		Program.IsSilent := false, this.UpdateKeys(), this.Post(Program, T_InputHookManager.Event.Forget), this.HideTold()	;it did not get some characters
	}

	; - - - - - - - - - - - - - - keys are held back - - - - - - - - - - - - - -
	Hold()
	{
		if (this.Holder)
			return
		this.Holder := this.NewHook(true), this.Holder.Count := 0, this.Holder.IsClosed := false, this.Holder.Start()
		if (this.Watcher)	;a hook does not get keys which are blocked by a hook started later
			this.Watcher.Stop(), this.Watcher.Start()
	}

	Release()
	{
		local Hook := this.Holder, Rest := ""
		this.PumpMessages()
		if (this.Queue.Length or this.Asked or this.Owner or this.IsCatching() or !this.Holder)	;something came in the meantime
			return this.Pump()
		this.Holder := "", Hook.Stop(), Rest := SubStr(Hook.Input, Hook.Count + 1), Hook.IsClosed := true	;Rest: blocked, but not reported yet
		loop parse, Rest
			this.AddHeld(A_LoopField)
	}

	WriteItem(Item)	;the key was blocked, now it goes to the screen
	{
		if (!Item.IsBlocked)
			return
		Item.IsBlocked := false
		if (Item.Kind = T_InputHookManager.Event.Char)
			this.Hold(), this.Type("Input", this.OutLevel, this.KeysFor(T_InputHookManager.Unpack(Item.Data), Item.IsKey ? this.TakeVisible([]) : 0))	;a character which was faster than the blockade is written again after Tab
		else if (Item.Kind = T_InputHookManager.Event.KeyDown)
			this.Hold(), this.Type("Input", this.OutLevel, "{Blind}{BackSpace}")
	}

	TakeVisible(Late)	;Keys pressed after the triggerstring are on the screen already. They are erased together with it and written again after the new text. Late: those which the program already has. Returns the additional number of Backspaces
	{
		local Item, Entry, n := 0, i := Late.Length
		while (i > 0)
			Item := Late[i--].Item, Item := T_InputHookManager.Item(Item.Kind, Item.Data), Item.IsKnown := true, this.Queue.InsertAt(1, Item)
		for Item in this.Queue
			if (!Item.Held and Item.Kind = T_InputHookManager.Event.Char)
				n += T_InputHookManager.Width(Item.Data), Item.Held := true
			else if (!Item.Held and Item.Kind = T_InputHookManager.Event.KeyDown and Item.Data & 0xFF = 0x08)
				n--, Item.Held := true
		return n
	}

	WasMoved(Late)	;mouse click, arrows, change of the window: position of the cursor is not known
	{
		local Entry, Item
		for Entry in Late
			if (T_InputHookManager.IsMove(Entry.Item))
				return true
		for Item in this.Queue
			if (T_InputHookManager.IsMove(Item))
				return true
		return false
	}

	static IsMove(Item) => Item.Kind = T_InputHookManager.Event.Forget or Item.Kind = T_InputHookManager.Event.KeyDown and Item.Data & 0xFF >= 0x21 and Item.Data & 0xFF <= 0x2E

	WaitForKey()	;The program is informed about a key before the key has passed hooks of other programs. If a correction was sent at once, it would overtake the key. Windows marks the key as pressed only after all hooks have finished.
	{
		local End := A_TickCount + T_InputHookManager.KeyTime
		while (this.LastKey and A_TickCount < End and !(DllCall("GetAsyncKeyState", "Int", this.LastKey, "Short") & 0x8001))
			DllCall("Sleep", "UInt", 1)
		while (this.LastShift and A_TickCount < End and DllCall("GetAsyncKeyState", "Int", this.LastShift, "Short") & 0x8000)	;released, but it is still on its way through the other hooks
			DllCall("Sleep", "UInt", 1)
		this.LastKey := 0, this.LastShift := 0
	}

	; - - - - - - - - - - - - - - orders of connected programs - - - - - - - - - - - - - -
	OnAnswer(W, L, Msg, Hwnd) => (Critical("On"), this.Answer(W, L), 0)

	OnCopyData(W, L, Msg, Hwnd)
	{
		Critical("On")
		if (NumGet(L, 0, "UPtr") != T_InputHookManager.Magic)
			return
		return this.Command(W, StrGet(NumGet(L, 2 * A_PtrSize, "Ptr"), NumGet(L, A_PtrSize, "UInt") // 2, "UTF-16"))
	}

	Command(Hwnd, Text)	;Text: name|a|b|text. Returns 1 = done, 2 = refused, 0 = try again in a moment
	{
		local P := StrSplit(Text, "|", , 4), Program := this.Find(Hwnd), Result := 1
		while (P.Length < 4)
			P.Push("")
		if (P[1] = "Hello")
			return this.Hello(Hwnd, P[4], Integer(P[2]), Integer(P[3]))
		if (!Program)
			return 2
		if (P[1] = "Bye")
			return this.Bye(Program)
		this.Revive(Program)
		if (P[1] = "Level")
			return this.SetLevel(Program, Integer(P[2]))
		switch P[1]	;these orders do not wait for another program
		{
			case "Keys": return this.SetKeys(Program, Integer(P[2]), Integer(P[3]))
			case "Catch": return this.Catch(Program, Integer(P[2]))
			case "CatchKeys": return this.CatchKeys(Program, Integer(P[2]))
			case "Change": return this.IsSending ? 0 : this.Change(Program, Integer(P[2]), Integer(P[3]), P[4])
		}
		if (this.IsSending or this.Owner and this.Owner != Program)
			return 0
		if (P[1] = "Ready")	;the program checks if a long text is already written
			return 1
		switch P[1]
		{
			case "Begin": Result := this.Begin(Program, Integer(P[2]), Integer(P[3]))
			case "Write": this.Type(P[2], Integer(P[3]), P[4])
			case "Menu": this.Menu(Program)
			case "Keep": Result := this.Owner ? 1 : 2	;the menu is still displayed
			case "End": this.End(Program)
			default: return 2
		}
		this.LastCommand := this.Now()
		return Result
	}

	Hello(Hwnd, Name, Position, Level)
	{
		local Old := this.Find(Hwnd), Index := 1, Program := {Hwnd: Hwnd, Name: Name, Position: Position, Level: Level, IsWatcher: Position = 0, OutLevel: 0, Pending: [], IsSilent: false, IsAllKeys: false, IsCatching: false, IsKeyCatching: false}	;Pending: events without an answer
		if (Old)
			this.Bye(Old)
		while (Index <= this.Programs.Length and this.Programs[Index].Position <= Position)
			Index++
		this.Programs.InsertAt(Index, Program), this.SetLevel(Program, Level), this.Post(Program, T_InputHookManager.Event.Welcome, 0, T_InputHookManager.Number(T_InputHookManager.Version))
		return 1
	}

	Bye(Program)
	{
		local i, P
		for i, P in this.Programs
			if (P = Program)
			{
				this.Programs.RemoveAt(i)
				break
			}
		this.SetLevel(Program, Program.Level), this.UpdateKeys()	;of the remaining programs
		if (Program.IsSilent)
			this.HideTold()
		if (!this.Programs.Length)
			this.EmptySince := this.Now(), this.EndTime := T_InputHookManager.EndTime
		if (this.Owner = Program)
			this.CloseMenu(), this.Owner := ""
		if (this.Asked and this.Asked.Program = Program)
			this.Ask(this.Asked.Item, this.Asked.Rest)
		this.Pump()
		return 1
	}

	Begin(Program, Seq, Back)	;keys are held back from now on; Back characters are erased. Seq = number of the answered question, 0 = the program begins on its own (undo, menu)
	{
		local IsNew := !this.Owner, Late := Seq ? this.Answered(Program, Seq) : [], Blocked := this.Asked and this.Asked.Program = Program and this.Asked.Item.IsBlocked ? this.Asked.Item : ""	;Blocked: Tab or Enter which is not on the screen
		if (IsNew and !IsObject(Late))	;too late, the program was already disconnected
			return 2
		if (this.Asked and this.Asked.Program = Program)
			this.Asked := ""
		this.CloseMenu(), this.Owner := Program, this.LastCommand := this.Now(), this.SetWatch(25), this.Hold()
		if (IsNew)
		{
			this.PumpMessages()
			if (Seq and this.WasMoved(Late))
			{
				if (Blocked)
					this.WriteItem(Blocked)
				this.Owner := "", this.Pump()
				return 2
			}
			if (Blocked and Back > 0)
				Blocked.IsBlocked := false, Back -= T_InputHookManager.Width(Blocked.Data)	;it is a part of the erased text
			else if (Blocked)
				this.WriteItem(Blocked)
			Back += this.TakeVisible(Late)
		}
		this.WaitForKey()
		if (Back > 0)
			this.Type("Input", 0, this.KeysFor("", Back))
		return 1
	}

	Change(Program, Seq, Back, Text)	;Begin, Write and End in one order: Back last characters, including the present one, are replaced with a short text. The next programs see it as if the user had typed it: Backspace and new characters. Text may begin with other keys and Chr(31), e.g. +{Enter} for a new line
	{
		local A := this.Asked, IsInTime := A and A.Program = Program and A.Seq = Seq, Late := this.Answered(Program, Seq), P := StrSplit(Text, Chr(31)), Item := IsInTime ? A.Item : "", New := P[P.Length], n
		if (!IsInTime and (!IsObject(Late) or this.WasTyped(Late) or this.Asked or this.Queue.Length or this.Owner))
			return 2
		if (this.Owner and this.Owner != Program)	;a menu is displayed
			return (this.Ask(Item, A.Rest), this.Pump(), 2)
		this.Owner := Program, this.LastCommand := this.Now(), this.Hold(), this.PumpMessages(), this.Owner := ""
		if (this.WasMoved([]))
		{
			if (IsInTime)
				this.Ask(Item, A.Rest)
			return (this.Pump(), 2)
		}
		n := Back + this.TakeVisible([]) - (Item and Item.IsBlocked ? T_InputHookManager.Width(Item.Data) : 0)
		if (n > 0)
			this.WaitForKey()
		this.Type("Input", this.OutLevel, P.Length > 1 ? this.KeysFor("", n) P[1] : this.KeysFor(New, n, true))
		if (Item and Item.Kind != T_InputHookManager.Event.Char)
			Item.After := Program.Position, this.Queue.InsertAt(1, Item)
		this.InsertText(New, Program.Position)
		loop Back - (Item and Item.Kind = T_InputHookManager.Event.Char ? T_InputHookManager.Width(Item.Data) : 0)
			this.Queue.InsertAt(1, T_InputHookManager.Item(T_InputHookManager.Event.KeyDown, 0x08 | 0x0E << 8, , Program.Position), T_InputHookManager.Item(T_InputHookManager.Event.KeyUp, 0x08 | 0x0E << 8, , Program.Position))
		this.Asked := "", this.Pump()
		return 1
	}

	InsertText(Text, After)	;at the beginning of the queue; it is on the screen already
	{
		local i := 1, Char
		while (Text != "")
			Char := SubStr(Text, 1, Ord(Text) > 0xFFFF ? 2 : 1), Text := SubStr(Text, StrLen(Char) + 1), this.Queue.InsertAt(i++, T_InputHookManager.Item(T_InputHookManager.Event.Char, T_InputHookManager.Pack(Char), , After))
	}

	WasTyped(Late)	;something what has changed the text
	{
		local Entry
		for Entry in Late
			if (Entry.Item.Kind = T_InputHookManager.Event.Char or Entry.Item.Kind = T_InputHookManager.Event.KeyDown and Entry.Item.Data & 0xFF = 0x08 or T_InputHookManager.IsMove(Entry.Item))
				return true
		return false
	}

	Catch(Program, IsOn)	;the next character is not written until the program answers, e.g. it has to be a capital. No limit of time is necessary: a pressed key waits only for the answer
	{
		Program.IsCatching := IsOn ? true : false
		if (IsOn)
			this.Hold()
		else
			this.Pump()
		return 1
	}

	CatchKeys(Program, IsOn)	;Tab and Enter without Ctrl, Alt, Shift or Win are not written until the program answers, because they may end a triggerstring
	{
		Program.IsKeyCatching := IsOn ? true : false, this.UpdateKeys()
		return 1
	}

	UpdateKeys()
	{
		local Program, Want := false
		for Program in this.Programs
			Want := Want or Program.IsKeyCatching and !Program.IsSilent
		if (Want != this.IsKeyCaught)
			this.IsKeyCaught := Want, this.KeyCatcher(Want)
	}

	IsCatching()
	{
		local Program
		for Program in this.Programs
			if (Program.IsCatching and !Program.IsSilent)
				return true
		return false
	}

	Menu(Program)	;the menu is displayed: characters choose its position until Begin or End
	{
		local Item
		for Item in this.Queue
			Item.IsKnown := false	;the program does not use them as an ordinary text
		this.Owner := Program, this.IsMenu := true, this.SetWatch(25), this.Hold(), this.Pump()
	}

	CloseMenu()	;keys for the menu could be taken over by hotkeys of its program, e.g. Shift + Tab. Another program would see only Shift pressed alone, so it has to know that something else was pressed, too
	{
		local Program
		if (!this.IsMenu)
			return
		this.IsMenu := false
		for Program in this.Programs
			if (Program.IsAllKeys and Program != this.Owner and !Program.IsSilent)
				this.Post(Program, T_InputHookManager.Event.KeyDown), this.Post(Program, T_InputHookManager.Event.KeyUp)
	}

	End(Program)
	{
		if (this.Owner != Program)
			return
		if (this.IsMenu)
			this.Asked := ""
		this.CloseMenu(), this.Owner := "", this.Pump()
	}

	SetLevel(Program, Level)	;the lowest level of all connected programs is used
	{
		local P, Lowest := 101, Out := 0
		Program.Level := Level, this.UpdateWatcher()
		for P in this.Programs
			if (!P.IsWatcher)	;it has its own hook
				Lowest := Min(Lowest, P.Level), Out := Max(Out, P.OutLevel)
		this.Level := Lowest = 101 ? 1 : Max(1, Lowest)	;0: this program would read its own texts
		this.OutLevel := Min(Out, this.Level - 1)
		if (this.Hook)
			this.Hook.MinSendLevel := this.Level
		return 1
	}

	SetKeys(Program, IsAllKeys, OutLevel)	;the program needs all keys, not only characters. OutLevel: SendLevel for corrections, so programs which are not connected can read them
	{
		Program.IsAllKeys := IsAllKeys ? true : false, Program.OutLevel := OutLevel
		return this.SetLevel(Program, Program.Level)
	}

	Find(Hwnd)
	{
		local Program
		for Program in this.Programs
			if (Program.Hwnd = Hwnd)
				return Program
		return ""
	}

	; - - - - - - - - - - - - - - when something goes wrong - - - - - - - - - - - - - -
	Watch()
	{
		local Now := this.Now(), Program, i, A := this.Asked
		Critical("On")
		i := this.Programs.Length
		while (i > 0)	;closed without a word
		{
			if (i <= this.Programs.Length and !this.IsAlive(this.Programs[i]))
				this.Bye(this.Programs[i])
			i--
		}
		if (A and A = this.Asked and !this.IsMenu and Now - A.Time > (A.Program.IsAllKeys ? T_InputHookManager.KeysAnswerTime : T_InputHookManager.AnswerTime))	;the next keys do not wait. Keys for a menu may wait, because they are held back; ShiftFunctions is asked first, so the text cannot be changed by another program in the meantime
			this.Ask(A.Item, A.Rest), this.Pump()
		if (this.Owner and !this.IsSending and Now - this.LastCommand > T_InputHookManager.WriteTime)	;typing is more important than a text which is not finished or a menu which is not confirmed
			this.CloseMenu(), this.Owner := "", this.Asked := "", this.Pump()
		for Program in this.Programs
			if (Program != this.Owner and Program.Pending.Length and Now - Program.Pending[1].Time > T_InputHookManager.SilentTime)
			{
				Program.IsSilent := true, Program.Pending := [], this.UpdateKeys()
				if (this.Asked and this.Asked.Program = Program)
					this.Ask(this.Asked.Item, this.Asked.Rest), this.Pump()
				this.Tell(Program.Name " does not answer, so it cannot change your texts now. You can type as usual.`n`nThis message disappears when it answers again. If it does not, please restart it.")
			}
		if (!this.Programs.Length and Now - this.EmptySince > this.EndTime)
			return this.Quit()
		this.CheckHook(Now)
		if (!this.Asked and !this.Owner)
			this.SetWatch(500)
	}

	CheckHook(Now)	;Windows removes a hook without any message if it was too slow. Then Windows knows about keys and mouse, but AutoHotkey does not.
	{
		if (Now - this.LastProbe > T_InputHookManager.ProbeTime and this.IdleSystem() < 2000 and this.IdleHook() > 7000)
			this.LastProbe := Now, this.ProbeSoon()
	}

	ProbeSoon()
	{
		SetTimer(this.ProbeFn, -1000)	;just after unlocking Windows is busy
	}

	Probe()	;sends a key which does not exist (E8) and checks if it was noticed
	{
		if (this.Asked or this.Owner)
			return this.ProbeSoon()
		this.IsProbed := false, SendLevel(this.Level), SendEvent("{vkE8}"), SendLevel(0), Sleep(200)
		if (!this.IsProbed)
			this.RestartHook()
	}

	RestartHook()	;the hook is now the first one in the queue of all programs, so the connected programs have to check their order
	{
		local Program
		InstallKeybdHook(true, true), InstallMouseHook(true, true), this.IsProbed := true
		for Program in this.Programs
			this.Post(Program, T_InputHookManager.Event.HookChanged)
	}

	; - - - - - - - - - - - - - - Windows: replaced in tests - - - - - - - - - - - - - -
	Now() => A_TickCount
	Foreground() => DllCall("GetForegroundWindow", "Ptr")
	IsAlive(Program) => DllCall("IsWindow", "Ptr", Program.Hwnd)
	IdleSystem() => A_TimeIdle
	IdleHook() => A_TimeIdlePhysical
	Quit() => ExitApp()
	SetWatch(Time) => SetTimer(this.WatchFn, Time)
	PumpMessages() => (Critical("Off"), Sleep(-1), Critical("On"))	;characters which wait in the queue of messages
	Post(Program, Kind, Seq := 0, Data := 0) => DllCall("PostMessageW", "Ptr", Program.Hwnd, "UInt", this.EventMessage, "Ptr", Kind | Seq << 8, "Ptr", Data)

	KeyCatcher(IsOn)	;hotkeys work only without Ctrl, Alt, Shift and Win, so e.g. Alt + Tab is never blocked
	{
		local Key, Char
		for Key, Char in Map("$Tab", "`t", "$Enter", "`n", "$NumpadEnter", "`n")
			if (IsOn or this.HasProp("IsCatcherReady"))
				Hotkey(Key, ObjBindMethod(this, "OnCaughtKey", Char), (IsOn ? "On" : "Off") " B T5 I" this.Level - 1)
		this.IsCatcherReady := true
	}

	IsDown(Vk) => DllCall("GetAsyncKeyState", "Int", Vk, "Short") & 0x8000

	CharOfKey(Key, IsShift)	;character of a key in the keyboard layout of the active window, "" if there is none
	{
		local State := Buffer(256, 0), Text := Buffer(20, 0)
		NumPut("UChar", IsShift ? 0x80 : 0, State, 0x10), NumPut("UChar", GetKeyState("CapsLock", "T") ? 1 : 0, State, 0x14)
		return DllCall("ToUnicodeEx", "UInt", Key & 0xFF, "UInt", Key >> 8, "Ptr", State, "Ptr", Text, "Int", 8, "UInt", 4, "Ptr", this.Layout()) = 1 ? StrGet(Text, 1, "UTF-16") : ""	;4: state of the keyboard is not changed
	}

	Layout()
	{
		local Layout := DllCall("GetKeyboardLayout", "UInt", DllCall("GetWindowThreadProcessId", "Ptr", DllCall("GetForegroundWindow", "Ptr"), "Ptr", 0, "UInt"), "Ptr")
		return Layout ? Layout : DllCall("GetKeyboardLayout", "UInt", 0, "Ptr")	;0: e.g. a console window
	}

	KeysFor(Text, Back := 0, IsUnicode := false)	;Text for the command Send. If the user holds Shift, it is not released, otherwise the next letter could be small: characters are sent as codes, which do not depend on Shift and Caps Lock
	{
		local Out := Back > 0 ? "{BackSpace " Back "}" : "", IsOther := false, Vk, Char, IsShift := this.IsShiftHeld() or this.IsDown(0x10)
		for Vk in [0x11, 0x12, 0x5B, 0x5C]	;Ctrl, Alt, Win have to be released, because Ctrl + Backspace erases a word
			IsOther := IsOther or this.IsDown(Vk)
		if (!IsUnicode and !Back and !IsShift and StrLen(Text) = 1 and Ord(Text) > 31 and !GetKeyState("CapsLock", "T") and DllCall("VkKeyScanExW", "UShort", Ord(Text), "Ptr", this.Layout(), "Short") >> 8 = 0)
			return "{Raw}" Text	;an ordinary key without Shift
		while (Text != "")
		{
			Char := SubStr(Text, 1, Ord(Text) > 0xFFFF ? 2 : 1), Text := SubStr(Text, StrLen(Char) + 1)
			switch Char
			{
				case "`n", "`r": Out .= "{Enter}"
				case "`t": Out .= "{Tab}"
				case Chr(27): Out .= "{Esc}"
				default: Out .= Format("{{}U+{:04X}{}}", Ord(Char))
			}
		}
		return (IsOther ? "" : "{Blind}") Out
	}

	Type(Mode, Level, Text)
	{
		this.IsSending := true, SendLevel(Level), SetKeyDelay(-1, -1)
		switch Mode
		{
			case "Event": SendEvent(Text)
			case "Play": SendPlay(Text)
			case "CapsLock": SetStoreCapsLockMode(false), SendEvent("{CapsLock}"), SetStoreCapsLockMode(true)
			default: SendInput(Text)
		}
		SendLevel(0), this.IsSending := false
	}

	Tell(Text)	;the active window stays active
	{
		local R := 0, B := 0, W := 0, H := 0
		this.HideTold(), this.Told := Gui("+AlwaysOnTop +ToolWindow", T_InputHookManager.Title), this.Told.SetFont("s10"), this.Told.AddText("w360", Text)
		this.Told.AddButton("w90", "OK").OnEvent("Click", (*) => this.HideTold())
		MonitorGetWorkArea(, , , &R, &B), this.Told.Show("Hide"), this.Told.GetPos(, , &W, &H), this.Told.Show("NoActivate x" R - W - 12 " y" B - H - 12)
	}

	HideTold()
	{
		if (this.Told)
			this.Told.Destroy(), this.Told := ""
	}
}
