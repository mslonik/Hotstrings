/*
	Purpose:	InputHookManager. Design: docs\InputHookManager.md.
			Step 1 (now): runs inside of Hotstrings. Step 2: separate program, common for Hotstrings and ShiftFunctions.
	Notes:	Keys go directly to the screen. They are held back only during a replacement of a text, so what is typed in the meantime cannot be mixed with it.
			Windows calls keyboard hooks of all programs one after another; the one which was started as the last gets each key as the first.
	License:	MIT
*/
#Requires AutoHotkey v2.0

class T_InputHookManager
{
	static EchoTime := 300, KeyTime := 40	;ms

	__New(OnForget)	;OnForget(): position of the cursor is not known any more
	{
		this.OnForget := OnForget, this.Holder := "", this.Window := 0, this.Echo := "", this.EchoEnd := 0, this.MinSendLevel := 1, this.IsCollecting := false, this.Visible := "", this.LastKey := 0
	}

	; - - - - - - - - - - - - - - when the key is on the screen - - - - - - - - - - - - - -
	;The application is informed about a key before the key has passed hooks of other programs. If a correction was sent at once, it would overtake the key.
	;Windows marks the key as pressed (GetAsyncKeyState) only after all hooks have finished.
	KeyDown(Vk)
	{
		this.LastKey := DllCall("GetAsyncKeyState", "Int", Vk, "Short") & 0x8000 ? 0 : Vk	;this call also clears the mark "was pressed" from the past
	}

	WaitForKey()	;returns when the last key is on the screen
	{
		local End := A_TickCount + T_InputHookManager.KeyTime
		while (this.LastKey and A_TickCount < End and !(DllCall("GetAsyncKeyState", "Int", this.LastKey, "Short") & 0x8001))
			DllCall("Sleep", "UInt", 1)
		this.LastKey := 0
	}

	; - - - - - - - - - - - - - - keys are held back - - - - - - - - - - - - - -
	Hold()
	{
		if (this.Holder != "")
			return
		this.Holder := InputHook("L0")
		this.Holder.VisibleNonText := true, this.Holder.BackspaceIsUndo := false, this.Holder.MinSendLevel := this.MinSendLevel
		this.Holder.Collected := "", this.Holder.OnChar := (Hook, Char) => Hook.Collected .= Char
		this.Holder.Start()
	}

	CollectVisible()	;characters pressed after the triggerstring, but before Hold(): they are on the screen already, so they have to be erased and written again
	{
		local Before := StrLen(this.Visible)
		this.IsCollecting := true, Critical("Off"), Sleep(-1), Critical("On"), this.IsCollecting := false
		return SubStr(this.Visible, Before + 1)
	}

	Release()	;returns text typed in the meantime, it is not on the screen yet
	{
		local Text := ""
		if (this.Holder = "")
			return ""
		Text := this.Drain(), this.Holder.Stop(), this.Holder := ""
		return Text
	}

	Drain()	;the next characters are still held back
	{
		local Text := "", Hook := this.Holder
		if (Hook = "")
			return ""
		Critical("Off"), Sleep(-1), Critical("On")	;characters which wait in the queue of messages
		Text := this.Visible Hook.Collected, this.Visible := "", Hook.Collected := ""
		return Text
	}

	; - - - - - - - - - - - - - - when the common text has to be forgotten - - - - - - - - - - - - - -
	WatchMouse(IsOn := true)	;keys which move the cursor are reported by InputHook of the application
	{
		local Key
		for Key in ["~*LButton", "~*RButton", "~*MButton"]
			Hotkey(Key, ObjBindMethod(this, "Forget"), IsOn ? "On" : "Off")
	}

	Forget(*) => (this.OnForget)()

	CheckWindow()	;to be called before each character
	{
		local Now := DllCall("GetForegroundWindow", "Ptr")
		if (Now != this.Window)
			this.Window := Now, this.Forget()
	}

	; - - - - - - - - - - - - - - ShiftFunctions is not connected yet - - - - - - - - - - - - - -
	;The last letter of a hotstring is sent through ShiftFunctions, so it can be changed into a diacritic. ShiftFunctions sends it again, and it must not be counted twice.
	ExpectEcho(Char) => (this.Echo := Char, this.EchoEnd := A_TickCount + T_InputHookManager.EchoTime)

	IsEcho(Char)
	{
		local Result := this.Echo != "" and this.Echo == Char and A_TickCount <= this.EchoEnd
		if (Result or A_TickCount > this.EchoEnd)
			this.Echo := ""
		return Result
	}
}
