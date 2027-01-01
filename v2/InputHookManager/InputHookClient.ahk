/*
	InputHookClient 1.3.0
	Purpose:	Connection of a program with InputHookManager. The program includes this file; InputHookManager.ahk has to be in the same folder.
	How to use:	Client := T_InputHookClient("My program", 2, {Char: MyChar, KeyDown: MyKeyDown, KeyUp: MyKeyUp, Forget: MyForget, Lost: MyLost, HookChanged: MyHookChanged, Problem: MyProblem})
			Client.Connect()
			MyChar(Char, IsMenu) is called for each character. To replace a text: Client.Begin(5), Client.Write("new text"), Client.End().
			HookChanged: the manager has just installed its keyboard hook (Client.HookTime). If another program with a hook has to be the first one, it should be restarted now.
			The manager is started if it is not running, and it closes itself after the last program.
	Executable:	Add this line to the main script: ;@Ahk2Exe-AddResource InputHookManager\InputHookManager.ahk, INPUTHOOKMANAGER.AHK
	License:	MIT, see LICENSE.
	Repository:	https://github.com/mslonik/InputHookManager
	Notes:	Save this file as UTF-8 with BOM.
*/
#Requires AutoHotkey v2.0

class T_InputHookClient
{
	static Version := "1.3.0", Title := "InputHookManager", Magic := 0x49484D31	;the same as in InputHookManager.ahk
	static Event := {Char: 1, KeyDown: 2, KeyUp: 3, Forget: 4, MenuChar: 5, Welcome: 6, HookChanged: 7, Closing: 8}
	static File := RegExReplace(A_LineFile, "[^\\]+$") "InputHookManager.ahk", Resource := "*INPUTHOOKMANAGER.AHK"
	static StartTime := 3000, WelcomeTime := 2000, CommandTime := 1000, KeepTime := 1000, OrderTime := 2500	;ms

	__New(Name, Position, On, Level := 1)	;Position: order of questions, ShiftFunctions = 1, Hotstrings = 2; 0 = the program only watches: KeyUp is called for each released key, nothing else. Level: texts sent by other scripts with a lower SendLevel are not read
	{
		this.Name := Name, this.Position := Position, this.On := On, this.Level := Level
		this.Manager := 0, this.IsWelcome := false, this.HookTime := 0, this.IsWriting := false, this.IsMenu := false, this.IsPaused := false, this.IsCatching := false, this.IsKeyCatching := false, this.OutLevel := "", this.Asked := 0
		this.Queue := [], this.IsRunning := false, this.LastStart := -T_InputHookClient.StartTime, this.Starts := 0, this.HelloTime := 0, this.IsTold := false, this.IsClosed := false
		this.Window := Gui("+ToolWindow", Name " (InputHookClient)"), this.Hwnd := this.Window.Hwnd, this.TickFn := ObjBindMethod(this, "Tick"), this.KeepFn := ObjBindMethod(this, "Keep"), this.IsOpen := "", this.AnswerMessage := T_InputHookClient.Message("Answer")
		OnMessage(T_InputHookClient.Message("Event"), ObjBindMethod(this, "OnEvent"), 30)
	}

	static Message(Name) => DllCall("RegisterWindowMessageW", "Str", "InputHookManager_" Name, "UInt")

	static Number(Version)	;"1.2.3" -> 1002003
	{
		local P := StrSplit(Version, ".")
		return P[1] * 1000000 + P[2] * 1000 + P[3]
	}

	; - - - - - - - - - - - - - - connection - - - - - - - - - - - - - -
	Prepare()	;optional: starts the manager when the program is still loading its data, so Connect() does not have to wait for it
	{
		if (!DllCall("FindWindowW", "Ptr", 0, "Str", T_InputHookClient.Title, "Ptr"))
			this.RunManager()
	}

	Connect(Time := 5000)	;returns true if the manager answered. Later it is checked every second, and the manager is started again if necessary
	{
		local End := A_TickCount + Time
		DllCall("SetPropW", "Ptr", A_ScriptHwnd, "Str", T_InputHookClient.Title, "Ptr", 1), SetTimer(this.TickFn, 1000)
		while (!this.IsWelcome and A_TickCount < End)
			this.Tick(), Sleep(20)
		return this.IsWelcome
	}

	static IsUsedBy(Hwnd) => DllCall("GetPropW", "Ptr", Hwnd, "Str", T_InputHookClient.Title, "Ptr") = 1	;Hwnd: main window of another AutoHotkey program

	static MakeFirst()	;a program which is not connected has just installed its own keyboard hook: the manager has to get each key before it
	{
		local Hwnd := DllCall("FindWindowW", "Ptr", 0, "Str", T_InputHookClient.Title, "Ptr")
		return Hwnd ? DllCall("PostMessageW", "Ptr", Hwnd, "UInt", T_InputHookClient.Message("First"), "Ptr", 0, "Ptr", 0) : 0
	}

	Tick()
	{
		local Hwnd, Version
		if (this.IsClosed)
			return
		if (this.Manager and DllCall("IsWindow", "Ptr", this.Manager) and DllCall("IsHungAppWindow", "Ptr", this.Manager))	;for 5 s; it could hold keys back
			this.Kill()
		if (this.Manager and !DllCall("IsWindow", "Ptr", this.Manager))
			this.Lose()
		if (this.Manager)
		{
			SetTimer(this.TickFn, 1000)
			if (!this.IsWelcome and A_TickCount - this.HelloTime > T_InputHookClient.WelcomeTime)
				this.TellAboutRights()
			return
		}
		if (!Hwnd := DllCall("FindWindowW", "Ptr", 0, "Str", T_InputHookClient.Title, "Ptr"))
			return this.RunManager()
		if (!DllCall("SendMessageTimeoutW", "Ptr", Hwnd, "UInt", T_InputHookClient.Message("Version"), "Ptr", 0, "Ptr", 0, "UInt", 2, "UInt", 500, "Ptr*", &Version := 0))
			return A_LastError = 5 ? this.TellAboutRights() : 0	;5 = access denied
		if (!Version)	;the manager is just starting
			return
		if (Version < T_InputHookClient.Number(T_InputHookClient.Version))	;the running one comes from an older program
			return DllCall("PostMessageW", "Ptr", Hwnd, "UInt", T_InputHookClient.Message("Quit"), "Ptr", 0, "Ptr", 0)
		this.Manager := Hwnd, this.HelloTime := A_TickCount
		if (this.Command("Hello", this.Position, this.Level, this.Name) != 1)
			this.Manager := 0
		else if (this.OutLevel != "")
			this.Command("Keys", 1, this.OutLevel)
	}

	RunManager()
	{
		if (A_TickCount - this.LastStart < T_InputHookClient.StartTime)
			return
		if (++this.Starts > 3)
			this.Tell("InputHookManager could not be started:`n" (A_IsCompiled ? A_ScriptFullPath : T_InputHookClient.File))
		this.LastStart := A_TickCount
		try
			this.Start()
	}

	Start() => Run(A_IsCompiled ? '"' A_ScriptFullPath '" /script ' T_InputHookClient.Resource : '"' A_AhkPath '" "' T_InputHookClient.File '"')

	TellAboutRights() => this.Tell("InputHookManager and " this.Name " cannot talk to each other. Both programs have to run with the same rights: start both as administrator or none of them.")

	Tell(Text)	;only once
	{
		if (!this.IsTold)
			this.IsTold := true, this.Call("Problem", Text)
	}

	Lose()	;the manager was closed
	{
		this.Manager := 0, this.IsWelcome := false, this.IsWriting := false, this.IsMenu := false, this.IsCatching := false, this.IsKeyCatching := false, this.Asked := 0, this.Queue := []
		SetTimer(this.TickFn, 50), this.Call("Lost")
	}

	Kill()
	{
		local Pid := 0
		DllCall("GetWindowThreadProcessId", "Ptr", this.Manager, "UInt*", &Pid)
		if (Pid)
			ProcessClose(Pid), ProcessWaitClose(Pid, 1)
	}

	Close()	;to be called at the end of the program
	{
		this.IsClosed := true, SetTimer(this.TickFn, 0)
		if (this.Manager)
			this.Command("Bye"), this.Manager := 0, this.IsWelcome := false
	}

	; - - - - - - - - - - - - - - events - - - - - - - - - - - - - -
	Call(Name, Values*)	;functions which are not necessary may be left out
	{
		if (this.On.HasOwnProp(Name))
			this.On.%Name%.Call(Values*)
	}

	OnEvent(W, L, Msg, Hwnd)	;posted messages: they wait when the program is busy, none of them is lost
	{
		local Kind := W & 0xFF, Seq := W >> 8, E
		if (Hwnd != this.Hwnd)
			return
		if (this.Service(Kind))
			return 0
		if (this.IsPaused)
		{
			this.Reply(Seq)
			return 0
		}
		this.Queue.Push([Kind, Seq, L])
		if (this.IsRunning)	;this function interrupted itself
			return 0
		this.IsRunning := true
		try
			while (this.Queue.Length)
				E := this.Queue.RemoveAt(1), this.Handle(E[1], E[2], E[3])
		finally
			this.IsRunning := false
		return 0
	}

	Service(Kind)	;events which concern only the connection
	{
		static E := T_InputHookClient.Event
		switch Kind
		{
			case E.Welcome: this.IsWelcome := true, this.Starts := 0, this.HookTime := this.Started(), this.Call("HookChanged")
			case E.HookChanged: this.HookTime := T_InputHookClient.TimeNow(), this.Call("HookChanged")
			case E.Closing: SetTimer(this.TickFn, 100)
			default: return false
		}
		return true
	}

	Handle(Kind, Seq, Data)
	{
		static E := T_InputHookClient.Event
		this.Asked := Seq
		try
			if (!this.IsPaused and !(this.IsMenu and Kind = E.Char))	;typed before the menu was displayed: it comes once more as a key for the menu
				switch Kind
				{
					case E.Char, E.MenuChar: this.Call("Char", T_InputHookClient.Unpack(Data), Kind = E.MenuChar)
					case E.KeyDown: this.Call("KeyDown", Data & 0xFF, Data >> 8 & 0xFFFF, Data >> 24 & 1)
					case E.KeyUp: this.Call("KeyUp", Data & 0xFF, Data >> 8 & 0xFFFF)
					case E.Forget: this.Call("Forget")
				}
		finally
			this.Answer()
	}

	Answer()	;"nothing to do"; to be called as early as possible, because the manager waits for it with the next character
	{
		local Seq := this.Asked
		this.Asked := 0, this.Reply(Seq)
	}

	Reply(Seq)
	{
		if (Seq and this.Manager)
			DllCall("PostMessageW", "Ptr", this.Manager, "UInt", this.AnswerMessage, "Ptr", this.Hwnd, "Ptr", Seq)
	}

	static Unpack(Data)	;1 or 2 units of UTF-16
	{
		local B := Buffer(6, 0)
		NumPut("UInt", Data & 0xFFFFFFFF, B)
		return StrGet(B, "UTF-16")
	}

	; - - - - - - - - - - - - - - replacement of a text - - - - - - - - - - - - - -
	Begin(Back := 0)	;keys are held back until End(); Back characters are erased. Returns 1 = done, 2 = refused (too late, the next characters are already on the screen), 0 = the manager is not running
	{
		local Seq := this.Asked, R
		if (this.IsWriting)
			return Back ? this.Write("{BackSpace " Back "}") : 1
		this.Asked := 0, R := this.Command("Begin", Seq, Back), this.IsWriting := R = 1
		if (R = 1)
			this.IsMenu := false
		return R
	}

	Write(Text, Mode := "Input", Level := 0) => this.Command("Write", Mode, Level, Text)	;Mode: Input, Event, Play, CapsLock; the same format as for the command Send. Returns 1 when it is written

	Change(Back, Text, Keys := "")	;Begin, Write and End in one order, only as an answer to Char or to KeyUp of Shift: Back last characters, including the present one, are replaced with Text. Programs which are asked later get the new text. Keys: what has to be pressed if it is not the same, e.g. +{Enter}. Returns 1 = done, 2 = refused, 0 = the manager is not running
	{
		local Seq := this.Asked
		this.Asked := 0
		return Seq ? this.Command("Change", Seq, Back, (Keys = "" ? "" : Keys Chr(31)) Text) : 2
	}

	Catch(IsOn)	;the next character is held back until this program answers, so it can be changed before it is displayed
	{
		if (IsOn != this.IsCatching)
			this.IsCatching := IsOn, this.Command("Catch", IsOn ? 1 : 0)
	}

	CatchKeys(IsOn)	;Tab and Enter are held back until this program answers: to be switched on only if the present text together with one of them is a triggerstring. Otherwise Tab would move to the next field, and Enter would send a message, before the text is replaced
	{
		if (IsOn != this.IsKeyCatching)
			this.IsKeyCatching := IsOn, this.Command("CatchKeys", IsOn ? 1 : 0)
	}

	WatchKeys(OutLevel := 0)	;KeyDown and KeyUp are called for all keys, not only for those which move the cursor. OutLevel: SendLevel used by Change()
	{
		this.OutLevel := OutLevel
		if (this.Manager)
			this.Command("Keys", 1, OutLevel)
	}

	Menu(IsOpen)	;characters are not displayed, they come one by one as MyChar(Char, true) until Begin() or End(). IsOpen() returns true as long as the menu is displayed
	{
		this.IsMenu := this.Command("Menu") = 1, this.IsWriting := false, this.IsOpen := IsOpen
		if (this.IsMenu)
			SetTimer(this.KeepFn, T_InputHookClient.KeepTime)
	}

	Keep()	;the manager releases keys if the menu is not confirmed for 3 s
	{
		if (!this.IsMenu)
			SetTimer(this.KeepFn, 0)
		else if ((this.IsOpen)())
			this.Command("Keep") = 1 ? 0 : this.Command("Menu")	;released in the meantime, because this program was busy too long
		else
			this.End()
	}

	End()
	{
		if (this.IsWriting or this.IsMenu)
			this.IsWriting := false, this.IsMenu := false, this.Command("End")
	}

	SetLevel(Level) => (this.Level := Level, this.Command("Level", Level))

	Command(Name, A := "", B := "", Text := "")	;returns 0 if the manager is not running
	{
		local R := "", End := A_TickCount + T_InputHookClient.CommandTime
		while (this.Manager and (R := this.Order(Name "|" A "|" B "|" Text)) = 0 and A_TickCount < End)
			Sleep(5)	;the manager is just writing something else
		return R = "" and this.Manager ? this.WaitUntilWritten() : R = "" ? 0 : R
	}

	Order(Line)	;one attempt; returns "" if there was no answer in time
	{
		local Data := Buffer(3 * A_PtrSize, 0), R := 0
		NumPut("UPtr", T_InputHookClient.Magic, "UPtr", StrLen(Line) * 2, "Ptr", StrPtr(Line), Data)
		return DllCall("SendMessageTimeoutW", "Ptr", this.Manager, "UInt", 0x4A, "Ptr", this.Hwnd, "Ptr", Data, "UInt", 2, "UInt", T_InputHookClient.OrderTime, "Ptr*", &R) ? R : ""	;2: do not wait if it is hung
	}

	WaitUntilWritten()	;A long text may take more time than the limit. The manager answers simple questions when it is writing. Returns 1 when it is ready; the text must not be written again. A manager which does not answer at all could hold keys back for ever, so it is closed
	{
		loop
		{
			if (!DllCall("IsWindow", "Ptr", this.Manager))
				return 0
			if (!DllCall("SendMessageTimeoutW", "Ptr", this.Manager, "UInt", T_InputHookClient.Message("Version"), "Ptr", 0, "Ptr", 0, "UInt", 2, "UInt", T_InputHookClient.OrderTime, "Ptr*", 0))
			{
				this.Kill()
				return 0
			}
			if (this.Order("Ready|||") = 1)
				return 1
			Sleep(50)
		}
	}

	; - - - - - - - - - - - - - - time of the hook - - - - - - - - - - - - - -
	Started()	;start of the manager, as in GetProcessTimes; 0 if unknown
	{
		local Pid := 0, h, Time := 0, x := 0
		DllCall("GetWindowThreadProcessId", "Ptr", this.Manager, "UInt*", &Pid)
		if (h := DllCall("OpenProcess", "UInt", 0x1000, "Int", 0, "UInt", Pid, "Ptr"))
			DllCall("GetProcessTimes", "Ptr", h, "Int64*", &Time, "Int64*", &x, "Int64*", &x, "Int64*", &x), DllCall("CloseHandle", "Ptr", h)
		return Time
	}

	static TimeNow() => (DllCall("GetSystemTimeAsFileTime", "Int64*", &Time := 0), Time)
}
