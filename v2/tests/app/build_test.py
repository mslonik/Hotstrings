"""Makes an isolated copy of HotstringsV2 for functional tests.

The copy cannot disturb work: it has its own settings folder, hotstrings are suspended, there is no
InputHook, windows are displayed outside of the screen, message boxes and sent text are only logged,
clipboard is replaced by a variable.

Usage: python build_test.py <folder v2> <folder with libraries> <output folder> <file with steps>
"""
import glob
import os
import re
import shutil
import sys

SOURCE, LIBRARIES, OUT, STEPS = sys.argv[1:5]
USED_LIBRARIES = ["AcademicDegrees", "CircledNumbers", "AbbreviationsPolish"]
HERE = os.path.dirname(os.path.abspath(__file__))

HELPERS = r'''
global T_Sent := "", T_File := "", T_Posted := "", T_Played := "", T_Notes := ""
T_WavPlay(Wav, *)	;length [ms]; frequency|length
{
	global T_Notes
	local Name, Tone
	for Name, Tone in o_Sounds.Tones
		if (Tone = Wav)
			T_Notes .= Name " "
	global T_Played .= Round(NumGet(Wav, 46, "UInt") * 1000 / NumGet(Wav, 24, "UInt")) " "
}
T_Log(Text) => FileAppend(Text "`n", "*", "UTF-8")
T_OnError(e, *)
{
	global T_Errors += 1
	T_Log("EVENT ERROR " Type(e) ": " e.Message " | " e.Extra " | " RegExReplace(e.File, ".*\\") ":" e.Line "`n" RegExReplace(e.Stack, "m)^.*\\"))
	return 1
}
T_MsgBox(Text, Title, Options, Timeout)	;answer is always T_Answer (Yes or No) or OK
{
	global T_Messages .= Text (Timeout = "" ? "" : "`n[closes after " Timeout " s]") "`n"
	T_Log("MSGBOX [" Options "] " Title " | " StrReplace(StrReplace(Text, "`r"), "`n", " / "))
	return (Options + 0 & 7) = 4 or (Options + 0 & 7) = 3 ? T_Answer : "OK"
}
T_Send(Text)
{
	global T_Sent, T_Clipboard
	T_Sent .= "<" A_SendLevel ">" Text (Text = "^v" ? "[" T_Clipboard "]" : "")
	if (T_OnSend)	;simulated screen, see steps_layers.ahk
		T_OnSend(Text)
}
T_Post(Type1, Hwnd, Type2, Message, Type3, New, Type4, Old)
{
	global T_Posted .= Chr(New) (Old ? Chr(Old) : "*") " "
}
T_SetSuspended(IsOn)
{
	global T_Suspended := IsOn
}
T_Mouse(&X := 0, &Y := 0, &Hwnd := 0, &Control := "", Flag := 0) => (X := T_MouseX, Y := T_MouseY, Hwnd := 0, Control := "")
T_Exit(Code := 0) => T_Log("EXIT " Code)
T_RunProgram(Target)
{
	global T_Messages .= "RUN " Target "`n"
	T_Log("RUN " Target)
}
T_Hotkey(Key, Fn, State)	;remembers which hotkeys are active
{
	Hotkey(Key, Fn, State), T_Keys[StrReplace(Key, "~")] := State = "On"
}
T_Hotstring(Name, Fn, State)	;remembers which hotstrings are active
{
	local Trigger := SubStr(Name, InStr(Name, ":", , 2) + 1)
	T_States[Trigger] := State = true or State = "On"
	return Hotstring(Name, Fn, State)
}
T_Show(Obj, Options)	;far outside of the screen, without activation
{
	if (InStr(Options, "Hide") or T_KeepPlace)	;T_KeepPlace: a test checks where windows are displayed
		return Obj.Gui.Show(Options)
	Options := RegExReplace(Options, "i)\b(x-?\d+|y-?\d+|center|maximize|restore|noactivate|na)\b")
	Obj.Gui.Show(Options " x-20000 y0 NoActivate")
}
'''


def read(name):
    with open(name, encoding="utf-8-sig", newline="") as f:
        return f.read().replace("\r\n", "\n")


def write(name, text):
    with open(name, "w", encoding="utf-8-sig", newline="") as f:
        f.write(text.replace("\n", "\r\n"))


def replace(text, old, new):
    """Each replacement has to be found, otherwise the copy would not be isolated."""
    if old not in text:
        sys.exit(f"not found: {old}")
    return text.replace(old, new)


def isolate_main(text, steps):
    text = replace(text, "#Include lib\\GuiV1.ahk",
                   "#NoTrayIcon\nSuspend(true)\nglobal T_KeepPlace := false, T_MouseX := 600, T_MouseY := 500, T_Start := A_TickCount, T_Errors := 0, T_Messages := \"\", T_States := Map(), T_Keys := Map(), T_EndChar := \"\", T_ThisHotkey := \"\", T_Answer := \"Yes\", T_Window := 1, T_Suspended := false, T_OnSend := \"\"\nOnError(T_OnError)\n#Include lib\\GuiV1.ahk")
    text, count = re.subn(r"c_AppDataLocal(\s*):=[^\n]*", r'c_AppDataLocal\1:= A_ScriptDir . "\\AppData"', text, count=1)
    if count != 1:
        sys.exit("settings folder not found")
    return replace(text, "#Include src\\Config.ahk", steps + "\n#Include src\\Config.ahk") + HELPERS


def isolate_commands(text):
    text = replace(text, 'MsgBox(Text, Title = "" ? A_ScriptName : Title, (Options = "" ? 0 : Options) (Timeout = "" ? "" : " T" Timeout))',
                   'T_MsgBox(Text, Title, Options = "" ? 0 : Options, Timeout)')
    text = replace(text, '	TrayTip(Text = ""', '	;TrayTip(Text = ""')
    text = replace(text, "V1_Try(() => WinActivate(Title))", "0")
    text = replace(text, "	Hotkey(Key, Wrapped[Action], Options)", "	T_Hotkey(Key, Wrapped[Action], Options)")
    text = replace(text, "		Run(Target, Dir, Options, &Pid)", '		T_RunProgram(Target)')
    return replace(text, 'V1_Try(() => FileSelect(Options, Root, Title, V1_Filter(Filter)), "")', "T_File")


def isolate_source(text):
    text = text.replace("v_InputH.Start()", ";v_InputH.Start()").replace("Suspend(Reasons.Count > 0)", "T_SetSuspended(Reasons.Count > 0)")
    text = text.replace("ClipboardAll()", "T_Clipboard").replace("A_Clipboard", "T_Clipboard").replace("V1_ClipWait()", "Sleep(0)")
    text = text.replace('Hotstring(":" . HC2SubstOpt', 'T_Hotstring(":" . HC2SubstOpt').replace("A_EndChar", "T_EndChar").replace("A_ThisHotkey", "T_ThisHotkey")
    lines = text.split("\n")
    for i, line in enumerate(lines):
        if not line.strip().startswith(";"):
            line = re.sub(r'(?<![\w."`])(Send|SendInput|SendEvent|SendPlay)\(', "T_Send(", line)
            line = re.sub(r'(?<![\w."`])ExitApp\(', "T_Exit(", line)
            lines[i] = re.sub(r'(?<![\w."`])Reload\(\)', 'T_Exit("reload")', line)
    return "\n".join(lines)


# Only files of the program. Config.ini of the user must never be copied: it points to the real libraries, which would be changed by the test.
os.makedirs(OUT)
for name in ["HotstringsV2.ahk", "hotstrings.ico"]:
    shutil.copyfile(os.path.join(SOURCE, name), os.path.join(OUT, name))
for name in ["lib", "src", "InputHookManager"]:
    shutil.copytree(os.path.join(SOURCE, name), os.path.join(OUT, name))
shutil.copyfile(STEPS, os.path.join(OUT, "steps_list.ahk"))
main = os.path.join(OUT, "HotstringsV2.ahk")
write(main, isolate_main(read(main), read(os.path.join(HERE, "steps.ahk"))))
if STEPS.endswith("steps_start_app.ahk"):  # the second answer to the question at the first start
    write(main, replace(read(main), 'T_Answer := "Yes", T_Window', 'T_Answer := "No", T_Window'))
commands = os.path.join(OUT, "lib", "CmdV1.ahk")
write(commands, isolate_commands(read(commands)))
windows = os.path.join(OUT, "lib", "GuiV1.ahk")
write(windows, replace(read(windows), "Obj.Gui.Show(V1_ShowOptions(P2))", "T_Show(Obj, V1_ShowOptions(P2))"))
for name in glob.glob(os.path.join(OUT, "src", "*.ahk")):
    write(name, isolate_source(read(name)))
connection = os.path.join(OUT, "src", "Manager.ahk")  # InputHookManager is not started, see T_Client in steps_layers.ahk
write(connection, replace(replace(replace(read(connection), "A_IsSuspended", "T_Suspended"), 'DllCall("PostMessage", ', "T_Post("), 'GetKeyState("Shift")', "false"))  # messages for ShiftFunctions are only recorded, Shift of the user does not matter
if STEPS.endswith("steps_layers.ahk"):  # switched on by the new Config.ini, but the manager is simulated
    write(connection, replace(read(connection), "T_InputHookClient(", "T_Client("))
    for name in ["Engine.ahk", "Gui.ahk"]:  # the user may move the mouse, and places of windows depend on it
        write(os.path.join(OUT, "src", name), replace(read(os.path.join(OUT, "src", name)), "MouseGetPos(", "T_Mouse("))
else:  # the new Config.ini switches it on, and a test must never connect to the InputHookManager of the user
    write(connection, replace(read(connection), 'ini_UseManager := V1_IniRead(ini_HADConfig, "Layers", "UseInputHookManager", "0") = "1"', "ini_UseManager := false"))
window = os.path.join(OUT, "src", "LayersGui.ahk")
write(window, replace(read(window), 'W.Gui.Show("AutoSize"', 'T_Show(W, "AutoSize"'))
sounds = os.path.join(OUT, "lib", "Sounds.ahk")  # nothing is played, only the length of each sound is recorded
write(sounds, replace(read(sounds), "F_WavPlay(", "T_WavPlay("))
variables = os.path.join(OUT, "src", "Globals.ahk")  # the real ShiftFunctions must not be restarted by a test
write(variables, replace(read(variables), 'c_ShiftFunctions := "ShiftFunctions"', 'c_ShiftFunctions := "HotstringsTestDummy"'))
folder = os.path.join(OUT, "AppData", "HotstringsV2", "Libraries")
os.makedirs(folder)
if STEPS.endswith("steps_speed.ahk"):  # speed has a meaning only with all definitions
    USED_LIBRARIES = [os.path.basename(name)[:-4] for name in glob.glob(os.path.join(LIBRARIES, "*.csv"))]
for name in USED_LIBRARIES:
    shutil.copyfile(os.path.join(LIBRARIES, name + ".csv"), os.path.join(folder, name + ".csv"))
