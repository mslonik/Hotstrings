#Requires AutoHotkey v2.0
#Include TestCommon.ahk
#Include ..\lib\HotstringStore.ahk
#Include ..\lib\MenuUse.ahk
/*
	Purpose:	Order of positions in menus with hotstrings. Words of the request (20): "when triggered, the menu is sorted according to previous usages. On selection, the respective timer is incremented, and the order is sorted again."
*/
global T_File := A_Temp "\hotstrings_test_menuuse_" ProcessExist() ".db"
OnExit((*) => T_Clean())
T_RunAll()

T_Clean()
{
	local Name
	for Name in ["", "-wal", "-shm"]
		try FileDelete(T_File Name)
}
T_Text(Items)
{
	local Item, Text := ""
	for Item in Items
		Text .= (Text = "" ? "" : ",") Item
	return Text
}

Test_NothingWasUsed() => T_Equal(T_Text(T_MenuUse.Sort(["b", "a", "c"], Map())), "b,a,c", "order of the definition")

Test_MostUsedFirst() => T_Equal(T_Text(T_MenuUse.Sort(["a", "b", "c", "d"], Map("c", 1, "d", 5))), "d,c,a,b")

Test_TheSameNumberKeepsTheOrder() => T_Equal(T_Text(T_MenuUse.Sort(["a", "b", "c", "d", "e"], Map("e", 2, "b", 2, "d", 2))), "b,d,e,a,c")

Test_CaseMatters() => T_Equal(T_Text(T_MenuUse.Sort(["Abc", "abc"], Map("abc", 1))), "abc,Abc")

Test_OriginalListIsNotChanged()
{
	local Items := ["a", "b"]
	T_MenuUse.Sort(Items, Map("b", 1)), T_Equal(T_Text(Items), "a,b")
}

Test_CountsAreRemembered()
{
	local Store := T_HotstringStore(T_File), Use := T_MenuUse(Store.Db)
	T_Equal(Use.Times("bom/").Count, 0), Use.Add("bom/", "Byte Order Mark"), Use.Add("bom/", "Byte Order Mark"), Use.Add("bom/", "Zażółć ‖ gęślą"), Use.Add("BOM/", "x"), Store.Close()
	Store := T_HotstringStore(T_File), Use := T_MenuUse(Store.Db)
	T_Equal(Use.Times("bom/").Count, 2), T_Equal(Use.Times("bom/")["Byte Order Mark"], 2), T_Equal(Use.Times("bom/")["Zażółć ‖ gęślą"], 1), T_Equal(Use.Times("BOM/")["x"], 1, "another triggerstring"), T_Equal(Store.Changed().Length, 0, "library files do not change"), Store.Close()
}
