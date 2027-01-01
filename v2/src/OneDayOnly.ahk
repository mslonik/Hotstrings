; Temporary library OneDayOnly: its definitions are deleted each day, at each start or on request. Menu Configuration, Library OneDayOnly. Off by default. Rules: lib\OneDayOnly.ahk.
; Before definitions are deleted, a copy of the library goes to the Recycle Bin. Without the copy nothing is deleted.
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadOneDayOnly()	;at the start, before definitions are loaded
{
	global	ini_OneDayOnly, ini_HADConfig, o_Store, v_OneDayOnlyInfo
	local	Mode := V1_IniRead(ini_HADConfig, "OneDayOnly", "Mode", "Off"), Number := 0

	ini_OneDayOnly := F_IsInList(Mode, T_OneDayOnly.Modes) ? Mode : "Off"
	if (ini_OneDayOnly != "Off") and (!o_Store.Has(T_OneDayOnly.Name))	;it was deleted or renamed
		F_SaveOneDayOnly("Off")
	if (T_OneDayOnly.IsDue(ini_OneDayOnly, V1_IniRead(ini_HADConfig, "OneDayOnly", "Day", ""), SubStr(A_Now, 1, 8), !T_OneDayOnly.IsReload(DllCall("GetCommandLineW", "Str")))) and (Number := F_EmptyOneDayOnly(false))
		v_OneDayOnlyInfo := "`n" . F_OneDayOnlyEmptied(Number)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SaveOneDayOnly(Mode)
{
	global	ini_OneDayOnly, ini_HADConfig
	ini_OneDayOnly := Mode
	V1_IniWrite(Mode, ini_HADConfig, "OneDayOnly", "Mode"), V1_IniWrite(SubStr(A_Now, 1, 8), ini_HADConfig, "OneDayOnly", "Day")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_OneDayOnlyEmptied(Number) => Format(F_Text("Library {1} has been emptied. Deleted definitions: {2}. A copy is in the Recycle Bin."), T_OneDayOnly.Name, Number)
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EmptyOneDayOnly(IsLoaded)	;returns number of deleted definitions. IsLoaded: false = at the start, definitions are not in memory yet
{
	global	o_Store, ini_HADL, ini_HADConfig
	local	Name := T_OneDayOnly.Name, Number := o_Store.Definitions(Name).Length, e := ""

	V1_IniWrite(SubStr(A_Now, 1, 8), ini_HADConfig, "OneDayOnly", "Day")
	if (!Number)
		return 0
	try
		T_OneDayOnly.KeepCopy(o_Store, Name, ini_HADL)
	catch as e
	{
		V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], Format(F_Text("Library {1} has not been emptied, because its copy could not be moved to the Recycle Bin."), Name) . "`n`n" . e.Message)
		return 0
	}
	if (IsLoaded)
		F_UnloadHotstringsFromFile(Name . ".csv")
	o_Store.Empty(Name)
	try	;otherwise the old file would be loaded again after it is changed by another program
		o_Store.ExportCsv(Name, F_LibraryFile(Name)), o_Store.MarkSynchronized(Name, F_LibraryFile(Name))
	if (IsLoaded)
	{
		F_RefreshTips()
		if (F_SelectedLibrary() = Name)	;list of definitions in the main window
			F_SelectLibrary()
	}
	return Number
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CheckOneDayOnly()	;each minute: is it the next day already?
{
	global	ini_OneDayOnly, ini_HADConfig, HS3GuiHwnd, HS4GuiHwnd
	local	Number := 0
	if (!T_OneDayOnly.IsDue(ini_OneDayOnly, V1_IniRead(ini_HADConfig, "OneDayOnly", "Day", ""), SubStr(A_Now, 1, 8), false))
		return
	if (WinActive("ahk_id" HS3GuiHwnd)) or (WinActive("ahk_id" HS4GuiHwnd))	;somebody is just editing definitions: a minute later
		return
	if (Number := F_EmptyOneDayOnly(true))
		V1_TrayTip(A_ScriptName, F_OneDayOnlyEmptied(Number), "", "1")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_OneDayOnlyTexts() => Map("Off", TransA["disable"], "Day", F_Text("Empty it each day"), "Start", F_Text("Empty it at each start"), "Request", F_Text("Empty it only on request"))
F_AddOneDayOnly()	;menu Configuration, Library OneDayOnly
{
	local	Mode := "", Texts := F_OneDayOnlyTexts()
	for Mode in T_OneDayOnly.Modes
		V1_Menu("SubmenuOneDayOnly", "Add", Texts[Mode], "F_MenuOneDayOnly")
	V1_Menu("SubmenuOneDayOnly", "Add")
	V1_Menu("SubmenuOneDayOnly", "Add", F_Text("Empty it now") . "…", "F_EmptyOneDayOnlyNow")
	V1_Menu("Configuration", "Add", F_Text("Library OneDayOnly"), ":SubmenuOneDayOnly")
	F_ShowOneDayOnly()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ShowOneDayOnly()	;ticks; also after the library was deleted or renamed
{
	global	ini_OneDayOnly, o_Store
	local	Mode := "", Text := ""
	if (ini_OneDayOnly != "Off") and (!o_Store.Has(T_OneDayOnly.Name))
		F_SaveOneDayOnly("Off")
	for Mode, Text in F_OneDayOnlyTexts()
		V1_Menu("SubmenuOneDayOnly", Mode = ini_OneDayOnly ? "Check" : "UnCheck", Text)
	V1_Menu("SubmenuOneDayOnly", ini_OneDayOnly = "Off" ? "Disable" : "Enable", F_Text("Empty it now") . "…")
	V1_Menu("Configuration", ini_OneDayOnly = "Off" ? "UnCheck" : "Check", F_Text("Library OneDayOnly"))
	SetTimer(F_CheckOneDayOnly, ini_OneDayOnly = "Day" ? 60000 : 0)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_MenuOneDayOnly(Item, *)
{
	global	ini_OneDayOnly, o_Store
	local	Mode := "", Text := "", New := "", Name := T_OneDayOnly.Name, Number := 0, Info := ""
	for Mode, Text in F_OneDayOnlyTexts()
		if (Text = Item)
			New := Mode
	if (New = "") or (New = ini_OneDayOnly)	;nothing has to be changed
		return
	F_SaveOneDayOnly(New)
	if (New = "Off")
		Info := Format(F_Text("Library {1} stays, but its definitions are not deleted any more."), Name)
	else
	{
		if (!o_Store.Has(Name))
			o_Store.CreateLibrary(Name), F_RefreshLibraries(), Info := TransA["The library"] . A_Space . Name . ".csv" . A_Space . TransA["has been created."] . "`n`n"
		Number := o_Store.Definitions(Name).Length
		Info .= Format(New = "Day" ? F_Text("All definitions in the library {1} will be deleted each day, after midnight or at the first start of the day.") : New = "Start" ? F_Text("All definitions in the library {1} will be deleted at each start of the application. Reloading does not count.") : F_Text("Definitions in the library {1} will be deleted only if you choose: menu Configuration → Library OneDayOnly → Empty it now."), Name)
			. "`n`n" . F_Text("Before that a copy of the library goes to the Recycle Bin.") . (Number ? "`n`n" . Format(F_Text("Definitions which are in this library now: {1}"), Number) : "")
	}
	F_ShowOneDayOnly()
	V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], Info)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_EmptyOneDayOnlyNow(*)
{
	global	o_Store
	local	Number := o_Store.Definitions(T_OneDayOnly.Name).Length
	if (!Number)
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], Format(F_Text("Library {1} is already empty."), T_OneDayOnly.Name))
		return
	}
	V1_MsgBox(c_MB_DB_2nd + c_MB_I_Question + c_MB_B_YesNo, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["question"], Format(F_Text("All definitions in the library {1} will be deleted now. Their number: {2}. Do you want to continue?"), T_OneDayOnly.Name, Number))
	if (V1_MsgResult = "Yes") and (Number := F_EmptyOneDayOnly(true))
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], F_OneDayOnlyEmptied(Number))
}
