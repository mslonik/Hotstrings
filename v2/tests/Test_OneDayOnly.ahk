#Requires AutoHotkey v2.0
#Include TestCommon.ahk
#Include ..\lib\HotstringStore.ahk
#Include ..\lib\OneDayOnly.ahk
/*
	Purpose:	When the library OneDayOnly has to be emptied. Words of the request (14): "a temporary library to be wiped each day/interval/startup/button on GUI".
*/
global O := T_OneDayOnly, T_Dir := A_Temp "\hotstrings_test_oneday_" ProcessExist()
DirCreate(T_Dir), OnExit((*) => DirDelete(T_Dir, true))
T_RunAll()

Test_SwitchedOff() => (T_Equal(O.IsDue("Off", "20260101", "20270101", true), 0), T_Equal(O.IsDue("", "", "20270101", true), 0, "no setting"))

Test_EachDay()
{
	T_Equal(O.IsDue("Day", "20270101", "20270101", true), 0, "the same day, started again"), T_Equal(O.IsDue("Day", "20270101", "20270102", true), 1, "the first start of the next day"), T_Equal(O.IsDue("Day", "20270101", "20270102", false), 1, "midnight, the program works all the time")
	T_Equal(O.IsDue("Day", "20261231", "20270101", false), 1, "the next year"), T_Equal(O.IsDue("Day", "20270105", "20270101", true), 0, "clock was moved back"), T_Equal(O.IsDue("Day", "", "20270101", true), 0, "unknown date: nothing is deleted")
}

Test_EachStart() => (T_Equal(O.IsDue("Start", "20270101", "20270101", true), 1), T_Equal(O.IsDue("Start", "20270101", "20270102", false), 0, "only at the start"))

Test_OnlyOnRequest() => T_Equal(O.IsDue("Request", "20260101", "20270101", true), 0)

Test_ReloadIsNotAStart()
{
	T_Equal(O.IsReload('"C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe" /restart "C:\x\HotstringsV2.ahk"'), 1), T_Equal(O.IsReload('"C:\x\HotstringsV2.exe" /r'), 1), T_Equal(O.IsReload('"C:\x\HotstringsV2.exe" /restart l'), 1)
	T_Equal(O.IsReload('"C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe" "C:\x\HotstringsV2.ahk"'), 0), T_Equal(O.IsReload('"C:\x\HotstringsV2.exe" l'), 0), T_Equal(O.IsReload('"C:\my /r files\HotstringsV2.exe"'), 0, "a part of a folder name")
}

Test_EmptyLibrary()
{
	local Store := T_HotstringStore(T_Dir "\a.db")
	Store.CreateLibrary("OneDayOnly", "/* header */`r`n"), Store.CreateLibrary("Other"), Store.Add("OneDayOnly", "*", "a/", "SI", "x"), Store.Add("OneDayOnly", "*", "b/", "SI", "y"), Store.Add("Other", "*", "a/", "SI", "z")
	T_Equal(Store.Empty("OneDayOnly"), 2, "number of deleted definitions"), T_Equal(Store.Definitions("OneDayOnly").Length, 0), T_Equal(Store.Definitions("Other").Length, 1, "another library"), T_Equal(Store.Has("OneDayOnly"), 1, "the library stays"), T_Equal(Store.Preamble("OneDayOnly"), "/* header */`r`n", "header stays"), T_Equal(Store.Empty("OneDayOnly"), 0), Store.Close()
}

Test_CopyForTheRecycleBin()	;the copy can be restored and loaded as a library
{
	local Store := T_HotstringStore(T_Dir "\b.db"), Recycled := [], Old := O.GetOwnPropDesc("Recycle"), Again
	Store.CreateLibrary("OneDayOnly"), Store.Add("OneDayOnly", "*", "zażółć/", "SI", "gęślą"), Store.Add("OneDayOnly", "*", "b/", "SI", "y")
	O.DefineProp("Recycle", {Call: (This, File) => (Recycled.Push(File), FileCopy(File, T_Dir "\restored.csv", true), FileDelete(File))}), O.KeepCopy(Store, "OneDayOnly", T_Dir), O.DefineProp("Recycle", Old)
	T_Equal(Recycled.Length, 1), T_Equal(RegExMatch(Recycled[1], "\\OneDayOnly \d{4}-\d\d-\d\d \d\d-\d\d-\d\d\.csv$") > 0, 1, Recycled[1]), T_Equal(FileExist(Recycled[1]), "", "nothing is left in the folder")
	Again := Store.ImportCsv(T_Dir "\restored.csv"), T_Equal(Again.Count, 2), T_Equal(Store.Definitions("restored")[2].Trigger, "zażółć/"), Store.Close()
}
