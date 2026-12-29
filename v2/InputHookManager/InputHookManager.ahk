/*
	InputHookManager 1.0.0
	Purpose:	The only program which reads the keyboard for connected programs, e.g. Hotstrings. It asks them about each character, holds keys back during a replacement of a text, and writes the new text.
	How to run:	It is started and closed automatically by connected programs, see InputHookClient.ahk. There is no icon and there are no settings.
	Safety:	Keys go directly to the screen, corrections follow. If this program or a connected one stops working, ordinary typing works.
			Keys are held back only when a text is being replaced or a menu is displayed, and only as long as the connected program works.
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
	static Version := "1.0.0", Title := "InputHookManager", Magic := 0x49484D31	;number of the protocol: "IHM1"
	static Event := {Char: 1, KeyDown: 2, KeyUp: 3, Forget: 4, MenuChar: 5, Welcome: 6, HookChanged: 7, Closing: 8}
	static AnswerTime := 100, WriteTime := 3000, KeyTime := 40, SilentTime := 5000, EndTime := 5000, StartTime := 15000, ProbeTime := 60000	;ms
	static WatchedKeys := Map(0x08, 1, 0xA0, 1, 0xA1, 1, 0x25, 1, 0x26, 1, 0x27, 1, 0x28, 1, 0x24, 1, 0x23, 1, 0x21, 1, 0x22, 1, 0x2D, 1, 0x2E, 1, 0x1B, 1)	;Backspace, Shifts, arrows, Home, End, PgUp, PgDn, Insert, Delete, Esc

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
		this.Hook := "", this.Holder := "", this.Level := 1, this.LastKey := 0, this.Active := 0, this.IsPumping := false, this.IsSending := false
		this.EmptySince := this.Now(), this.EndTime := T_InputHookManager.StartTime, this.IsProbed := true, this.LastProbe := 0, this.Told := ""
	}

	Open()
	{
		this.Window := Gui("+ToolWindow", T_InputHookManager.Title), this.EventMessage := T_InputHookManager.Message("Event"), this.WatchFn := ObjBindMethod(this, "Watch"), this.ProbeFn := ObjBindMethod(this, "Probe")
		OnMessage(0x4A, ObjBindMethod(this, "OnCopyData"), 5)
		OnMessage(T_InputHookManager.Message("Answer"), ObjBindMethod(this, "OnAnswer"), 5)
		OnMessage(T_InputHookManager.Message("Version"), (*) => T_InputHookManager.Number(T_InputHookManager.Version))	;these two do not depend on the protocol
		OnMessage(T_InputHookManager.Message("Quit"), (*) => (SetTimer(() => ExitApp(), -1), 1))
		this.StartHook()
		DllCall("wtsapi32\WTSRegisterSessionNotification", "Ptr", this.Window.Hwnd, "UInt", 0)
		OnMessage(0x2B1, (W, *) => W = 8 or W = 1 or W = 3 ? this.ProbeSoon() : "")	;Windows was unlocked, connected
		OnMessage(0x218, (W, *) => W = 7 or W = 0x12 ? this.ProbeSoon() : "")		;end of sleep
		OnExit((*) => this.Close())
		SetTimer(this.WatchFn, 500)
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
			H.KeyOpt("{Backspace}", "NS")
		else
			H.KeyOpt("{All}", "N")
		return H
	}

	OnHookEnd(Hook)	;the holder is full
	{
		if (Hook.EndReason = "Max" and !Hook.IsClosed)
			Hook.Start(), Hook.Count := 0
	}

	OnChar(Hook, Char)	;the character goes to the screen
	{
		Critical("On")
		this.CheckWindow()
		this.Queue.Push({Kind: T_InputHookManager.Event.Char, Data: T_InputHookManager.Pack(Char), Held: false, IsKnown: false}), this.Pump()
	}

	OnKeyDown(Hook, Vk, Sc)
	{
		Critical("On")
		if (Vk = 0xE8)	;see Probe()
			return this.IsProbed := true
		this.LastKey := DllCall("GetAsyncKeyState", "Int", Vk, "Short") & 0x8000 ? 0 : Vk	;this call also clears the mark "was pressed" from the past, see WaitForKey()
		if (T_InputHookManager.WatchedKeys.Has(Vk))
		{
			if (Vk = 0xA0 or Vk = 0xA1)
				Sleep(1)	;the physical state is set a moment later
			this.Queue.Push({Kind: T_InputHookManager.Event.KeyDown, Data: Vk | Sc << 8 | (GetKeyState(GetKeyName(Format("vk{:x}sc{:x}", Vk, Sc)), "P") ? 1 : 0) << 24, Held: false, IsKnown: false}), this.Pump()
		}
	}

	OnKeyUp(Hook, Vk, Sc)
	{
		Critical("On")
		if (Vk = 0x08 or Vk = 0xA0 or Vk = 0xA1)
			this.Queue.Push({Kind: T_InputHookManager.Event.KeyUp, Data: Vk | Sc << 8, Held: false, IsKnown: false}), this.Pump()
	}

	OnHeldChar(Hook, Char)	;the character was blocked
	{
		Critical("On")
		if (Hook.IsClosed)
			return
		Hook.Count += StrLen(Char), this.AddHeld(Char)
	}

	OnHeldKeyDown(Hook, Vk, Sc) => (Critical("On"), this.Queue.Push({Kind: T_InputHookManager.Event.KeyDown, Data: Vk | Sc << 8, Held: true, IsKnown: false}), this.Pump())
	OnHeldKeyUp(Hook, Vk, Sc) => (Critical("On"), this.Queue.Push({Kind: T_InputHookManager.Event.KeyUp, Data: Vk | Sc << 8, Held: false, IsKnown: false}), this.Pump())

	AddHeld(Char)
	{
		this.Queue.Push({Kind: T_InputHookManager.Event.Char, Data: T_InputHookManager.Pack(Char), Held: true, IsKnown: false}), this.Pump()
	}

	OnMouse(*) => (Critical("On"), this.Forget())

	Forget() => (this.Queue.Push({Kind: T_InputHookManager.Event.Forget, Data: 0, Held: false, IsKnown: false}), this.Pump())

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
					this.Ask(Item, [this.Owner])
				continue
			}
			if (Item.Held)
				this.WriteItem(Item)
			if (Item.IsKnown)	;programs got it before it was erased and written again
				continue
			if (Item.Kind = T_InputHookManager.Event.Char)
				this.Ask(Item, this.Programs.Clone())
			else
				for Program in this.Programs
					if (!Program.IsSilent and this.Post(Program, Item.Kind, 0, Item.Data) and Program.Pending.Length)
						Program.Pending.Push({Seq: 0, Time: this.Now(), Item: Item})
		}
		this.IsPumping := false
		if (this.Holder and !this.Queue.Length and !this.Asked and !this.Owner)
			this.Release()
	}

	Ask(Item, Rest)	;Rest: programs which were not asked yet, in fixed order
	{
		local Program
		this.Asked := ""
		while (Rest.Length)
		{
			Program := Rest.RemoveAt(1)
			if (Program.IsSilent)
				continue
			this.Seq := this.Seq >= 0xFFFFFF ? 1 : this.Seq + 1
			if (!this.Post(Program, this.IsMenu ? T_InputHookManager.Event.MenuChar : T_InputHookManager.Event.Char, this.Seq, Item.Data))
				continue
			Program.Pending.Push({Seq: this.Seq, Time: this.Now(), Item: Item})
			if (this.IsMenu or Program.Pending.Length = 1)	;otherwise the program is busy: it gets everything what is typed, but nobody waits for it
			{
				this.Asked := {Program: Program, Seq: this.Seq, Time: this.Now(), Item: Item, Rest: Rest}
				return this.SetWatch(25)
			}
		}
		this.SetWatch(25)
	}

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
		Program.IsSilent := false, this.Post(Program, T_InputHookManager.Event.Forget), this.HideTold()	;it did not get some characters
	}

	; - - - - - - - - - - - - - - keys are held back - - - - - - - - - - - - - -
	Hold()
	{
		if (this.Holder)
			return
		this.Holder := this.NewHook(true), this.Holder.Count := 0, this.Holder.IsClosed := false, this.Holder.Start()
	}

	Release()
	{
		local Hook := this.Holder, Rest := ""
		this.PumpMessages()
		if (this.Queue.Length or this.Asked or this.Owner or !this.Holder)	;something came in the meantime
			return this.Pump()
		this.Holder := "", Hook.Stop(), Rest := SubStr(Hook.Input, Hook.Count + 1), Hook.IsClosed := true	;Rest: blocked, but not reported yet
		loop parse, Rest
			this.AddHeld(A_LoopField)
	}

	WriteItem(Item)	;the key was blocked, now it goes to the screen
	{
		if (Item.Kind = T_InputHookManager.Event.Char)
			this.Hold(), this.Type("Input", 0, Item.Data = 27 ? "{Esc}" : "{Raw}" T_InputHookManager.Unpack(Item.Data))
		else if (Item.Kind = T_InputHookManager.Event.KeyDown)
			this.Hold(), this.Type("Input", 0, "{Blind}{BackSpace}")
	}

	TakeVisible(Late)	;Keys pressed after the triggerstring are on the screen already. They are erased together with it and written again after the new text. Late: those which the program already has. Returns the additional number of Backspaces
	{
		local Item, Entry, n := 0, i := Late.Length
		while (i > 0)
			Item := Late[i--].Item, this.Queue.InsertAt(1, {Kind: Item.Kind, Data: Item.Data, Held: false, IsKnown: true})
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
		this.LastKey := 0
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
			return this.SetLevel(Integer(P[2]))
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
		local Old := this.Find(Hwnd), Index := 1, Program := {Hwnd: Hwnd, Name: Name, Position: Position, Pending: [], IsSilent: false}	;Pending: events without an answer
		if (Old)
			this.Bye(Old)
		while (Index <= this.Programs.Length and this.Programs[Index].Position <= Position)
			Index++
		this.Programs.InsertAt(Index, Program), this.SetLevel(Level), this.Post(Program, T_InputHookManager.Event.Welcome, 0, T_InputHookManager.Number(T_InputHookManager.Version))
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
		if (Program.IsSilent)
			this.HideTold()
		if (!this.Programs.Length)
			this.EmptySince := this.Now(), this.EndTime := T_InputHookManager.EndTime
		if (this.Owner = Program)
			this.Owner := "", this.IsMenu := false
		if (this.Asked and this.Asked.Program = Program)
			this.Ask(this.Asked.Item, this.Asked.Rest)
		this.Pump()
		return 1
	}

	Begin(Program, Seq, Back)	;keys are held back from now on; Back characters are erased. Seq = number of the answered question, 0 = the program begins on its own (undo, menu)
	{
		local IsNew := !this.Owner, Late := Seq ? this.Answered(Program, Seq) : []
		if (IsNew and !IsObject(Late))	;too late, the program was already disconnected
			return 2
		if (this.Asked and this.Asked.Program = Program)
			this.Asked := ""
		this.Owner := Program, this.IsMenu := false, this.LastCommand := this.Now(), this.SetWatch(25), this.Hold()
		if (IsNew)
		{
			this.PumpMessages()
			if (Seq and this.WasMoved(Late))
			{
				this.Owner := "", this.Pump()
				return 2
			}
			Back += this.TakeVisible(Late)
		}
		this.WaitForKey()
		if (Back > 0)
			this.Type("Input", 0, "{BackSpace " Back "}")
		return 1
	}

	Menu(Program)	;the menu is displayed: characters choose its position until Begin or End
	{
		local Item
		for Item in this.Queue
			Item.IsKnown := false	;the program does not use them as an ordinary text
		this.Owner := Program, this.IsMenu := true, this.SetWatch(25), this.Hold(), this.Pump()
	}

	End(Program)
	{
		if (this.Owner != Program)
			return
		if (this.IsMenu)
			this.Asked := ""
		this.Owner := "", this.IsMenu := false, this.Pump()
	}

	SetLevel(Level)
	{
		this.Level := Max(1, Level)	;0: this program would read its own texts
		if (this.Hook)
			this.Hook.MinSendLevel := this.Level
		return 1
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
		if (A and A = this.Asked and !this.IsMenu and Now - A.Time > T_InputHookManager.AnswerTime)	;the next keys do not wait. Keys for a menu may wait, because they are held back
			this.Ask(A.Item, A.Rest), this.Pump()
		if (this.Owner and !this.IsSending and Now - this.LastCommand > T_InputHookManager.WriteTime)	;typing is more important than a text which is not finished or a menu which is not confirmed
			this.Owner := "", this.IsMenu := false, this.Asked := "", this.Pump()
		for Program in this.Programs
			if (Program != this.Owner and Program.Pending.Length and Now - Program.Pending[1].Time > T_InputHookManager.SilentTime)
			{
				Program.IsSilent := true, Program.Pending := []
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
