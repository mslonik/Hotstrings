;Silent mode: the application is started with the parameter l (RunApp.ps1 adds it for this file). Main window and its shortcut are not available, hotstrings work
TrayItems()
{
	local Out := "", Text := Buffer(1024)
	loop DllCall("GetMenuItemCount", "Ptr", A_TrayMenu.Handle)
		DllCall("GetMenuStringW", "Ptr", A_TrayMenu.Handle, "UInt", A_Index - 1, "Ptr", Text, "Int", 500, "UInt", 0x400), Out .= "|" StrGet(Text, "UTF-16")
	return Out
}
Step("parameter", () => (Expect(v_SilentMode, "l"), Expect(V1_NotSilent(), 0, "Win + Ctrl + H")))
Step("menu of the tray icon", () => (Expect(InStr(TrayItems(), "|HotstringsV2: Silent mode|Reload in default mode`tShift+Ctrl+R||Hotstrings active`tF10|Triggerstring tips active`tF11|Exit") = 1, 1, TrayItems())))
Step("main window is not displayed", () => Expect(IsShown(HS3GuiHwnd) + IsShown(HS4GuiHwnd), 0))
Step("About: mode", () => (F_GuiAbout(), Expect(ControlGetText(IdAboutT4), TransA["silent"]), MyAboutGuiClose()))
Step("definitions are active", () => (Expect(v_TotalHotstringCnt > 100, 1, v_TotalHotstringCnt), Expect(T_States.Get("phd", 0), 1)))
Step("suspend and activate", () => (F_SuspendTipsAndHotkeys("disable"), Expect(f_HotstringsSuspended, 1), F_SuspendTipsAndHotkeys("enable"), Expect(f_HotstringsSuspended, 0)))
