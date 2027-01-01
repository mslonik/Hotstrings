Shot(Name, Hwnd)
{
	local X, Y, W, H, hdc, mdc, bmp, pTok := 0, pBmp := 0, si := Buffer(24, 0), clsid := Buffer(16)
	WinGetPos(&X, &Y, &W, &H, Hwnd)
	hdc := DllCall("GetDC", "Ptr", 0, "Ptr"), mdc := DllCall("CreateCompatibleDC", "Ptr", hdc, "Ptr"), bmp := DllCall("CreateCompatibleBitmap", "Ptr", hdc, "Int", W, "Int", H, "Ptr")
	DllCall("SelectObject", "Ptr", mdc, "Ptr", bmp), DllCall("RedrawWindow", "Ptr", Hwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x185), Sleep(150), DllCall("PrintWindow", "Ptr", Hwnd, "Ptr", mdc, "UInt", 0)
	DllCall("LoadLibrary", "Str", "gdiplus"), NumPut("UInt", 1, si), DllCall("gdiplus\GdiplusStartup", "Ptr*", &pTok, "Ptr", si, "Ptr", 0)
	DllCall("gdiplus\GdipCreateBitmapFromHBITMAP", "Ptr", bmp, "Ptr", 0, "Ptr*", &pBmp)
	DllCall("ole32\CLSIDFromString", "WStr", "{557CF406-1A04-11D3-9A73-0000F81EF32E}", "Ptr", clsid)
	DllCall("gdiplus\GdipSaveImageToFile", "Ptr", pBmp, "WStr", A_ScriptDir "\" Name ".png", "Ptr", clsid, "Ptr", 0)
	DllCall("gdiplus\GdipDisposeImage", "Ptr", pBmp), DllCall("gdiplus\GdiplusShutdown", "Ptr", pTok), DllCall("DeleteObject", "Ptr", bmp), DllCall("DeleteDC", "Ptr", mdc), DllCall("ReleaseDC", "Ptr", 0, "Ptr", hdc)
	T_Log(Name " " W "x" H)
}
F_GUIInit()
V1_GuiControl("ChooseString", IdDDL2, "AcademicDegrees.csv"), F_SelectLibrary(), V1_Gui("HS3: Default"), V1_LV_Modify(2, "+Select +Focus"), F_LV1_CopyContentToHS3(), Sleep(300)
Shot("main", HS3GuiHwnd)
for c in T_V1.Guis["HS3"].Controls
{
	c.GetPos(&cx, &cy, &cw, &ch)
	if (A_Index <= 12)
		T_Log(c.Type " " SubStr(StrReplace(c.Text, "`n", " "), 1, 25) " " cx "," cy " " cw "x" ch " visible " c.Visible)
}
F_Searching(), V1_GuiControl("", IdSearchE1, "ma"), F_SearchPhrase(), Sleep(200), Shot("search", HS3SearchHwnd), HS3SearchGuiEscape()
F_GuiEvents(), Sleep(200), Shot("events", GuiEventsHwnd), ChooseTab("GuiEvents", "EvTab3", 2), Sleep(200), Shot("sounds", GuiEventsHwnd), GuiEventsGuiClose()
F_EventsStyling("x", 1, "Configuration"), Sleep(200), Shot("styling", EvStylingHwnd), EventsStylingGuiClose()
F_GuiAbout(), Sleep(200), Shot("about", MyAboutGuiHwnd), MyAboutGuiClose()
loop 30	;more names than rows
	ini_LoadLib["Example library " A_Index ".csv"] := 1
F_MoveList(), Sleep(200), Shot("move", MoveLibsHwnd), MoveLibsGuiCancel()
F_LoadLayers(), o_LibraryLayer["AbbreviationsPolish"] := 2, F_GuiLayers(), o_LayersWindow.Tab.Choose(2), Sleep(200), Shot("layers_all", o_LayersWindow.Gui.Hwnd), F_GuiLayersClose()
loop 30
	ini_LoadLib.Delete("Example library " A_Index ".csv")
loop parse, "Emails,First capital,Punctuation,Technical terms", ","
	ini_LoadLib[A_LoopField ".csv"] := 1
o_LibraryLayer["AbbreviationsPolish"] := 1, o_LibraryLayer["First capital"] := 2, o_LibraryLayer["Punctuation"] := 3, F_GuiLayers(), Sleep(200), Shot("layers1", o_LayersWindow.Gui.Hwnd), o_LayersWindow.Tab.Choose(2), Sleep(200), Shot("layers", o_LayersWindow.Gui.Hwnd), F_GuiLayersClose()
loop parse, "Emails,First capital,Punctuation,Technical terms", ","
	ini_LoadLib.Delete(A_LoopField ".csv")
v_InputString := "bom/", F_HMenu_Output.Bind("Bill of Materials¦Byte Order Mark", false, "MSI")(":*Z:bom/"), Sleep(100), F_HMenu_Keyboard("MSI", "Down"), Sleep(200), Shot("menu", HMenuAHKHwnd), V1_Gui("HMenuAHK: Destroy")
V1_SetVar("ini_TTCn", 3), F_PTTT("ms"), F_ShowTriggerstringTips2(a_Tips, a_TipsOpt, a_TipsEnDis, a_TipsHS, 3), V1_Gui("TT_C3: Show"), Sleep(200), Shot("tips", TT_C3Hwnd)
F_InternalHot(), Sleep(200), ShotInfo("apphotstrings", TransA["Application hotstrings"]), F_ShowAppHotkeys(), Sleep(300), ShotInfo("apphotkeys", TransA["Application hotkeys"])
v_LogCounter := 1204, v_CntCumGain := 28310, AppStartTime := DateAdd(A_Now, -205, "Minutes"), v_TotalHotstringCnt := 7856, F_AppStats(), Sleep(200), ShotInfo("statistics", TransA["Application statistics"])
V1_SetVar("V1_A_ThisMenuItem", TransA["Key to trigger definition"] "`t"), V1_SetVar("V1_A_Gui", "HS3"), ini_HK_TriggerDef := "~RWin", F_GuiShortDef(V1_A_ThisMenuItem), Sleep(200), Shot("shortcut", ShortDefHwnd), ShortDefGuiEscape()
ShotInfo(Name, Title) => (Shot(Name, WinGetID("HotstringsV2: " Title)), WinClose("HotstringsV2: " Title))
F_GuiVersionUpdate(), V1_GuiControl("", IdVerUpd4, AppVersion), Sleep(200), Shot("version", VersionUpdateHwnd), VersionUpdateGuiClose()
FileAppend("x", A_ScriptDir "\logo.png"), v_InputString := "logo/", T_ThisHotkey := ":*:logo/", F_PictureShow(A_ScriptDir "\logo.png", false, "P", ":*:logo/"), Sleep(200), Shot("picture", HMenuPHwnd), F_PictureChosen(0)
ini_UseManager := true, o_Excluded.Rules := [T_ExcludedPrograms.Rule("game.exe"), T_ExcludedPrograms.Rule("chrome.exe", "My Bank"), T_ExcludedPrograms.Rule("texstudio.exe", , "Only", ["Mathematical"])], F_GuiExcluded(), Sleep(200), Shot("excluded", o_ExcludedWindow.Gui.Hwnd)
T_ActiveWindow.DefineProp("Programs", {Call: (*) => []}), F_GuiRule(3), Sleep(200), Shot("rule", o_ExcludedWindow.Editor.Gui.Hwnd), F_GuiExcludedClose(), ini_UseManager := false
F_ToggleRightColumn(), Sleep(300), Shot("small", HS4GuiHwnd)
