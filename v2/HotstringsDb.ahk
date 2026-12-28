/*
	Purpose:	Import / export between library files (.csv) and database. Does not touch keyboard.
	Usage:	HotstringsDb.ahk import <database> <folder or .csv file> [layer]
			HotstringsDb.ahk export <database> <folder> [library name]
	Notes:	layer: 1 = Hotstrings (default), 2 = Hotstrings2 (first capital), 3 = Hotstrings3 (keys)
			Import replaces the library with the same name. Files with malformed lines are refused and reported. Exit code = number of refused files.
*/
#Requires AutoHotkey v2.0
#SingleInstance Off
#NoTrayIcon
#Include lib\HotstringStore.ahk

OnError((e, *) => (Print("ERROR " e.Message " " e.Extra), ExitApp(99)))
Main()

Print(Text) => FileAppend(Text "`n", "*", "UTF-8")

Main()
{
	local Failed := 0, S, Name, R, Pattern, Layer
	if (A_Args.Length < 3 or A_Args[1] != "import" and A_Args[1] != "export")
		Print("Usage: import <database> <folder or file> [layer] | export <database> <folder> [library]"), ExitApp(2)
	if (A_Args[1] = "export" and !FileExist(A_Args[2]))
		throw TargetError("Database does not exist", -1, A_Args[2])
	S := T_HotstringStore(A_Args[2])
	if (A_Args[1] = "import")
	{
		Layer := A_Args.Has(4) ? Integer(A_Args[4]) : 1
		Pattern := InStr(FileExist(A_Args[3]), "D") ? A_Args[3] "\*.csv" : A_Args[3]
		loop files Pattern
			try
				R := S.ImportCsv(A_LoopFileFullPath, false, Layer), Print(R.Name ": " R.Count)
			catch as e
				Failed++, Print("REFUSED " A_LoopFileName ": " e.Message)
	}
	else
	{
		DirCreate(A_Args[3])
		for Name in (A_Args.Has(4) ? [A_Args[4]] : S.Libraries())
			S.ExportCsv(Name, A_Args[3] "\" Name ".csv"), Print(Name)
	}
	S.Close()
	ExitApp(Failed)
}
