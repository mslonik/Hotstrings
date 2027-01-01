/*
	Purpose:	Temporary library OneDayOnly: when it has to be emptied, and the copy which goes to the Recycle Bin.
	Notes:	Modes: Off (an ordinary library or none), Day (each day), Start (at each start), Request (only when the user asks for it). Menu and messages: src\OneDayOnly.ahk.
*/
#Requires AutoHotkey v2.0

class T_OneDayOnly
{
	static Name := "OneDayOnly", Modes := ["Off", "Day", "Start", "Request"]

	static IsDue(Mode, LastDay, Today, IsStart)	;days as YYYYMMDD. LastDay: when it was emptied or switched on
	{
		if (Mode = "Start")
			return IsStart ? 1 : 0
		return Mode = "Day" and IsNumber(LastDay) and Today > LastDay ? 1 : 0
	}

	static IsReload(CommandLine) => RegExMatch(RegExReplace(CommandLine, '"[^"]*"'), "i)(^|\s)/r(estart)?(\s|$)") ? 1 : 0	;the application was restarted, e.g. after a change of its settings: definitions have to stay

	static KeepCopy(Store, Library, Folder)	;throws an error if it was not possible, and then nothing may be deleted
	{
		local File := (DriveGetType(SubStr(Folder, 1, 3)) = "Fixed" ? Folder : A_Temp) "\" Library " " FormatTime(, "yyyy-MM-dd HH-mm-ss") ".csv"	;a pendrive has no Recycle Bin
		Store.ExportCsv(Library, File), this.Recycle(File)
	}

	static Recycle(File) => FileRecycle(File)	;replaced in tests
}
