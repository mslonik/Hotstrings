;Output function Picture (P). Words of the user: "Pictures. Understood. Please proceed": "you would type logo/, press 2, then Ctrl + V, and the logo would be in your document". Copying itself: Test_ClipboardPicture.ahk
SetControlDelay(-1), Step("main window", F_GUIInit)
T_Logo := A_ScriptDir "\folder with spaces\logo.png", DirCreate(A_ScriptDir "\folder with spaces"), FileAppend("x", T_Logo), T_Copied := "", T_CopyResult := ""
T_ClipboardPicture.DefineProp("Copy", {Call: (This, File) => (Set("T_Copied", T_Copied File "|"), T_CopyResult)})
Show(File := "")	;the hotstring was triggered by AutoHotkey
{
	global
	T_Copied := "", T_Clipboard := "", T_Messages := "", T_Sent := "", T_CopyResult := "", T_ThisHotkey := ":*:logo/", v_InputString := "logo/", v_UndoTriggerstring := "abc", v_UndoHotstring := "a long text", F_PictureShow(File = "" ? T_Logo : File, false, "P", ":*:logo/"), T_Settle()
}
IsOpen() => IsObject(o_PictureMenu) and IsShown(HMenuPHwnd) ? 1 : 0
Row() => SendMessage(0x188, 0, 0, Id_LB_HMenuP) + 1
Closed(What) => (Expect(IsObject(o_PictureMenu) ? 1 : 0, 0, What), Expect(DllCall("IsWindow", "Ptr", HMenuPHwnd), 0, What ": the menu is not displayed any more"))
MenuTexts()
{
	Show(), Expect(IsOpen(), 1), Expect(ControlGetItems(Id_LB_HMenuP).Length, 3), Expect(ControlGetItems(Id_LB_HMenuP)[2], "2. " TransA["Copy picture to Clipboard"]), Expect(Row(), 1, "the first one is chosen"), F_PictureKey("Escape")
}
Step("menu", MenuTexts)
Step("2: copy the picture", () => (Show(), F_PictureKey("2"), Expect(T_Copied, T_Logo "|"), Expect(T_Messages, ""), Closed("2")))
Step("numeric keypad", () => (Show(), F_PictureKey("Numpad2"), Expect(T_Copied, T_Logo "|"), Closed("Numpad2")))
Step("3: copy the path", () => (Show(), F_PictureKey("3"), Expect(T_Clipboard, T_Logo), Expect(T_Copied, ""), Closed("3")))
Step("1: Paint and clipboard", () => (Show(), F_PictureKey("1"), Expect(InStr(T_Messages, 'RUN mspaint.exe "' T_Logo '"') > 0, 1, T_Messages), Expect(T_Copied, T_Logo "|"), Closed("1")))
Step("Esc: the triggerstring comes back", () => (Show(), F_PictureKey("Escape"), Expect(InStr(T_Sent, "{Raw}logo/") > 0, 1, T_Sent), Expect(T_Copied T_Clipboard, ""), Closed("Esc")))
Arrows()
{
	Show(), F_PictureKey("Down"), Expect(Row(), 2), F_PictureKey("Down"), F_PictureKey("Down"), Expect(Row(), 1, "round"), F_PictureKey("Up"), Expect(Row(), 3, "round, up"), F_PictureKey("Up"), F_PictureKey("LShift"), F_PictureKey("x"), Expect(Row(), 2, "other keys change nothing"), Expect(IsOpen(), 1), F_PictureKey("Enter"), Expect(T_Copied, T_Logo "|", "Enter"), Closed("Enter")
}
Step("arrows and Enter", Arrows)
Mouse()	;click on the second row
{
	local R := Buffer(16, 0)
	Show(), SendMessage(0x198, 1, R, Id_LB_HMenuP), PostMessage(0x201, 1, 10 | NumGet(R, 4, "Int") + 3 << 16, Id_LB_HMenuP), PostMessage(0x202, 0, 10 | NumGet(R, 4, "Int") + 3 << 16, Id_LB_HMenuP), T_Settle(), Sleep(60)	;LB_GETITEMRECT
	Expect(T_Copied, T_Logo "|"), Closed("mouse")
}
Step("mouse", Mouse)
Step("no tooltip about undo", () => (Set("ini_OHTtEn", 1), F_Tt_HWT(), V1_Gui("Tt_HWT: Hide"), Show(), F_PictureKey("2"), Expect(IsShown(T_V1.Guis["Tt_HWT"].Gui.Hwnd), 0)))
Step("nothing to undo", () => (Show(), F_PictureKey("2"), T_Sent := "", Set("T_Sent", ""), F_Undo(), Expect(InStr(T_Sent, "BackSpace"), 0, "text of the user: " T_Sent)))
Step("file does not exist", () => (Show("C:\no such\picture.png"), Expect(InStr(T_Messages, "was not found") > 0, 1), Expect(IsObject(o_PictureMenu) ? 1 : 0, 0), Expect(v_InputH.VisibleText, 1, "keyboard is not blocked")))
Problem(Result, Text) => (Show(), Set("T_CopyResult", Result), F_PictureKey("2"), Expect(InStr(T_Messages, Text) > 0, 1, T_Messages))
Step("not a picture", () => Problem("unreadable", "is not a picture")), Step("clipboard is busy", () => Problem("clipboard", "another program"))
Step("keyboard works after the menu", () => (Show(), Expect(v_InputH.VisibleText, 0), F_PictureKey("2"), Expect(v_InputH.VisibleText, 1)))
