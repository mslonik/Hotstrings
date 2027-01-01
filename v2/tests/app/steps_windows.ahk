;Buttons, lists and tabs of all windows are used by messages, so the same functions start as after a click of the user. Errors in events are reported by T_OnError.
Step("main window", F_GUIInit)
Texts()	;all texts of the program are in the language file
{
	local File, Source, Pos := 1, M, Missing := "", n := 0, Key
	loop files, A_ScriptDir "\src\*.ahk"
	{
		Source := RegExReplace(FileRead(A_LoopFileFullPath, "UTF-8"), "m)^\s*;.*$"), Pos := 1
		while (Pos := RegExMatch(Source, '(?:TransA\[\s*|F_Text\()"((?:[^"``]|``.)*)"', &M, Pos))
		{
			Key := StrReplace(StrReplace(M[1], '``"', '"'), "``;", ";"), Pos += M.Len, n++
			if (!TransA.Has(Key))
				Missing .= "[" Key "] "
		}
	}
	Expect(Missing, ""), Expect(n > 400, 1)
	return n " texts"
}
Step("texts are in the language file", Texts)
UnusedTexts()	;a translator should not work on texts which are not displayed any more
{
	local Source := FileRead(A_ScriptDir "\HotstringsV2.ahk", "UTF-8") FileRead(A_ScriptDir "\lib\ConvertToExe.ahk", "UTF-8"), Key, Unused := "", n := 0
	loop files, A_ScriptDir "\src\*.ahk"
		Source .= FileRead(A_LoopFileFullPath, "UTF-8")
	Source := StrReplace(StrReplace(Source, '``"', '"'), "``;", ";")
	for Key in TransA
		if (++n and !InStr(Source, '"' Key '"'))
			Unused .= "[" Key "] "
	Expect(Unused, ""), Expect(n > 400, 1)
	return n " texts"
}
Step("no text of the language file is unused", UnusedTexts)
OldLanguageFile()	;texts which did not exist in an older version must not be empty
{
	global
	FileAppend("Exit application = Koniec`r`n", ini_HADL "\..\Languages\Old.txt", "UTF-8")
	ini_Language := "Old.txt", F_LoadCreateTranslationTxt("load", ini_HADL "\..\Languages"), Expect(TransA["Exit application"], "Koniec"), Expect(TransA["Exiting."], "The application will be closed.")
	ini_Language := "English.txt", F_LoadCreateTranslationTxt("load", ini_HADL "\..\Languages"), Expect(TransA["Exit application"], "Exit application")
}
Step("language file of an older version", OldLanguageFile)
EnglishFile()	;English.txt belongs to the application: old texts are replaced, the previous file is kept as English.old
{
	global
	local Folder := ini_HADL "\..\Languages", File := Folder "\English.txt", Text := FileRead(File, "UTF-8"), Changed := ""
	Expect(StrLen(Text) > 20000, 1), StrReplace(Text, "`nAbout this application...", , , &Changed), Expect(Changed, 1, "each text is in the file only once")
	FileDelete(File), FileAppend("Exiting. = old text`r`n", File, "UTF-8"), F_LoadCreateTranslationTxt("load", Folder)
	Expect(TransA["Exiting."], "The application will be closed."), Expect(FileRead(File, "UTF-8"), Text, "file is written again"), Expect(FileRead(Folder "\English.old", "UTF-8"), "Exiting. = old text`r`n")
	Changed := FileGetTime(File), FileDelete(Folder "\English.old"), Sleep(1100), F_LoadCreateTranslationTxt("load", Folder), Expect(FileGetTime(File), Changed, "file is not written without a reason"), Expect(FileExist(Folder "\English.old"), "")
	FileAppend("Exiting. =`r`nApply = a = b`r`nwithout sign`r`n; Clear (F5) = x`r`nCancel=Anuluj`r`n", Folder "\Test.txt", "UTF-8"), ini_Language := "Test.txt", F_LoadCreateTranslationTxt("load", Folder)
	Expect(TransA["Exiting."], "The application will be closed.", "empty text"), Expect(TransA["Apply"], "a = b"), Expect(TransA["Clear (F5)"], "Clear (F5)", "comment"), Expect(TransA["Cancel"], "Anuluj")
	ini_Language := "English.txt", F_LoadCreateTranslationTxt("load", Folder), Expect(TransA["Cancel"], "Cancel"), FileDelete(Folder "\Test.txt")
}
Step("English.txt is up-to-date", EnglishFile)

;- - - - - - - - - - - - - - window Signaling of events - - - - - - - - - - - - - -
Events(Tab, Prefix, On, Off, Tests, First, Section, Key, SavedOn := 1, SavedOff := 0)	;First: number of the button Apply; Close and Cancel are the next ones
{
	global
	local n := 0, Other := Tab = 1 ? 2 : 1, Id := "IdEv" Prefix "_"
	F_GuiEvents(), ChooseTab("GuiEvents", "EvTab3", Tab)
	loop Tests
		Press(%Id "B" A_Index%)
	Press(%Id Off%), Press(%Id "B" First%), Expect(Saved(Section, Key), SavedOff, "Apply, off")
	loop Tests
		Press(%Id "B" A_Index%)
	Press(%Id On%), Press(%Id "B" First%), Expect(Saved(Section, Key), SavedOn, "Apply, on")
	Press(%Id Off%), T_Answer := "No", ChooseTab("GuiEvents", "EvTab3", Other), T_Answer := "Yes", Expect(Saved(Section, Key), SavedOn, "another tab, rejected")
	ChooseTab("GuiEvents", "EvTab3", Tab), Press(%Id Off%), Press(%Id "B" (First + 1)%), Expect(Saved(Section, Key), SavedOff, "Close"), Expect(IsShown(GuiEventsHwnd), 0, "Close")
	F_GuiEvents(), Expect(IsShown(GuiEventsHwnd), 1), Press(%Id On%), Press(%Id "B" First%), Press(%Id "B" (First + 2)%), Expect(IsShown(GuiEventsHwnd), 0, "Cancel"), Expect(Saved(Section, Key), SavedOn, "Cancel")
	Expect(DllCall("IsWindowEnabled", "Ptr", HS3GuiHwnd), 1, "main window")
}
SoundFiles()
{
	local Text := "", Folder
	SplitPath(ini_HADConfig, , &Folder)
	loop files, Folder "\Sounds\*.wav"
		Text .= A_LoopFileName " "
	return Text
}
Notes()	;sounds: 88 notes of a piano
{
	global	;assume-global mode
	local P := "", Played := (Fn) => (V1_SetVar("T_Played", ""), Fn(), Sleep(40), T_Played)
	Expect(ini_MHSF " " ini_OHSF " " ini_UHSF, "391.9954 493.8833 587.3295", "default notes"), Expect(SoundFiles(), "47_G4_391_9954_Hz_250_ms.wav ", "only the sound which is switched on")
	F_GuiEvents()
	for P in ["BH", "MH", "UH"]
		Expect(SendMessage(0x146, 0, 0, IdEv%P%_DDL1), 88, "number of notes"), Expect(ControlGetText(IdEv%P%_DDL1), ["51 B4 493.8833", "47 G4 391.9954", "54 D5 587.3295"][A_Index])
	ChooseTab("GuiEvents", "EvTab3", 2), Expect(Played(() => 0), "", "nothing is played when a tab is displayed")
	Expect(Played(() => Choose(IdEvMH_DDL1, 61)), "250 ", "the note is played at once"), Expect(Played(() => Press(IdEvMH_B1)), "250 ", "button Sound test"), Expect(Saved("Event_MenuHotstring", "MHSF"), "391.9954", "before Apply"), Expect(InStr(SoundFiles(), "61_"), 0)
	UserKey(IdEvMH_S2, 0x22, 7), Press(IdEvMH_B2), Expect(Saved("Event_MenuHotstring", "MHSF") " " Saved("Event_MenuHotstring", "MHSD"), "880.0000 600", "Apply"), Expect(InStr(SoundFiles(), "61_A5_880_0000_Hz_600_ms.wav") > 0, 1, SoundFiles())
	Expect(Played(() => F_PlayTone(ini_MHSF, ini_MHSD)), "600 ")
	ChooseTab("GuiEvents", "EvTab3", 1), ChooseTab("GuiEvents", "EvTab3", 2), UserKey(IdEvMH_S2, 0x22, 6), Expect(V1_GuiControlGet("", IdEvMH_S2), 900), T_Answer := "No", Told("have not applied", () => ChooseTab("GuiEvents", "EvTab3", 1)), Expect(V1_GuiControlGet("", IdEvMH_S2), 600, "changed length was not noticed in version 1"), T_Answer := "Yes"
	ChooseTab("GuiEvents", "EvTab3", 2), Choose(IdEvMH_DDL1, 40), T_Answer := "No", Told("have not applied", () => ChooseTab("GuiEvents", "EvTab3", 1)), Expect(ControlGetText(IdEvMH_DDL1), "61 A5 880.0000", "answer No"), T_Answer := "Yes"
	ChooseTab("GuiEvents", "EvTab3", 2), Choose(IdEvMH_DDL1, 47), UserKey(IdEvMH_S2, 0x21, 7), Press(IdEvMH_B3), Expect(Saved("Event_MenuHotstring", "MHSF") " " Saved("Event_MenuHotstring", "MHSD"), "391.9954 250", "Close")
}
Step("sounds of events", Notes)
ChosenSound(Tab, P, Slider, Label, Test, Apply, Section, Key, Before)	;what is seen and heard before and after Apply
{
	global
	local Id := "IdEv" P "_", D := V1_GuiControlGet("", %Id Slider%), Heard := (Fn) => (V1_SetVar("T_Notes", ""), Fn(), Sleep(40), T_Notes), Text := () => RegExReplace(ControlGetText(%Id Label%), ".*: ")
	F_GuiEvents(), ChooseTab("GuiEvents", "EvTab3", Tab), Press(%Id (P = "MH" ? "R3" : "R7")%), Expect(Text(), D, "text when the tab is displayed")
	UserKey(%Id Slider%, 0x22), Expect(V1_GuiControlGet("", %Id Slider%), D + 50, "slider"), Expect(Text(), D + 50, "text next to the slider"), Expect(Heard(() => Press(%Id Test%)), Before "|" D + 50 " ", "Sound test after moving the slider")
	Expect(Heard(() => Choose(%Id "DDL1"%, 61)), "880.0000|" D + 50 " ", "chosen note"), Expect(Heard(() => Choose(%Id "DDL1"%, 40)), "261.6256|" D + 50 " ", "next note"), Expect(Heard(() => Press(%Id Test%)), "261.6256|" D + 50 " ", "Sound test after choosing")
	Press(%Id Apply%), Expect(Saved(Section, Key "F") " " Saved(Section, Key "D"), "261.6256 " D + 50, "Apply"), Expect(Heard(() => F_PlayTone(ini_%Key%F, ini_%Key%D)), "261.6256|" D + 50 " ", "used at once")
	Choose(%Id "DDL1"%, F_KeyNearest(Before)), UserKey(%Id Slider%, 0x21), Expect(Text(), D, "text after moving back"), Press(%Id (P = "MH" ? "R4" : "R8")%), P = "MH" ? Press(%Id "R3"%) : 0, Press(%Id Apply%), Expect(Saved(Section, Key "F") " " Saved(Section, Key "D"), Before " " D), GuiEventsGuiClose()
}
Step("sound of a hotstring: list, slider, test, Apply", () => ChosenSound(1, "BH", "S3", "T14", "B2", "B3", "Event_BasicHotstring", "OHS", "493.8833"))
Step("sound of a menu: list, slider, test, Apply", () => ChosenSound(2, "MH", "S2", "T8", "B1", "B2", "Event_MenuHotstring", "MHS", "391.9954"))
Step("sound of undo: list, slider, test, Apply", () => ChosenSound(3, "UH", "S3", "T14", "B2", "B3", "Event_UndoHotstring", "UHS", "587.3295"))
MovedSliders()	;the text next to each slider follows it
{
	global
	local Item, V, Key
	F_GuiEvents()
	for Item in [[1, "BH_S1", "BH_T7", ["R1", "R3"]], [1, "BH_S3", "BH_T14", ["R7"]], [2, "MH_S2", "MH_T8", ["R3"]], [3, "UH_S1", "UH_T7", ["R1", "R3"]], [3, "UH_S3", "UH_T14", ["R7"]], [4, "Tt_S1", "Tt_T8", ["R1", "R3"]], [4, "Tt_S2", "Tt_T18", ["R1"]]]
	{
		ChooseTab("GuiEvents", "EvTab3", Item[1])	;only an active slider can be moved: its tab is displayed, the sound or timeout is switched on
		for Key in Item[4]
			Press(IdEv%SubStr(Item[2], 1, 2)%_%Key%)
		V := V1_GuiControlGet("", IdEv%Item[2]%), Key := V > V1_SliderMiddle(IdEv%Item[2]%) ? 0x21 : 0x22, UserKey(IdEv%Item[2]%, Key), Expect(V1_GuiControlGet("", IdEv%Item[2]%) != V, 1, Item[2] " did not move"), Expect(RegExReplace(ControlGetText(IdEv%Item[3]%), ".*: "), V1_GuiControlGet("", IdEv%Item[2]%), Item[2])
		UserKey(IdEv%Item[2]%, Key = 0x21 ? 0x22 : 0x21), Expect(V1_GuiControlGet("", IdEv%Item[2]%), V, Item[2])
	}
	F_GuiEvents_LoadValues(), V1_Gui("GuiEvents: Submit", "NoHide"), GuiEventsGuiClose()
}
V1_SliderMiddle(Hwnd) => (SendMessage(0x401, 0, 0, Hwnd) + SendMessage(0x402, 0, 0, Hwnd)) // 2	;TBM_GETRANGEMIN, TBM_GETRANGEMAX
Step("text next to each slider", MovedSliders)
SliderTip(Hwnd)	;the mouse is over the slider: tooltip with the value
{
	local T := 0, Text := ""
	loop 5	;a real mouse sends many of these messages; the tooltip disappears after 0.1 s, because the mouse is not really here
	{
		PostMessage(0x200, 0, 5 << 16 | 20, Hwnd), Sleep(20)
		for T in WinGetList("ahk_class tooltips_class32 ahk_pid " DllCall("GetCurrentProcessId"))
			if (IsShown(T))
				Text .= ControlGetText(T)
		if (Text != "")
			break
	}
	return Text
}
TipsOfSliders()
{
	global
	local Id
	F_GuiEvents(), ChooseTab("GuiEvents", "EvTab3", 2), Expect(SliderTip(IdEvMH_DDL1), "", "only sliders have it")
	Expect(SliderTip(IdEvMH_S2), "250", "menu"), UserKey(IdEvMH_S2, 0x22), Expect(SliderTip(IdEvMH_S2), "300", "after moving"), UserKey(IdEvMH_S2, 0x21)
	Sleep(400), Expect(WinGetList("ahk_class tooltips_class32 ahk_pid " DllCall("GetCurrentProcessId")).Length, 0, "it disappears when the mouse is somewhere else")
	for Id in [IdEvBH_S1, IdEvBH_S3, IdEvUH_S1, IdEvUH_S3, IdEvTt_S1, IdEvTt_S2]
		Expect(SliderTip(Id), V1_GuiControlGet("", Id), "slider " A_Index)
	GuiEventsGuiClose()
}
Step("tooltip of a slider", TipsOfSliders)
DimmedApply(Tab, P, Apply, First, Second)	;words of the user: after pressing Apply button, dim it; in all tabs
{
	global
	local Id := "IdEv" P "_", B := %Id Apply%, Start := V1_GuiControlGet("", %Id First%), IsOn := () => V1_GuiControlGet("Enabled", B)
	F_GuiEvents(), ChooseTab("GuiEvents", "EvTab3", Tab), Expect(IsOn(), 0, "nothing was changed yet")
	Press(%Id (Start ? Second : First)%), Expect(IsOn(), 1, "something was changed, state " F_State(F_EvIds(P)) " applied " a_EvApplied[P] " radio active " V1_GuiControlGet("Enabled", %Id First%)), Press(B), Expect(IsOn(), 0, "after Apply"), Expect(DllCall("GetFocus", "Ptr") = B, 0, "keyboard is not on the dimmed button")
	Press(%Id (Start ? First : Second)%), Expect(IsOn(), 1, "changed again"), Press(%Id (Start ? Second : First)%), Expect(IsOn(), 0, "changed back: nothing to apply"), Press(%Id (Start ? First : Second)%), Press(B), Expect(IsOn(), 0, "after the second Apply"), Expect(V1_GuiControlGet("", %Id First%), Start)
	Press(%Id (Start ? Second : First)%), T_Answer := "No", ChooseTab("GuiEvents", "EvTab3", Tab = 1 ? 2 : 1), ChooseTab("GuiEvents", "EvTab3", Tab), T_Answer := "Yes", Expect(IsOn(), V1_GuiControlGet("", %Id First%) != Start, "after other tabs"), Press(%Id (Start ? First : Second)%), Press(B), GuiEventsGuiClose(), F_GuiEvents(), Expect(IsOn(), 0, "opened again"), GuiEventsGuiClose()
}
for T_Item in [[1, "BH", "B3", "R5", "R6"], [2, "MH", "B2", "R1", "R2"], [3, "UH", "B3", "R5", "R6"], [4, "Tt", "B2", "R5", "R6"], [5, "AT", "B2", "R1", "R2"], [6, "SM", "B2", "R1", "R2"]]
	Step("Apply is dimmed: " T_Item[2], ((p) => DimmedApply(p*)).Bind(T_Item))
DimmedByOthers()	;slider, list and check box, too
{
	global
	local Item
	F_GuiEvents()
	for Item in [[2, "MH_S2", "MH_B2", ["R3"]], [2, "MH_DDL1", "MH_B2", ["R3"]], [4, "Tt_C1", "Tt_B2", ["R1"]], [4, "Tt_DDL1", "Tt_B2", ["R1"]], [4, "Tt_S2", "Tt_B2", ["R1"]]]
	{
		ChooseTab("GuiEvents", "EvTab3", Item[1]), Press(IdEv%SubStr(Item[2], 1, 2)%_%Item[4][1]%), Press(IdEv%Item[3]%), Expect(V1_GuiControlGet("Enabled", IdEv%Item[3]%), 0, Item[2])
		InStr(Item[2], "_S") ? UserKey(IdEv%Item[2]%, 0x22) : InStr(Item[2], "_C") ? Press(IdEv%Item[2]%) : Choose(IdEv%Item[2]%, 2), Expect(V1_GuiControlGet("Enabled", IdEv%Item[3]%), 1, Item[2] " was changed")
		InStr(Item[2], "_S") ? UserKey(IdEv%Item[2]%, 0x21) : InStr(Item[2], "_C") ? Press(IdEv%Item[2]%) : Choose(IdEv%Item[2]%, InStr(Item[2], "MH") ? 47 : 1), Expect(V1_GuiControlGet("Enabled", IdEv%Item[3]%), 0, Item[2] " was changed back")
	}
	GuiEventsGuiClose()
}
Step("Apply is dimmed: slider, list, check box", DimmedByOthers)
ShiftInMenu()	;"->" is typed with Shift, and the next key may come before Shift is released
{
	global
	v_InputString := "x/", T_Sent := "", F_HMenu_Output("one¦two¦three", false, "MSI", ":*Z:x/"), HK15__7("+2"), Expect(InStr(T_Sent, "two") > 0, 1, "Shift + 2: " T_Sent), v_InputString := ""
}
Step("menu: Shift + digit", ShiftInMenu)
ChangedDelay()	;clipboard delay
{
	global
	local D := ini_CPDelay
	HK37_F7(), UserKey(IdHD_S1, 0x27, 3), Expect(V1_GuiControlGet("", IdHD_S1), D + 3), Expect(InStr(ControlGetText(IdHD_T1), " " D + 3 "`n") > 0, 1, "text: " ControlGetText(IdHD_T1)), Expect(SliderTip(IdHD_S1), D + 3)
	HSDelGuiClose(), Expect(ini_CPDelay " " Saved("Configuration", "ClipBoardPasteDelay"), D + 3 " " D + 3), HK37_F7(), Expect(V1_GuiControlGet("", IdHD_S1), D + 3), UserKey(IdHD_S1, 0x25, 3), HSDelGuiClose(), Expect(ini_CPDelay, D)
}
Step("clipboard delay can be changed", ChangedDelay)
OldFrequencies()	;settings of version 4.1.0
{
	V1_IniWrite(400, ini_HADConfig, "Event_MenuHotstring", "MHSF"), V1_IniWrite(32767, ini_HADConfig, "Event_BasicHotstring", "OHSF"), V1_IniWrite("x", ini_HADConfig, "Event_UndoHotstring", "UHSF"), F_LoadSignalingParams(), F_LoadSounds()
	Expect(ini_MHSF " " ini_OHSF " " ini_UHSF, "391.9954 4186.009 440.0000"), Expect(Saved("Event_MenuHotstring", "MHSF") " " Saved("Event_BasicHotstring", "OHSF") " " Saved("Event_UndoHotstring", "UHSF"), "391.9954 4186.009 440.0000")
}
Step("frequencies from the previous version", OldFrequencies)
SoundsOfEvents()	;menu, choice, undo and each hotstring
{
	global	;assume-global mode
	T_Played := "", ini_OHSEn := 1, ini_OHSD := 100
	v_InputString := "x/", F_HMenu_Output("one¦two¦three", false, "MSI", ":*Z:x/"), Expect(T_Played, "250 ", "a menu"), F_HMenu_Keyboard("MSI", "2"), Expect(T_Played, "250 250 ", "a choice"), T_Played := ""
	F_EventSigOrdHotstring(), Expect(T_Played, "100 ", "a hotstring"), ini_OHSEn := 0, T_Played := "", F_EventSigOrdHotstring(), Expect(T_Played, "", "switched off")
	v_InputString := ""
}
Step("sounds when somebody is typing", SoundsOfEvents)
TipsTick()	;tick in the menu of the system tray
{
	local Text := Buffer(1024)
	loop DllCall("GetMenuItemCount", "Ptr", A_TrayMenu.Handle)
	{
		DllCall("GetMenuStringW", "Ptr", A_TrayMenu.Handle, "UInt", A_Index - 1, "Ptr", Text, "Int", 500, "UInt", 0x400)
		if (StrGet(Text, "UTF-16") = "Triggerstring tips active`tF11")
			return DllCall("GetMenuState", "Ptr", A_TrayMenu.Handle, "UInt", A_Index - 1, "UInt", 0x400, "UInt") & 8 ? 1 : 0
	}
	return "not found"
}
Step("tick after start", () => Expect(TipsTick(), 1))
Step("tick after a change in configuration", () => (F_GuiEvents(), ChooseTab("GuiEvents", "EvTab3", 4), Press(IdEvTt_R2), Press(IdEvTt_B2), Expect(TipsTick(), 0), Press(IdEvTt_R1), Press(IdEvTt_B3), Expect(TipsTick(), 1)))
Step("events: basic hotstring", () => Events(1, "BH", "R1", "R2", 2, 3, "Event_BasicHotstring", "OHTtEn"))
Step("events: menu", () => Events(2, "MH", "R3", "R4", 1, 2, "Event_MenuHotstring", "MHSEn"))
Step("events: undo", () => Events(3, "UH", "R1", "R2", 2, 3, "Event_UndoHotstring", "UHTtEn"))
Step("events: tips", () => Events(4, "Tt", "R1", "R2", 1, 2, "Event_TriggerstringTips", "TTTtEn"))
Step("events: active tips", () => Events(5, "AT", "R1", "R2", 1, 2, "Event_ActiveTriggerstringTips", "ATEn"))
Step("events: static menus", () => Events(6, "SM", "R2", "R1", 1, 2, "Event_TriggerstringTips", "TTCn", 2, 4))
TypeAk(Composition)
{
	global
	Expect(ini_TTCn, Composition), F_DestroyTriggerstringTips(ini_TTCn), v_InputString := "", F_OneCharPressed(v_InputH, "a"), F_OneCharPressed(v_InputH, "k"), Sleep(120)
	Expect(IsObject(a_Tips) and a_Tips.Length > 0, 1, "tips"), F_DestroyTriggerstringTips(ini_TTCn), v_InputString := ""
}
Compositions()	;1: tips, 2: tips + triggers, 3: tips + triggers + hotstrings, 4: static window
{
	global
	loop 3
		F_GuiEvents(), ChooseTab("GuiEvents", "EvTab3", 4), Choose(IdEvTt_DDL2, A_Index), Press(IdEvTt_B1), Press(IdEvTt_B2), Press(IdEvTt_B4), TypeAk(A_Index)
	F_GuiEvents(), ChooseTab("GuiEvents", "EvTab3", 6), Press(IdEvSM_R1), Press(IdEvSM_B2), Press(IdEvSM_B1), Press(IdEvSM_B4), TypeAk(4)
	F_RecreateGuiStatic(), Told("The position of this window has been saved", F_TT_C4_B1), HK93_Down(), HK94_Control_UP(), HK95_Esc(), HK96_BS(), HK97_Del(), HK78_Down()
	F_GuiEvents(), ChooseTab("GuiEvents", "EvTab3", 6), Press(IdEvSM_R2), Press(IdEvSM_B3), Expect(ini_TTCn, 2), TypeAk(2)
}
Step("events: compositions of tips", Compositions)

;- - - - - - - - - - - - - - keys of the main window and of the other windows - - - - - - - - - - - - - -
Step("built-in help", () => Expect(InStr(InfoWindow("Application hotstrings", F_InternalHot), "hstoggle/: switch triggerstring tips on or off") > 0, 1))
Columns(Expected, Fn, Scale := 1)	;texts after tabs begin in the same column, in the font of message boxes
{
	global T_Messages := ""
	local Metrics := Buffer(504, 0), DC := DllCall("GetDC", "Ptr", 0, "Ptr"), Left := "", X := 0, Tab := 0, n := 0
	Fn(), NumPut("UInt", 504, Metrics), DllCall("SystemParametersInfoW", "UInt", 0x29, "UInt", 504, "Ptr", Metrics, "UInt", 0), DllCall("SelectObject", "Ptr", DC, "Ptr", DllCall("CreateFontIndirectW", "Ptr", Metrics.Ptr + 408, "Ptr"))
	Tab := DllCall("GetTabbedTextExtentW", "Ptr", DC, "Str", "`t", "Int", 1, "Int", 0, "Ptr", 0, "UInt") & 0xFFFF
	loop parse, T_Messages, "`n"
		if (InStr(A_LoopField, "`t"))
			Left := RegExReplace(A_LoopField, "[^`t]*$"), X := DllCall("GetTabbedTextExtentW", "Ptr", DC, "Str", Left, "Int", StrLen(Left), "Int", 0, "Ptr", 0, "UInt") & 0xFFFF, Expect(X // Tab, Expected, Left), n++
	Expect(n > 6, 1)
}
Step("columns in message boxes", () => Columns(3, HK18_))	;the other ones: steps_apphot.ahk
Step("F1, Ctrl+F1", () => (Told("RUN https://github.com/mslonik/Hotstrings", HK28_F1), Told("RUN https://www.autohotkey.com/docs/v2/Hotstrings.htm", HK29_F1)))
Step("Ctrl+S, Shift+Ctrl+S", () => (HK31_s(), InfoWindow("Application statistics", HK43_s)))
SearchWindow()
{
	global
	HK33_F3(), V1_GuiControl("", IdSearchE1, "msc"), F_SearchPhrase(), Sleep(80)
	V1_GuiControl("Focus", IdSearchE1), HK22_Down(), Sleep(50), HK22_Down(), HK23_Up(), HK23_Up()
	Press(IdSearchR2), Press(IdSearchR3), Press(IdSearchR1), HK21_F3(), Sleep(50), Expect(IsShown(HS3SearchHwnd), 0), Expect(IsShown(HS3GuiHwnd), 1)
	HK33_F3(), HS3SearchGuiClose(), Expect(DllCall("IsWindowEnabled", "Ptr", HS3GuiHwnd), 1)
}
Step("F3: search", SearchWindow)
Step("F4: small window", () => (HK34_F4(), Sleep(80), Expect(F_WhichGui(), "HS4"), Press(IdCheckBox1b), Press(IdCheckBox1b), Press(IdRadioCaseCSb), Press(IdRadioCaseC1b), Press(IdRadioCaseC2b), Press(IdRadioCaseCCb), HS4GuiClose(), Expect(IsShown(HS4GuiHwnd), 0), F_GUIInit(), HK34_F4(), Sleep(80), Expect(F_WhichGui(), "HS3")))
CounterFits()	;between ⓘ of the library and ⓘ of the counter, in both windows, also with the longest numbers
{
	local Ids, i, C, Left, Right, Text
	for Ids in [[IdTextInfo15, IdText12, IdText2], [IdTextInfo15b, IdText12b, IdText2b]]
	{
		Left := V1_ControlPos("Pos", Ids[1]), C := V1_ControlPos("Pos", Ids[2]), Right := V1_ControlPos("Pos", Ids[3])
		Expect(C.X >= Left.X + Left.W, 1, "left side " C.X " " Left.X + Left.W), Expect(C.X + C.W <= Right.X, 1, "right side"), Expect(C.Y, Left.Y), Expect(C.H < 1.6 * Left.H, 1, "one line")
	}
	return c_FontType " " c_FontSize ": free space " C.X - Left.X - Left.W
}
Step("counter fits into the window", CounterFits)
Step("F6, Ctrl+F6", () => (HK36_F6(), HK42_F6(), HK42_F6()))
Step("F7: delay", () => (HK37_F7(), Expect(DllCall("IsWindowEnabled", "Ptr", HS3GuiHwnd), 0), F_HSdelay(), HK27_F7(), Expect(DllCall("IsWindowEnabled", "Ptr", HS3GuiHwnd), 1), HK37_F7(), HSDelGuiClose(), Expect(DllCall("IsWindowEnabled", "Ptr", HS3GuiHwnd), 1)))
Step("F12, Tab", () => (HK44_F12(), HK26_Tab()))
Step("options", () => (Press(IdCheckBox1), Press(IdCheckBox1), Press(IdCheckBox3), Press(IdCheckBox3), Press(IdCheckBox4), Press(IdCheckBox4), Press(IdCheckBox5), Press(IdCheckBox5), Press(IdCheckBox8), Press(IdCheckBox8), Press(IdRadioCaseCS), Press(IdRadioCaseC1), Press(IdRadioCaseC2), Press(IdRadioCaseCC)))
Step("keys which close tips", () => (HK60_RShift(), HK62_Del(), HK63_Control(), HK64_Esc()))
Step("Shift+Ctrl+R", () => HK41_r())
MenuKeysDirectly()
{
	global
	local Hwnd
	T_Sent := "", v_InputString := "x/", F_HMenu_Output.Bind("one¦two", false, "MSI")(":*Z:x/"), Hwnd := HMenuAHKHwnd, Told("Keys which work in the hotstring menu", HK18_)
	T_Sent := "", HK1_Esc(), Expect(DllCall("IsWindow", "Ptr", Hwnd), 0), Expect(T_Sent, "<0>{Raw}x/"), v_InputString := ""
}
Step("menu: MButton or F1, Esc", MenuKeysDirectly)
Step("window is closed and opened", () => (HS3GuiClose(), Expect(IsShown(HS3GuiHwnd), 0), F_GUIInit(), Expect(IsShown(HS3GuiHwnd), 1)))

;- - - - - - - - - - - - - - menus - - - - - - - - - - - - - -
FromMenu(Item, Fn, Position := 1, Menu := "") => (Set("V1_A_ThisMenuItem", Item, "V1_A_ThisMenuItemPos", Position, "V1_A_ThisMenu", Menu), Fn())
Step("menu: levels", () => (FromMenu("2", F_SetSendLevel), Expect(Saved("Configuration", "SendLevel"), 2), FromMenu("0", F_SetSendLevel), Expect(Saved("Configuration", "SendLevel"), 0), FromMenu("1", F_SetMinSendLevel), Expect(Saved("Configuration", "MinSendLevel"), 1), FromMenu("0", F_SetMinSendLevel), Expect(Saved("Configuration", "MinSendLevel"), 0)))
Step("menu: margins", () => (FromMenu("5", F_SizeOfMargin, , "SizeOfMX"), FromMenu("5", F_SizeOfMargin, , "SizeOfMY"), Expect(Saved("GraphicalUserInterface", "GuiSizeOfMarginX"), 5), Expect(Saved("GraphicalUserInterface", "GuiSizeOfMarginY"), 5)))
Step("menu: font", () => (FromMenu("Verdana", F_FontType), Expect(Saved("GraphicalUserInterface", "GuiFontType"), "Verdana"), FromMenu("Calibri", F_FontType)))
Step("menu: dark and light style", () => (FromMenu(TransA["Dark"], F_StyleOfGUI, 2), Expect(Saved("GraphicalUserInterface", "GuiFontColor"), "White"), FromMenu(TransA["Light (default)"], F_StyleOfGUI, 1), Expect(Saved("GraphicalUserInterface", "GuiFontColor"), "Black")))
Step("menu: introduction", () => (F_MenuShowIntro(), F_MenuShowIntro()))
Step("introduction: checkbox", () => (F_GuiShowIntro(), Press(IdIntroCheckbox), Expect(Saved("Configuration", "ShowIntro"), V1_GuiControlGet("", IdIntroCheckbox)), ShowIntroGuiClose()))
Step("menu: folders", () => (Told("Config.ini", F_OpenConfigIniInEditor), Told("explore", F_OpenConfigIniLocation), Told("explore", F_OpenLibrariesFolderInExplorer), Told("Log", F_OpenLogFolder), Told("Hotstrings-Libraries", F_PublicLibraries)))
Step("menu: paths to the clipboard", () => (FromMenu(TransA["Copy Libraries folder path to Clipboard"], F_PathtoClipboard), Expect(T_Clipboard, ini_HADL), FromMenu(TransA["Copy Log folder path to Clipboard"], F_PathtoClipboard), Expect(SubStr(T_Clipboard, -4), "\Log"), FromMenu(TransA["Copy Config.ini folder path to Clipboard"], F_PathtoClipboard), Expect(T_Clipboard . "Config.ini", ini_HADConfig)))
Step("update: checkboxes", () => (F_GuiVersionUpdate(), F_CheckUpdOnStart(), Expect(Saved("Configuration", "CheckRepo"), ini_CheckRepo), F_CheckUpdOnStart(), F_DwnlUpdOnStart(), Expect(Saved("Configuration", "DownloadRepo"), ini_DownloadRepo), F_DwnlUpdOnStart(), VersionUpdateGuiClose()))
FromClipboard()
{
	global
	WinExist("ahk_id" HS3GuiHwnd), T_Clipboard := "one`r`ntwo", T_Answer := "No", F_PasteFromClipboard(), Expect(V1_GuiControlGet("", IdEdit2), "one``ntwo", "answer No")
	T_Answer := "Yes", WinExist("ahk_id" HS3GuiHwnd), F_PasteFromClipboard(), Expect(V1_GuiControlGet("", IdEdit2), "one two", "answer Yes"), F_Clear()
}
Step("clipboard into the field", FromClipboard)
Step("question about characters with a special meaning", () => (Expect(F_MessageAboutEscapedCharacter("{"), 0), Set("T_Answer", "No"), Expect(F_MessageAboutEscapedCharacter("{"), 1)))
Step("undo: braces", () => (Expect(F_PrepareUndo("a{Backspace 2}b"), "ab"), Expect(F_PrepareUndo("a{!}b"), "a!b")))
Step("question mark option", () => (F_PTTTQ("xmsc"), a_Tips.Length))
Step("right Windows key", () => (Set("v_InputString", "abc", "ini_RWin_EndChar", true, "T_Sent", ""), F_ProcessRWin(), Expect(RegExMatch(T_Sent, "^<[123]>\{Space\}$") > 0, 1, "level 0 would not be recognized: " T_Sent), Set("T_Sent", ""), F_RWinEndChar(), Expect(T_Sent, "<0>{BS}"), Set("v_InputString", "", "ini_RWin_EndChar", false)))
UnknownWord()	;the key was pressed after a word which is not a triggerstring: the next hotstring must not lose its space
{
	global
	Set("v_InputString", "abc", "ini_RWin_EndChar", true, "f_EndChar", false), F_ProcessRWin(), F_OneCharPressed(v_InputH, " "), Expect(f_EndChar, 1, "the space made by the key"), F_OneCharPressed(v_InputH, "b"), Expect(f_EndChar, 0, "the next word"), Set("v_InputString", "", "ini_RWin_EndChar", false)
}
Step("key to trigger a definition: unknown word", UnknownWord)
Step("silent mode from the menu", () => (FromMenu(TransA["Reload in silent mode"], F_ReloadApplication), FromMenu(TransA["Reload in default mode"], F_ReloadApplication)))
Step("default configuration", () => (F_RestoreDefaultConfig(), Expect(FileExist(ini_HADConfig) != "", 1)))
