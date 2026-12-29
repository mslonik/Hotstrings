/*
	Purpose:	Commands of AutoHotkey 1.1 which behave in a different way in v2: order of parameters, ErrorLevel, end of lines, missing windows.
	Notes:	Instead of an exception V1_ErrorLevel is set, because the code of Hotstrings checks it. New code should use functions of v2 directly.
*/
#Requires AutoHotkey v2.0

global V1_ErrorLevel := 0, V1_MsgResult := "", V1_Pid := 0

V1_Try(Fn, OnFail := "")	;runs Fn and sets V1_ErrorLevel
{
	global V1_ErrorLevel
	local Result
	try
	{
		Result := Fn()
		V1_ErrorLevel := 0
		return Result
	}
	catch as e
	{
		V1_ErrorLevel := 1
		return OnFail
	}
}

V1_MsgBox(Options := "", Title := "", Text := "", Timeout := "")	;order of parameters as in v1
{
	global V1_MsgResult := MsgBox(Text, Title = "" ? A_ScriptName : Title, (Options = "" ? 0 : Options) (Timeout = "" ? "" : " T" Timeout))
	return V1_MsgResult
}

V1_TrayTip(Title := "", Text := "", Seconds := "", Options := "")
{
	TrayTip(Text = "" and Title != "" ? " " : Text, Title, Options = "" ? 0 : Options)
}

; - - - - - - - - - - - - - - files - - - - - - - - - - - - - -
V1_IniRead(File, Section := unset, Key := unset, Default := "ERROR")
{
	local Value
	Default := Trim(Default)
	if (!IsSet(Key))	;content of the whole section
		return V1_Try(() => IniRead(File, Section?), "")
	Value := V1_Try(() => IniRead(File, Section, Key, Default), Default)
	return Value
}
V1_IniWrite(Value, File, Section, Key := unset) => V1_Try(() => IniWrite(Value, File, Section, Key?))
V1_IniDelete(File, Section, Key := unset) => V1_Try(() => IniDelete(File, Section, Key?))

V1_FileAppend(Text := "", File := "", Encoding := unset)	;`n is saved as `r`n, but `r`n is not changed
{
	return V1_Try(() => FileAppend(Text, File, "`n" (IsSet(Encoding) ? " " Encoding : "")))
}

V1_FileRead(File)
{
	local M
	if (RegExMatch(File, "i)^\*P(\d+)\s+(.*)$", &M))
		return V1_Try(() => FileRead(M[2], "CP" M[1]), "")
	return V1_Try(() => FileRead(File, V1_Encoding(File)), "")
}

V1_Encoding(File)	;v2 uses A_FileEncoding (here UTF-16) also for files which begin with BOM of UTF-8
{
	local B := FileRead(File, "RAW m3")
	if (B.Size >= 3 and NumGet(B, 0, "UShort") = 0xBBEF and NumGet(B, 2, "UChar") = 0xBF)
		return "UTF-8"
	return B.Size >= 2 and NumGet(B, 0, "UShort") = 0xFEFF ? "UTF-16" : A_FileEncoding
}

V1_FileReadLine(File, Number)
{
	loop parse, V1_FileRead(File), "`n", "`r"
		if (A_Index = Number)
		{
			global V1_ErrorLevel := 0
			return A_LoopField
		}
	global V1_ErrorLevel := 1
	return ""
}

V1_FileDelete(Pattern) => V1_Try(() => FileDelete(Pattern))
V1_FileCopy(From, To, Overwrite := 0) => V1_Try(() => FileCopy(From, To, Overwrite))
V1_FileMove(From, To, Overwrite := 0) => V1_Try(() => FileMove(From, To, Overwrite))
V1_FileCreateDir(Path) => V1_Try(() => DirCreate(Path))
V1_URLDownloadToFile(Url, File) => V1_Try(() => Download(Url, File))

V1_FileCreateShortcut(Target, LinkFile, WorkingDir := "", Args := "", Description := "", IconFile := "", ShortcutKey := "", IconNumber := "", RunState := "")
{
	return V1_Try(() => FileCreateShortcut(Target, LinkFile, WorkingDir, Args, Description, IconFile, ShortcutKey, IconNumber = "" ? unset : IconNumber, RunState = "" ? 1 : RunState))
}

V1_FileSelectFile(Options := "", Root := "", Title := "", Filter := "")
{
	local File := V1_Try(() => FileSelect(Options, Root, Title, V1_Filter(Filter)), "")
	if (File = "")	;cancelled
		global V1_ErrorLevel := 1
	return File
}

V1_Filter(Filter)	;v2 requires the form: description (*.a; *.b)
{
	Filter := RTrim(Filter, "] ")
	return Filter = "" or InStr(Filter, "(") ? Filter : "(" Filter ")"
}

; - - - - - - - - - - - - - - processes - - - - - - - - - - - - - -
V1_Run(Target, Dir := "", Options := "")
{
	global V1_ErrorLevel, V1_Pid := 0
	local Quiet := InStr(Options, "UseErrorLevel"), Pid := 0
	Options := Trim(StrReplace(Options, "UseErrorLevel", ""))
	try
	{
		Run(Target, Dir, Options, &Pid)
		V1_ErrorLevel := 0, V1_Pid := Pid
	}
	catch as e
	{
		V1_ErrorLevel := "ERROR"
		if (!Quiet)
			throw e
	}
}

V1_RunWait(Target, Dir := "", Options := "")
{
	global V1_ErrorLevel
	try
		V1_ErrorLevel := RunWait(Target, Dir, Trim(StrReplace(Options, "UseErrorLevel", "")))
	catch
		V1_ErrorLevel := "ERROR"
}

V1_Process(Command, Name)
{
	global V1_ErrorLevel := Command = "Exist" ? ProcessExist(Name) : Command = "Close" ? ProcessClose(Name) : 0
}

; - - - - - - - - - - - - - - windows and controls - - - - - - - - - - - - - -
V1_WinGetPos(Title := "", Text := "", *)	;empty values if window does not exist
{
	local X := "", Y := "", W := "", H := ""
	try
		WinGetPos(&X, &Y, &W, &H, Title = "" ? "A" : Title, Text)
	if (Title = "A" and !IsSet(X))	;there may be no active window at all; it is used only to place other windows, so take the screen
		X := 0, Y := 0, W := A_ScreenWidth, H := A_ScreenHeight
	return {X: X ?? "", Y: Y ?? "", W: W ?? "", H: H ?? ""}	;after an error variables are not assigned
}

V1_ControlGetPos(Control := "", Title := "", *)
{
	local X := "", Y := "", W := "", H := "", Hwnd, WinX, WinY
	try	;in v1 position is counted from the outer corner of the window, in v2 from its client area
	{
		Hwnd := Control = "" ? Integer(RegExReplace(Title, "i)^ahk_id\s*")) : ControlGetHwnd(Control, Title)
		WinGetPos(&X, &Y, &W, &H, Hwnd)
		WinGetPos(&WinX, &WinY, , , DllCall("GetAncestor", "Ptr", Hwnd, "UInt", 2, "Ptr"))
		X -= WinX, Y -= WinY
	}
	return {X: X ?? "", Y: Y ?? "", W: W ?? "", H: H ?? ""}	;after an error variables are not assigned
}

V1_Target(Control, Title, &C, &T)	;in v1 "ahk_id" of a control was given as a title and the first parameter was empty
{
	if (Control = "" and RegExMatch(Title, "i)^ahk_id\s*(\d+)$", &C))
		C := Integer(C[1]), T := ""
	else
		C := Control, T := Title
}

V1_ControlTarget(Control, Title, &C, &T)	;as V1_Target, but without name of control the first control of the window is used, as v1 did. Does not apply to SendMessage
{
	local Hwnd := 0, Child := 0
	V1_Target(Control, Title, &C, &T)
	if (Control != "")
		return
	try
		Hwnd := C = "" ? WinGetID(T) : C
	if (Hwnd and !(DllCall("GetWindowLong", "Ptr", Hwnd, "Int", -16, "UInt") & 0x40000000))	;GWL_STYLE, WS_CHILD: it is a window, not a control
		Child := DllCall("GetWindow", "Ptr", Hwnd, "UInt", 5, "Ptr")	;GW_CHILD
	if (Child)
		C := Child, T := ""
}

V1_ControlGet(Command, Value := "", Control := "", Title := "", *)
{
	local C, T
	V1_ControlTarget(Control, Title, &C, &T)
	return V1_Try(Get, "")
	Get()
	{
		local Text := "", Item
		switch Command
		{
			case "List":
				for Item in ControlGetItems(C, T)
					Text .= (A_Index > 1 ? "`n" : "") Item
				return Text
			case "CurrentCol": return EditGetCurrentCol(C, T)
			case "Line": return EditGetLine(Integer(Value), C, T)
			case "Hwnd": return ControlGetHwnd(C, T)
			case "Choice": return ControlGetChoice(C, T)
		}
		throw ValueError("Unknown ControlGet command", -1, Command)
	}
}

V1_ControlSend(Control := "", Keys := "", Title := "", *)
{
	local C, T
	V1_ControlTarget(Control, Title, &C, &T)
	V1_Try(() => ControlSend(Keys, C = "" ? unset : C, T))
}

V1_ControlSetText(Control := "", Text := "", Title := "", *)
{
	local C, T
	V1_ControlTarget(Control, Title, &C, &T)
	V1_Try(() => ControlSetText(Text, C = "" ? unset : C, T))
}

V1_SendMessage(Msg, wParam := 0, lParam := 0, Control := "", Title := "", *)	;reply is in V1_ErrorLevel
{
	global V1_ErrorLevel
	local C, T
	V1_Target(Control, Title, &C, &T)
	try
		V1_ErrorLevel := SendMessage(Msg, wParam = "" ? 0 : wParam, lParam = "" ? 0 : lParam, C = "" ? unset : C, T)
	catch
		V1_ErrorLevel := "FAIL"
}

V1_WinGet(Command, Title := "", *)
{
	switch Command
	{
		case "ID": return WinExist(Title) ? WinExist(Title) : ""
		case "MinMax": return V1_Try(() => WinGetMinMax(Title), "")
		case "PID": return V1_Try(() => WinGetPID(Title), "")
		case "ProcessName": return V1_Try(() => WinGetProcessName(Title), "")
	}
	throw ValueError("Unknown WinGet command", -1, Command)
}

V1_WinActivate(Title := "", *) => V1_Try(() => WinActivate(Title))
V1_SysGet(What) => What = "MonitorCount" ? MonitorGetCount() : SysGet(What)

V1_Monitor(Number)
{
	local L := "", T := "", R := "", B := ""
	try
		MonitorGet(Number, &L, &T, &R, &B)
	return {Left: L ?? "", Top: T ?? "", Right: R ?? "", Bottom: B ?? ""}
}

V1_Caret(Axis)	;"" if position of the caret is unknown
{
	static X := "", Y := "", Time := -1000
	if (A_TickCount - Time > 30)	;both coordinates are read one after another and have to come from the same moment
	{
		X := Y := "", Time := A_TickCount
		if (!CaretGetPos(&X, &Y))
			X := Y := ""
	}
	return Axis = "X" ? X : Y
}

; - - - - - - - - - - - - - - keyboard, sound - - - - - - - - - - - - - -
V1_Hotkey(Key, Action := "", Options := "")	;Action = name of function without parameters
{
	static Wrapped := Map()
	if (Key = "IfWinExist")
		return Action = "" ? HotIfWinExist() : HotIfWinExist(Action)
	if (!Wrapped.Has(Action))
		Wrapped[Action] := V1_HotkeyCall.Bind(V1_Fn(Action))
	if (Options != "Off")
		Hotkey(Key, Wrapped[Action], Options)
	else if (Key != "" and Key != "none")
		try	;shortcut which does not exist does not have to be switched off
			Hotkey(Key, Wrapped[Action], Options)
}
V1_HotkeyCall(Fn, *) => V1_InThread("", "", "", Fn, [])
V1_HotkeyIf(Condition := unset) => HotIf(Condition?)

V1_NotSilent(*)
{
	global v_SilentMode
	return v_SilentMode != "l"
}

V1_SoundBeep(Frequency := 523, Duration := 150)
{
	SoundBeep(Max(37, Integer(Frequency)), Integer(Duration))
}

V1_ClipWait(Seconds := unset)
{
	global V1_ErrorLevel := ClipWait(Seconds?) ? 0 : 1
}

V1_Input(Options, EndKeys)	;returns entered text, V1_ErrorLevel: e.g. EndKey:Escape, Max, Timeout
{
	global V1_ErrorLevel
	local ih := InputHook(Options, EndKeys)
	ih.Start()
	V1_ErrorLevel := ih.Wait()
	if (V1_ErrorLevel = "EndKey")
		V1_ErrorLevel := "EndKey:" ih.EndKey
	return ih.Input
}

; - - - - - - - - - - - - - - arrays - - - - - - - - - - - - - -
V1_Assoc()	;associative array: names are not case sensitive, missing item is empty
{
	local M := Map()
	M.CaseSense := "Off", M.Default := ""
	return M
}

;In v1 missing item of an array was empty and it was possible to write behind the end. Code of Hotstrings depends on it.
class T_V1Array
{
	static __New()
	{
		local Item := Array.Prototype.GetOwnPropDesc("__Item"), Get := Item.Get, Set := Item.Set
		Array.Prototype.DefineProp("__Item", {Get: V1Get, Set: V1Set})
		Array.Prototype.DefineProp("Count", {Get: (this) => this.Length, Call: (this) => this.Length})
		Array.Prototype.DefineProp("MaxIndex", {Call: (this) => this.Length ? this.Length : ""})
		V1Get(this, Index) => IsInteger(Index) and Index and Abs(Index) <= this.Length and this.Has(Index) ? Get(this, Index) : ""
		V1Set(this, Value, Index)
		{
			if (Index > this.Length)
				this.Length := Index
			Set(this, Value, Index)
		}
	}
}
