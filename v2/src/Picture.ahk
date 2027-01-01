; Output function Picture (P): the hotstring is a path to a picture file. A small menu is displayed: open it in Paint, copy the picture, or copy its path. Clipboard: lib\ClipboardPicture.ahk.
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_PictureShow(PHotstring, Oflag, SendFun, *)
{
	global	;assume-global mode of operation
	local	ThisHotkey := F_ThisHotkey(), EndChar := F_LastEndChar(), Hook := ""

	v_Options 			:= F_DetermineOptions(SubStr(ThisHotkey, InStr(ThisHotkey, ":", , 2) + 1))
,	v_EndChar 			:= F_DetermineEndChar(ThisHotkey, v_Options, EndChar)
	if (InStr(v_Options, "?", A_StringCaseSense))
		v_InputString := ProcessQuestionMark(v_Options, ThisHotkey, v_InputString, v_EndChar)
	v_UndoTriggerstring := "", v_UndoHotstring := ""	;nothing is written, so there is nothing to undo; otherwise Win + Z would erase as many characters of the text as the path has
,	v_LogCounter++
	F_DestroyTriggerstringTips(ini_TTCn)
	if (!FileExist(PHotstring))
	{
		V1_MsgBox(c_MB_I_Error, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["error"], F_Text("The picture file was not found:") . "`n`n" . PHotstring)
		v_InputString := ""
		return
	}
	F_BlockText(true, true)
	o_PictureMenu := {File: PHotstring, Typed: v_InputString, Hook: InputHook("L0"), Row: 1}
	F_ShowPictureMenu()
	if (ini_MHSEn)
		F_PlayTone(ini_MHSF, ini_MHSD)
	Hook := o_PictureMenu.Hook, Hook.KeyOpt("{All}", "N"), Hook.KeyOpt("{Esc}{Enter}{NumpadEnter}{Tab}{Up}{Down}", "S")	;letters are blocked as well, because the hook is not visible
,	Hook.OnKeyDown := (Hook, Vk, Sc) => F_PictureKey(GetKeyName(Format("vk{:x}sc{:x}", Vk, Sc)))
	Hook.Start()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShowPictureMenu()	;the same look as of a hotstring menu
{
	global	;assume-global mode of operation
	local	Texts := [TransA["Open picture in MSPaint and copy to Clipboard"], TransA["Copy picture to Clipboard"], TransA["Copy picture path to Clipboard"]], Widest := 0, Place := [], i := 0, Text := "", Hwnd := 0

	V1_Gui("HMenuP: New", "+AlwaysOnTop -Caption +ToolWindow +HwndHMenuPHwnd +Delimiter" . c_TextDelimiter)
	V1_Gui("HMenuP: Margin", "0", "0")
	V1_Gui("HMenuP: Color", "", ini_HMBgrCol = "custom" ? ini_HMBgrColCus : ini_HMBgrCol)
	V1_Gui("HMenuP: Font", "s" . ini_HMTySize . A_Space . "c" . (ini_HMTyFaceCol = "custom" ? ini_HMTyFaceColCus : ini_HMTyFaceCol), ini_HMTyFaceFont)
	for i, Text in Texts	;the widest text decides
	{
		V1_Gui("HMenuP: Add", "Text", "x0 y0 Hidden HwndDummyTextHwnd", i . ". " . Text), Widest := Max(Widest, V1_ControlPos("HMenuP: Pos", DummyTextHwnd).W)
	}
	V1_Gui("HMenuP: Add", "Listbox", "x0 y0 r" . Texts.Length . " w" . Widest + 16 . " HwndId_LB_HMenuP", "1. " . Texts[1] . c_TextDelimiter . "2. " . Texts[2] . c_TextDelimiter . "3. " . Texts[3])
	V1_GuiControl("+g", Id_LB_HMenuP, F_PictureMouse)
	Place := F_WhereDisplayMenu(ini_MHMP)
	F_FlipMenu(Place[1], Place[2], "HMenuP")
	V1_GuiControl("Choose", Id_LB_HMenuP, "1")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_PictureMouse(*) => F_PictureChosen(SendMessage(0x188, 0, 0, Id_LB_HMenuP) + 1)	;click; LB_GETCURSEL
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_PictureKey(Key)	;the same keys as in a hotstring menu
{
	global	o_PictureMenu, Id_LB_HMenuP, ini_MHSEn, ini_MHSF, ini_MHSD
	local	Step := 0
	if (!IsObject(o_PictureMenu))	;it was just closed
		return
	Switch Key, false
	{
		Case "1", "2", "3":						return F_PictureChosen(Integer(Key))
		Case "Numpad1", "Numpad2", "Numpad3":	return F_PictureChosen(Integer(SubStr(Key, -1)))
		Case "Enter", "NumpadEnter":			return F_PictureChosen(o_PictureMenu.Row)
		Case "Escape":							return F_PictureChosen(0)
		Case "Down":							Step := 1
		Case "Up":								Step := -1
		Case "Tab":								Step := GetKeyState("Shift") ? -1 : 1
		Case "LShift", "RShift", "LControl", "RControl", "LAlt", "RAlt", "LWin", "RWin":	return
	}
	if (Step)
		o_PictureMenu.Row := Mod(o_PictureMenu.Row - 1 + Step + 3, 3) + 1, V1_GuiControl("Choose", Id_LB_HMenuP, o_PictureMenu.Row)
	else if (ini_MHSEn)	;any other key: the sound tells that a menu is waiting
		F_PlayTone(ini_MHSF, ini_MHSD)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_PictureChosen(Choice)	;0 = Esc: the triggerstring comes back
{
	global	;assume-global mode of operation
	local	Menu1 := o_PictureMenu, Problem := ""
	if (!IsObject(Menu1))
		return
	o_PictureMenu := "", Menu1.Hook.Stop()
	V1_Gui("HMenuP: Destroy")
	F_BlockText(false, true)
	v_InputString := ""
	Switch Choice
	{
		Case 0:
			F_BeginOutput(), F_Send("{Raw}" . Menu1.Typed), F_EndOutput(), F_EndWriting()
			return
		Case 1:
			V1_Run("mspaint.exe `"" . Menu1.File . "`"", "", "UseErrorLevel")
			if (V1_ErrorLevel = "ERROR")
				V1_MsgBox(c_MB_I_Error, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["error"], TransA["MSPaint.exe (Paint application) wasn't found or couldn't be run."])
			Problem := T_ClipboardPicture.Copy(Menu1.File)
		Case 2:
			Problem := T_ClipboardPicture.Copy(Menu1.File)
		Case 3:
			A_Clipboard := Menu1.File
	}
	if (Problem = "")
	{
		if (ini_OHSEn)	;only the sound: the tooltip says how to undo a hotstring, and there is nothing to undo
			F_PlayTone(ini_OHSF, ini_OHSD)
	}
	else
		V1_MsgBox(c_MB_I_Error, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["error"], F_Text(Problem = "missing" ? "The picture file was not found:" : Problem = "unreadable" ? "This file is not a picture which can be copied:" : "The clipboard is used by another program. Please try again.") . (Problem = "clipboard" ? "" : "`n`n" . Menu1.File))
}
