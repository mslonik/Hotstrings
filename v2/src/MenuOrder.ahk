; Menus with hotstrings (MSI, MCL) sorted by usage: menu Configuration, Sort menu hotstrings by usage. Off by default: then the order of the definition is used, and nothing is counted. Numbers: lib\MenuUse.ahk.
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadMenuOrder()
{
	global	ini_MenuByUsage, ini_HADConfig, o_MenuUse, o_Store
	ini_MenuByUsage := V1_IniRead(ini_HADConfig, "Configuration", "MenuSortByUsage", "0") = "1"
,	o_MenuUse := T_MenuUse(o_Store.Db)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_MenuInOrder(Trigger, Text)	;Text: positions as in the definition
{
	global	ini_MenuByUsage, o_MenuUse, c_MHDelimiter, v_MenuTrigger
	local	Item := "", Out := ""
	v_MenuTrigger := Trigger
	if (!ini_MenuByUsage)
		return Text
	for Item in T_MenuUse.Sort(StrSplit(Text, c_MHDelimiter), o_MenuUse.Times(Trigger))
		Out .= (A_Index = 1 ? "" : c_MHDelimiter) . Item
	return Out
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CountMenuUse(Item)	;position as in the definition, before constants and capital letters are changed
{
	global	ini_MenuByUsage, o_MenuUse, v_MenuTrigger
	if (ini_MenuByUsage) and (v_MenuTrigger != "")
		o_MenuUse.Add(v_MenuTrigger, Item)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_MenuSortByUsage(Item, *)	;menu Configuration, Sort menu hotstrings by usage
{
	global	ini_MenuByUsage, ini_HADConfig
	if (!F_IsNewState(Item, ini_MenuByUsage))
		return
	ini_MenuByUsage := !ini_MenuByUsage
	V1_IniWrite(ini_MenuByUsage, ini_HADConfig, "Configuration", "MenuSortByUsage")
	F_ShowMenuOrder()
}
F_ShowMenuOrder()
{
	global	ini_MenuByUsage
	F_ShowEnDis("Configuration", F_Text("Sort menu hotstrings by usage"), "SubmenuMenuOrder", ini_MenuByUsage)
}
