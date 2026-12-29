F_ChangeLibNameOK()
{
	global	;assume-global mode of operation
	local	OldName := F_SelectedLibrary(), key := 0, value := ""

	V1_Gui("ALib: Submit", "NoHide")
	if (!F_IsLibraryNameCorrect(v_NewLib))
		return
	if (o_Store.Has(v_NewLib)) and (StrLower(v_NewLib) != StrLower(OldName))
	{
		V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], TransA["A library with that name already exists!"])
		return
	}
	if (FileExist(F_LibraryFile(OldName)))
	{
		V1_FileMove(F_LibraryFile(OldName), F_LibraryFile(v_NewLib))
		if (V1_ErrorLevel)
		{
			V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["error"], TransA["Something went wrong on time of file rename. Perhaps file was occupied by any process?"])
			return
		}
	}
	o_Store.Rename(OldName, v_NewLib)
	for key, value in a_Library
		if (value = OldName)
			a_Library[key] := v_NewLib
	if (WinExist("ahk_id" HS3GuiHwnd))
		V1_Gui("HS3: -Disabled")
	if (WinExist("ahk_id" HS4GuiHwnd))
		V1_Gui("HS4: -Disabled")
	V1_Gui("ALib: Destroy")
	F_RefreshLibraries()
	V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The library"] . "`n`n" . OldName . "`n`n" . TransA["has been renamed to"] . "`n`n" . v_NewLib)
}
; - - - - - - - - - - - - - - helpers of the database - - - - - - - - - - - - - -
F_Text(Text)	;translation, or the text itself if the language file does not contain it yet
{
	global	TransA
	return TransA[Text] = "" ? Text : TransA[Text]
}

F_SelectedLibrary()	;name without .csv and DISABLED, "" if nothing is selected
{
	global	IdDDL2
	local	M := ""
	return RegExMatch(V1_GuiControlGet("", IdDDL2), "i)^(.+)\.csv\b", &M) ? M[1] : ""
}

F_LibraryFile(Name)
{
	global	ini_HADL
	return ini_HADL . "\" . Name . ".csv"
}

F_IsLibraryNameCorrect(Name)
{
	global	;assume-global mode of operation
	if (Trim(Name) = "")
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Enter a name for the new library"])
	else if (RegExMatch(Name, '[\\/:*?"<>|]'))
		V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], F_Text("Name of the library cannot contain any of the following characters") . ": \ / : * ? `" < > |")
	else
		return true
	return false
}

F_Doubled(Id, Triggerstring)	;list of other definitions with the same triggerstring (not case sensitive, as in AutoHotkey), "" if there are none
{
	global	o_Store, ini_LoadLib
	local	Item := "", Text := "", Count := 0
	for Item in o_Store.Find(Triggerstring)
		if (Item.Id != Id) and (++Count <= 10)
			Text .= "`n" . Item.Library . ".csv:  " . Item.Trigger . "  →  " . SubStr(Item.Hotstring, 1, 60) . (StrLen(Item.Hotstring) > 60 ? "…" : "") . (Item.Enabled and ini_LoadLib[Item.Library . ".csv"] ? "" : "  (" . F_Text("switched off") . ")")
	return Text = "" ? "" : "`n`n" . F_Text("The same triggerstring exists also in the following libraries") . ":" . Text . (Count > 10 ? "`n… (" . Count . ")" : "")
}

F_Confirm(Text, Triggerstring := "", Options := "", Hotstring := "", TheEnd := "", Disappears := false)	;confirmation of a change; it waits for OK or disappears after 5 s
{
	global	c_MB_I_Info, TransA
	if (Triggerstring != "")
		Text .= "`n`n" . TransA["triggerstring"] . ":" . A_Space . Triggerstring . "`n" . TransA["options"] . ":" . A_Space . Options . "`n" . TransA["hotstring"] . ":" . A_Space . Hotstring
	V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], Text . TheEnd, Disappears ? 5 : "")
}

F_KeyOfId(Id)	;position of the definition in tables, 0 if its library is not loaded
{
	global	a_Id
	local	key := 0, value := 0
	for key, value in a_Id
		if (value = Id)
			return key
	return 0
}

F_RowOfId(Id)	;row of the main List View, 0 if it is not there
{
	Loop V1_LV_GetCount()
		if (V1_LV_GetText(A_Index, 7) = Id)
			return A_Index
	return 0
}

F_AddToTables(Id, Library, Options, Triggerstring, OutFun, EnDis, Hotstring, Comment)
{
	global	;assume-global mode of operation
	a_Id.Push(Id), a_Library.Push(Library), a_Options.Push(Options), a_Triggerstring.Push(Triggerstring), a_OutputFunction.Push(OutFun)
	a_EnableDisable.Push(EnDis), a_Hotstring.Push(Hotstring), a_Comment.Push(Comment)
	v_TotalHotstringCnt := a_Id.Length
}

F_RemoveFromTables(key)
{
	global	;assume-global mode of operation
	local	Table := []
	for Table in [a_Id, a_Library, a_Options, a_Triggerstring, a_OutputFunction, a_EnableDisable, a_Hotstring, a_Comment]
		Table.RemoveAt(key)
	v_TotalHotstringCnt := a_Id.Length
}

F_SwitchOff(key)	;turns off hotstring. Some options have to run in "reversed" state, C2 is not known to AutoHotkey.
{
	global	;assume-global mode of operation
	local	Options := StrReplace(a_Options[key], "C2", ""), Pair := []

	if (a_EnableDisable[key] != "En")
		return
	for Pair in [["*", "*0"], ["B0", "B"], ["O", "O0"], ["Z", "Z0"]]
		Options := StrReplace(Options, Pair[1], Pair[2])
	F_ModifyHDef(a_Triggerstring[key], Options, a_Hotstring[key], a_OutputFunction[key], false, a_Library[key])
}

F_RefreshTips()	;creates table of triggerstring tips again
{
	global	;assume-global mode of operation
	local	key := 0, value := "", Visible := Map()

	for key, value in ini_ShowTipsLib
		if (value)
			Visible[StrLower(SubStr(key, 1, -4))] := true
	a_Combined := []
	for key, value in a_Library
		if (Visible.Has(StrLower(value)))
			a_Combined.Push(a_Triggerstring[key] . c_TextDelimiter . a_Options[key] . c_TextDelimiter . a_EnableDisable[key] . c_TextDelimiter . a_Hotstring[key])
	F_Sort_a_Triggers(&a_Combined, ini_TipsSortAlphabetically, ini_TipsSortByLength)
}

F_RefreshLibraries()	;after any change of the list of libraries
{
	F_ValidateIniLibSections()
	F_RefreshListOfLibraries()	; this function calls F_RefreshListOfLibraryTips() as both options are interrelated
	F_UpdateSelHotLibDDL()
	F_RefreshTips()
}
; - - - - - - - - - - - - - - database and library files - - - - - - - - - - - - - -
F_OpenStore()	;definitions are kept in the database Hotstrings.db; .csv files are used only for import and export
{
	global	;assume-global mode of operation
	local	Backup := v_ScriptDir . "\Hotstrings_backup.db", e := ""

	try
	{
		o_Store := T_HotstringStore(v_ScriptDir . "\Hotstrings.db")
		if (o_Store.Count()) and (!FileExist(Backup) or DateDiff(A_Now, FileGetTime(Backup, "M"), "Hours") >= 24)	;once a day
			o_Store.Backup(Backup)
	}
	catch as e
	{
		V1_MsgBox(c_MB_I_Error, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["error"], F_Text("The database with definitions cannot be opened.") . "`n`n" . v_ScriptDir . "\Hotstrings.db`n`n" . e.Message . "`n`n" . F_Text("Copy from the last day") . ":`n" . Backup)
		ExitApp(17)
	}
	F_ImportChangedLibraries()
}

F_ImportChangedLibraries(params*)	;loads library files which are new or were changed outside of Hotstrings; without parameters: at start-up, only important messages
{
	global	;assume-global mode of operation
	local	Name := "", Files := [], Newer := "", Imported := "", Refused := "", Path := ""

	Loop Files, ini_HADL . "\*.csv"
	{
		Name := SubStr(A_LoopFileName, 1, -4), Path := A_LoopFilePath
		if (!o_Store.Has(Name))
			F_ImportCsv(Name, Path, &Imported, &Refused)
		else
			try
				if (o_Store.IsFileChanged(Name, Path))
					Files.Push(Name)
			catch as e
				Refused .= Name . ".csv: " . e.Message . "`n"
	}
	if (Files.Length)
	{
		for Name in Files
			Newer .= Name . ".csv" . (F_IsInList(Name, o_Store.Changed()) ? "  (*)" : "") . "`n"
		V1_MsgBox(c_MB_B_YesNo + c_MB_I_Question, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["question"], F_Text("The following library files were changed outside of Hotstrings") . ":`n`n" . Newer . "`n" . F_Text("Do you want to load them? Definitions of these libraries will be replaced by content of the files.")
			. (InStr(Newer, "(*)") ? "`n`n(*) " . F_Text("This library was changed also in Hotstrings. These changes would be lost.") : ""))
		for Name in Files
			if (V1_MsgResult = "Yes")
				F_ImportCsv(Name, F_LibraryFile(Name), &Imported, &Refused)
			else
				o_Store.IgnoreFile(Name, F_LibraryFile(Name))
	}
	if (Refused)
		V1_MsgBox(c_MB_I_Exclamation, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], F_Text("The following library files were not loaded, because they contain errors") . ":`n`n" . Refused)
	if (!params.Length)
		return
	F_RefreshLibraries()
	if (F_SelectedLibrary() != "")
		F_SelectLibrary()
	if (Imported)
		V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], F_Text("The following libraries were loaded") . ":`n`n" . Imported)
	else if (!Refused)
		V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], F_Text("There are no new or changed library files."))
}

F_IsInList(Item, List)
{
	local	value := ""
	for value in List
		if (value = Item)
			return true
	return false
}

F_ImportCsv(Name, Path, &Imported, &Refused)	;file with errors is refused as a whole, so nothing is lost without notice
{
	global	;assume-global mode of operation
	local	Result := "", IsLoaded := F_IsInList(Name, a_Library), e := ""

	try
	{
		if (IsLoaded)
			F_UnloadHotstringsFromFile(Name . ".csv")
		Result := o_Store.ImportCsv(Path, false, 1, Name)
		o_Store.MarkSynchronized(Name, Path)
		Imported .= Name . ".csv: " . Result.Count . "`n"
	}
	catch as e
		Refused .= Name . ".csv: " . e.Message . "`n"
	if (IsLoaded) or (f_StoreIsLoaded and Result)
		F_LoadDefinitionsFromFile(Name . ".csv")
}

F_ExportChangedLibraries(params*)	;writes to .csv files only libraries which were changed in Hotstrings
{
	global	;assume-global mode of operation
	local	Name := "", Saved := "", Conflicts := "", Failed := "", Names := o_Store.Changed(), Skip := [], e := ""

	for Name in Names
		try
			if (FileExist(F_LibraryFile(Name))) and (o_Store.IsFileChanged(Name, F_LibraryFile(Name)))
				Skip.Push(Name), Conflicts .= Name . ".csv`n"
	if (Conflicts)
	{
		V1_MsgBox(c_MB_B_YesNo + c_MB_I_Question, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["question"], F_Text("The following library files were changed outside of Hotstrings") . ":`n`n" . Conflicts . "`n" . F_Text("Do you want to overwrite them with definitions from Hotstrings?"))
		if (V1_MsgResult = "Yes")
			Skip := []
	}
	for Name in Names
	{
		if (F_IsInList(Name, Skip))
			continue
		try
		{
			o_Store.ExportCsv(Name, F_LibraryFile(Name)), o_Store.MarkSynchronized(Name, F_LibraryFile(Name))
			Saved .= Name . ".csv`n"
		}
		catch as e
			Failed .= Name . ".csv: " . e.Message . "`n"
	}
	if (Failed)
		V1_MsgBox(c_MB_I_Exclamation, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], F_Text("The following library files could not be saved") . ":`n`n" . Failed)
	if (Saved)
		V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], F_Text("The following library files were saved") . ":`n`n" . Saved . "`n" . ini_HADL)
	else if (!Conflicts) and (!Failed)
		V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], F_Text("All library files are up-to-date."))
}

F_LibraryText(Path)	;content of a library in format of .csv: from the database, or from the file if it is not there
{
	global	;assume-global mode of operation
	local	Name := ""
	SplitPath(Path, , , , &Name)
	return o_Store.Has(Name) ? o_Store.LibraryToCsv(Name) : V1_FileRead(Path)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ExtractHeader(TheWholeFile)
{
	local LibraryHeader := "", BegCom := false
	Loop Parse, TheWholeFile, "`n", "`r" A_Space "" A_Tab
	{
		if (SubStr(A_LoopField, 1, 1) = ";")	;catch the comments
		{
			if (LibraryHeader)
				LibraryHeader .= "`n" . SubStr(A_LoopField, 2)
			else
				LibraryHeader .=  SubStr(A_LoopField, 2)
			Continue
		}
		if (SubStr(A_LoopField, 1, 2) = "/*")	;catch beginning of the first comment in the file = beginning of header
		{
			BegCom := true
			LibraryHeader .= SubStr(A_LoopField, 3)
			Continue
		}
		if (BegCom) and (SubStr(A_LoopField, -2) = "*/") ;catch the end of the last comment in the file = end of of header
		{
			BegCom := false
			if (SubStr(A_LoopField, 1, -2))
				LibraryHeader .= SubStr(A_LoopField, 1, -2)
			else
				LibraryHeader := SubStr(LibraryHeader, 1, -1)
			Continue
		}
		if (BegCom)
		{
			LibraryHeader .= A_LoopField . "`n"
			Continue
		}
		if (!A_LoopField)	;ignore empty lines
			Continue
		if (!BegCom) and (!(SubStr(A_LoopField, 1, 1) = ";"))
			Break
	}
	return LibraryHeader
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_DelLibByButton()
{
	global	;assume-global mode of operation
	local	Name := F_SelectedLibrary()

	if (Name = "")
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["At first select library name which you intend to delete."])
		return
	}
	V1_MsgBox(32+4, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["question"], TransA["The selected library file will be permanently deleted."] . "`n" . TransA["Are you sure?"] . "`n`n" . Name . ".csv")
	if (V1_MsgResult != "Yes")
		return
	F_UnloadHotstringsFromFile(Name . ".csv")
	o_Store.DeleteLibrary(Name)
	if (FileExist(F_LibraryFile(Name)))	;otherwise it would be loaded again at the next start
	{
		V1_FileDelete(F_LibraryFile(Name))
		if (V1_ErrorLevel)
			V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Something went wrong on time of file removal."])
	}
	F_RefreshLibraries()
	V1_Gui("HS3: Default")
	V1_LV_Delete()
	v_LibHotstringCnt := 0
	UpdateLibraryCounter(v_LibHotstringCnt, v_TotalHotstringCnt)
	V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The library has been deleted, its content have been removed from memory."] . "`n`n" . Name . ".csv")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_DeleteLibrary()	;position in menu
{
	F_DelLibByButton()
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ALibOK()
{
	global	;assume-global mode
	local	LastChosenLibraryName := "", WhichGui := F_WhichGui()

	V1_Gui("ALib: Submit", "NoHide")
	if (!F_IsLibraryNameCorrect(v_NewLib))
		return
	if (!o_Store.Has(v_NewLib)) and (!FileExist(F_LibraryFile(v_NewLib)))
	{
		o_Store.CreateLibrary(v_NewLib)
		v_NewLib .= ".csv"
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The library"] . A_Space . v_NewLib . A_Space . TransA["has been created."])
		if (WhichGui = "HS3")
		{
			V1_Gui("HS3: -Disabled")
			LastChosenLibraryName := V1_GuiControlGet("", IdDDL2)
		}
		if (WhichGui = "HS4")
		{
			V1_Gui("HS4: -Disabled")
			LastChosenLibraryName := V1_GuiControlGet("", IdDDL2b)
		}
		V1_Gui("ALib: Destroy")
		
		F_RefreshLibraries()
		if (WhichGui = "HS3")
			V1_GuiControl("ChooseString", IdDDL2, LastChosenLibraryName)
		if (WhichGui = "HS4")
			V1_GuiControl("ChooseString", IdDDL2b, LastChosenLibraryName)
	}
	else
		V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], TransA["A library with that name already exists!"])
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CheckFileEncoding(filepath)
{	;https://www.autohotkey.com/boards/viewtopic.php?t=65049 Microsoft Windows uses LE = Little Endian. BOM = Chr(0xEF) . Chr(0xBB) . Chr(0xBF), UTF8 = P65001
	local 	FileObj 			:= ""
		, 	RetrievedEncoding 	:= ""
		, 	FilePos 			:= 0
		,	FileNameNoExt		:= ""
		,	FileContent		:= ""
		,	FileDirectory		:= ""	;including driver letter
		,	FileExt			:= ""
		,	Overwrite			:= true
		,	CP				:= ""

	if (!A_IsCompiled)
	{
		FileObj := FileOpen(filepath, "r")
	,	RetrievedEncoding := FileObj.Encoding
	,	FilePos := FileObj.Pos
		FileObj.Close()
		FileObj := ""
		; OutputDebug, % "RetrievedEncoding:" . RetrievedEncoding . A_Space . "FilePos:" . FilePos . "`n"
		if !(((RetrievedEncoding = "UTF-8") and (FilePos = 3)) or ((RetrievedEncoding = "UTF-16") and (FilePos = 2)))
		{
			if (RetrievedEncoding = "UTF-16") and (FilePos = 0)
			{
				RetrievedEncoding := "UTF-8"
				CP := 65001	;UTF-8
			}	
			V1_MsgBox(c_MB_I_Exclamation + c_MB_B_YesNo, A_ScriptName . ":" . A_Space . TransA["Error"], TransA["Recognized encoding of the file:"] . "`n" . filepath . "`n`n" . RetrievedEncoding . A_Space . "no-BOM" . "`n`n" . TransA["Required encoding: UTF-8 with BOM."] . "`n`n" . TransA["Would you like now to add BOM to this file?"] . "`n`n" . TransA["If you answer `"Yes`", the old file will be saved with extension changed from .csv to .old and new file with the filename and BOM will be saved."] . "`n" . TransA["If you answer `"No`", the application will exit with error no. 3 (not-recognized bom)."])
			if (V1_MsgResult = "No")
			{
				try	;if no try, some warnings are still catched; with try no more warnings
				V1_MsgBox(c_MB_I_Exclamation, A_ScriptName . ":" . A_Space . TransA["Error"], TransA["Application will exit with error no. 3 (not-recognized bom)."])
				ExitApp(3)	;no-bom
			}
			if (V1_MsgResult = "Yes")
			{
				SplitPath(filepath, , &FileDirectory, &FileExt, &FileNameNoExt)
				FileContent := V1_FileRead("*P" . CP . A_Space . filepath)
				; OutputDebug, % "FileContent:" . FileContent . "|" . "`n"
				V1_FileCopy(filepath, FileDirectory . "\" . FileNameNoExt . "." . "old", Overwrite)
				if (V1_ErrorLevel)
				{
					V1_MsgBox(c_MB_I_Exclamation, A_ScriptName . ":" . A_Space . TransA["Error"], "TransA[`"Filecopy was not susscessful.`"] . `"`n`" . TransA[`"Application will exit with error no. 3 (not-recognized bom).`"]")
				}	
				V1_FileDelete(filepath)
				if (V1_ErrorLevel)
				{
					V1_MsgBox(c_MB_I_Exclamation, A_ScriptName . ":" . A_Space . TransA["Error"], "`"Filedelete was not susscessful.`" . `"`n`" . TransA[`"Application will exit with error no. 3 (not-recognized bom).`"]")
				}
				V1_FileAppend(FileContent, FileDirectory . "\" . FileNameNoExt . "." . FileExt, "UTF-8")	;When a UTF-8 or UTF-16 file is created, a byte order mark is written to the file unless Encoding (or A_FileEncoding if Encoding is omitted) contains UTF-8-RAW or UTF-16-RAW.
				F_ReloadApplication()	;reload into default mode of application
			}	
		}
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_DownloadPublicLibraries()
{
	global	;assume-global mode
	local	ToBeFiltered := "",	Result := "",	ToBeDownloaded := [], DownloadedFile := "", whr := ""
		,	URLconst 	:= "https://github.com/mslonik/Hotstrings-Libraries/"
		,	URLraw 	:= "https://raw.githubusercontent.com/mslonik/Hotstrings-Libraries/main/"
		,	ExistingLibraries := "", NewLibraries := "", part := 0, key := "", value := "", rest := 0
	
	whr := ComObject("WinHttp.WinHttpRequest.5.1")
	whr.Open("GET", URLconst, true)
	whr.Send()	; Using 'true' above and the call below allows the script to remain responsive.
	whr.WaitForResponse()
	ToBeFiltered := whr.ResponseText
	
	Loop Parse, ToBeFiltered, "`n"
		if (InStr(A_LoopField, ".csv"))
		{
			RegExMatch(A_LoopField, "i)title=`".*.csv`" ", &Result)	;i) = case sensitive matching
			if ((Result&&Result[0]) != "")
				ToBeDownloaded.Push(SubStr((Result&&Result[0]), 8, -2))			;start from 8th character, omit last 2 characters
		}
	
	V1_Gui("DLG: New", "+HwndDLGHwnd +OwnDialogs", A_ScriptName)	;DLG: Download Libraries Gui
	V1_Gui("DLG: Add", "Text", "", TransA["Downloading public library files"] . A_Space . "(0 ÷ 100%):")
	V1_Gui("DLG: Add", "Progress", "w400 h20 HwndLibProgress", "cBlue, 0")
	V1_Gui("DLG: Show", "AutoSize")
	part := 100 // ToBeDownloaded.Count()		;floor divide, because progress bar requires integer values
,	rest := 100 - ToBeDownloaded.Count() * part	;rest which have to be used to reach 100
	for key, value in ToBeDownloaded
	{
		if (rest)
		{
			V1_GuiControl("", LibProgress, "+" . part + 1)
			rest--
		}
		else
			V1_GuiControl("", LibProgress, "+" . part)
		if (FileExist(ini_HADL . "\" . value))
			ExistingLibraries .= value . "`n"
		else
		{
			NewLibraries  .= value . "`n"
			V1_URLDownloadToFile(URLraw . value, ini_HADL . "\" . value)
		}
	}
	V1_Gui("DLG: Destroy")
	if (ExistingLibraries)
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The following file(s) haven't been downloaded as they are already present in the location"] . ":" . "`n" . ini_HADL . "`n`n" . ExistingLibraries)
	
	if (NewLibraries)
		V1_MsgBox("68", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Public library:"] . "`n`n" . NewLibraries . "`n" . TransA["has been downloaded to the location"] . "`n" . ini_HADL . "`n`n" . TransA["After downloading libraries aren't automaticlly loaded into memory. Would you like to upload content of libraries folder into memory?"])
	
	if (V1_MsgResult = "Yes")
	{
		F_ImportChangedLibraries("menu")
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_AddHotstring()	;adds a new definition or changes the existing one
{
	global ;assume-global mode of operation
	local 	vHotstring := "", NewOptions := "", SendFun := ""
		,	Library := "", Id := 0, key := 0, Row := 0
		,	Item := "", Same := "", Similar := "", Other := "", Doubled := ""	;definitions with the same triggerstring

	;1. Read all inputs.
	F_WhichGui()
	if (F_ReadUserInputs(&vHotstring, &NewOptions, &SendFun))	;return true (1) in case of any problem.
		return
	Library := SubStr(v_SelectHotstringLibrary, 1, -4)
	V1_Gui("HS3: Default")	;All of the ListView function operate upon the current default GUI window.

	;2. Look for the same triggerstring
	for Item in o_Store.Find(v_Triggerstring)	;not case sensitive
	{
		if (Item.Library != Library)
			Other := Other or !ini_LoadLib[Item.Library . ".csv"] ? Other : Item
		else if (Item.Trigger == v_Triggerstring)
			Same := Same ? Same : Item
		else
			Similar := Item
	}

	;3. Modify existing definition
	if (Same)
	{
		if (NewOptions = Same.Options) and (vHotstring == Same.Hotstring) and (SendFun = Same.Function) and (v_Comment == Same.Comment)
		{
			V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["New definition is identical with existing one. Please try again."])
			return
		}
		if (F_ChangeExistingDef(Same.Options, NewOptions, Same.Trigger, Library, SendFun, vHotstring, v_Comment, Same.Enabled ? "En" : "Dis") != "Yes")
			return
		o_Store.Update(Same.Id, NewOptions, Same.Trigger, SendFun, vHotstring, v_Comment, Same.Enabled)
		if (key := F_KeyOfId(Same.Id))
			a_Options[key] := NewOptions, a_OutputFunction[key] := SendFun, a_Hotstring[key] := vHotstring, a_Comment[key] := v_Comment
		if (Row := F_RowOfId(Same.Id))
			V1_LV_Modify(Row, "Col3", NewOptions, SendFun, vHotstring, v_Comment)
		V1_Gui("HS3Search: Destroy")
		F_RefreshTips()
		F_Confirm(TransA["New settings are now applied."], , , , , true)
		return
	}
	if (Similar) and !(InStr(Similar.Options, "C") and InStr(NewOptions, "C"))
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["In order to add similar definition to existing one use C option for both definitions (old and new) and change the case of triggerstrings."])
		return
	}
	if (Other)
	{
		V1_MsgBox(c_MB_I_Info + c_MB_B_YesNo, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The triggerstring"] . A_Space . "`"" . v_Triggerstring . "`"" . A_Space . TransA["already exists in another library"] . ":" . A_Space . Other.Library . ".csv" . "`n`n" . TransA["Do you want to proceed?"] . "`n`n" . TransA["If you answer `"No`" edition of the current definition will be interrupted."] . "`n" . TransA["If you answer `"Yes`" definition existing in another library will not be changed."])
		if (V1_MsgResult != "Yes")
			return
	}

	;4. Create new definition
	Id := o_Store.Add(Library, NewOptions, v_Triggerstring, SendFun, vHotstring, v_Comment)
	F_ModifyHDef(v_Triggerstring, NewOptions, vHotstring, SendFun, true, v_SelectHotstringLibrary)
	F_AddToTables(Id, Library, NewOptions, v_Triggerstring, SendFun, "En", vHotstring, v_Comment)
	F_RefreshTips()
	V1_LV_Add("", "En", v_Triggerstring, NewOptions, SendFun, vHotstring, v_Comment, Id)
	V1_LV_ModifyCol(2, "Sort")
	V1_LV_Modify(F_RowOfId(Id), "Vis +Select +Focus")
	V1_Gui("HS3Search: Destroy")
	UpdateLibraryCounter(++v_LibHotstringCnt, v_TotalHotstringCnt)
	Doubled := F_Doubled(Id, v_Triggerstring)
	F_Confirm(F_Text("New definition was added."), v_Triggerstring, NewOptions, vHotstring, "`n`n" . TransA["Library name:"] . A_Space . v_SelectHotstringLibrary . Doubled, Doubled = "")	;it does not disappear if there is something to read
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ChangeExistingDef(OldOptions, NewOptions, FoundTriggerstring, Library, SendFun, TextInsert, Comment, OldEnDis)	;FoundTriggerstring = a_Triggerstring[key]; Library = a_Library[key]
{
	global	;assume-global mode of operation

	V1_MsgBox("68", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The triggerstring"] . A_Space . "`"" .  FoundTriggerstring . "`"" . A_Space .  TransA["exists in the currently selected library"] . ":" . A_Space . Library . ".csv" . "." . "`n`n" . TransA["Do you want to proceed?"]	. "`n`n" . TransA["If you answer `"Yes`" it will be overwritten with chosen settings."])
	if (V1_MsgResult = "No")
		return "No"

	if (V1_MsgResult = "Yes")
	{
		FoundTriggerstring := F_ConvertEscapeSequences(FoundTriggerstring)
		if (OldEnDis = "Dis")	;if old definition is disabled, do not try to change Hotstring definition. Change only definition parameters.
			return "Yes"
		if (InStr(OldOptions, "*") and !InStr(NewOptions, "*"))
			OldOptions := StrReplace(OldOptions, "*", "*0")
		if (InStr(OldOptions, "B0") and !InStr(NewOptions, "B0"))
			OldOptions := StrReplace(OldOptions, "B0", "B")
		if (InStr(OldOptions, "Z") and !InStr(NewOptions, "Z"))
			OldOptions := StrReplace(OldOptions, "Z", "Z0")
		if (InStr(OldOptions, "C2")) 	;actually "C2" isn't allowed / existing argument of "Hotstring" function can understand so just before this function is called the "NewOptions" string is checked if there is "C2" available. If it does, "C2" is replaced with "".
			OldOptions := StrReplace(OldOptions, "C2", "")

		;turn off existing d(t, o, h)
		F_ModifyHDef(FoundTriggerstring, OldOptions, TextInsert, SendFun, false, Library)
		
		;turn on modified d(t, o, h)
		F_ModifyHDef(FoundTriggerstring, NewOptions, TextInsert, SendFun, true, Library)
		return "Yes"
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_Move()	;activated by pressing button "Move (F8)" within GUI window MoveLibs
{
	global	;assume-global mode
	local 	NoOnTheList := 0, Destination := "", Id := 0, key := 0, Item := "", Existing := "", Source := ""

	DetectHiddenWindows(true)
	if WinExist("ahk_id"  HS3SearchHwnd)	;If it is not destroyed, it shows old search results
		V1_Gui("HS3Search: Destroy")
	DetectHiddenWindows(false)
	V1_Gui("MoveLibs: 	Default")
	NoOnTheList := V1_LV_GetNext()
	Destination := NoOnTheList ? SubStr(V1_LV_GetText(NoOnTheList), 1, -4) : ""
	V1_Gui("HS3:			-Disabled")
	V1_Gui("MoveLibs: 	Destroy")
	V1_Gui("HS3:			Default")
	if (Destination = "")
	{
		V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["There is the only one library, so you can't move definition to another library."])
		return
	}
	Id := V1_LV_GetText(V1_LV_GetNext(, "Focused"), 7), key := F_KeyOfId(Id)
	if (!key)
		return
	for Item in o_Store.Find(a_Triggerstring[key])
		if (Item.Library = Destination) and (Item.Trigger == a_Triggerstring[key])
			Existing := Item
	if (Existing)
	{
		V1_MsgBox("308", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], TransA["The selected triggerstring already exists in destination library file:"] . "`n`n" . Existing.Trigger . "`n`n" . Existing.Hotstring . "`n`n" . TransA["Do you want to proceed?"])
		if (V1_MsgResult != "Yes")
			return
		F_DeleteById(Existing.Id)
	}
	o_Store.Move(Id, Destination)
	key := F_KeyOfId(Id)	;it could be changed by F_DeleteById
	Source := a_Library[key], a_Library[key] := Destination
	if (Existing)	;hotstring with the same triggerstring was switched off
		F_ModifyHDef(a_Triggerstring[key], a_Options[key], a_Hotstring[key], a_OutputFunction[key], a_EnableDisable[key] = "En", Destination)
	F_RefreshTips()
	V1_GuiControl("ChooseString", IdDDL2, Destination . ".csv")
	F_SelectLibrary()
	V1_LV_Modify(F_RowOfId(Id), "Vis +Select +Focus")
	F_Confirm(F_Text("The definition was moved to another library."), a_Triggerstring[key], a_Options[key], a_Hotstring[key], "`n`n" . Source . ".csv  →  " . Destination . ".csv" . F_Doubled(Id, a_Triggerstring[key]))
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_DeleteHotstring()
{
	global ;assume-global mode
	local 	SelectedRow := 0, Id := 0, key := 0, Triggerstring := "", Options := "", vHotstring := ""

	V1_Gui("HS3: Default")
	V1_Gui("HS3: +OwnDialogs")
	SelectedRow := V1_LV_GetNext()
	if (!SelectedRow)
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Select a row in the list-view, please!"])
		return
	}
	Id := V1_LV_GetText(SelectedRow, 7), key := F_KeyOfId(Id), Triggerstring := a_Triggerstring[key], Options := a_Options[key], vHotstring := a_Hotstring[key]
	V1_MsgBox(c_MB_DB_2nd + c_MB_I_Info + c_MB_B_YesNo, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Selected definition d(t, o, h) will be deleted. Do you want to proceed?"] . "`n`n" . TransA["triggerstring"] . ":" . A_Space . Triggerstring . "`n" . TransA["options"] . ":" . A_Space . a_Options[key] . "`n" . TransA["hotstring"] . ":" . A_Space . a_Hotstring[key])
	if (V1_MsgResult != "Yes")
		return
	F_DeleteById(Id)
	V1_LV_Delete(SelectedRow)
	V1_LV_Modify(Min(SelectedRow, V1_LV_GetCount()), "Vis +Select +Focus")	;so the next one can be deleted at once
	V1_Gui("HS3Search: Destroy")
	F_RefreshTips()
	UpdateLibraryCounter(--v_LibHotstringCnt, v_TotalHotstringCnt)
	F_Confirm(TransA["The definition"] . ":", Triggerstring, Options, vHotstring, "`n`n" . TransA["was just deleted from"] . "`n`n" . TransA["Library name:"] . A_Space . v_SelectHotstringLibrary)
	F_SearchSimilarDef(Triggerstring)		;try to enable other definition starting from the same triggestring
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_DeleteById(Id)	;from the database, tables and AutoHotkey
{
	local	key := F_KeyOfId(Id)
	if (key)
		F_SwitchOff(key), F_RemoveFromTables(key)
	o_Store.Delete(Id)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SearchSimilarDef(Triggerstring)	;search for similar definition and enable it
{
	global	;assume-global mode of operation
	local	key := 0, value := ""

	for key, value in a_Triggerstring
	{
		if (value == Triggerstring) ;case sensitive string comparison!
		and (a_EnableDisable[key] = "En")
		{
			V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) . A_Space . TransA["information"], TransA["Found another definition which will be enabled"] . ":" . "`n`n" . TransA["triggerstring"] . ":" 	. A_Space . a_Triggerstring[key] 	. "`n" . TransA["options"] . ":" 		. A_Space . a_Options[key] 		. "`n" . TransA["hotstring"] . ":" 		. A_Space . a_Hotstring[key] 		. "`n" . TransA["output function"] . ":" 	. A_Space . a_OutputFunction[key] 	. "`n" . TransA["library"] . ":" 		. A_Space . a_Library[key])
			F_ModifyHDef(a_Triggerstring[key], a_Options[key], a_Hotstring[key], a_OutputFunction[key], true, a_Library[key])
			break	;only one of them can work
		}
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadHotstringsFromLibraries()
{
	global ; assume-global mode of operation
	local key := "", value := ""

	a_Id			:= []	;numbers of definitions in the database
,	a_Library 		:= []	;initialization of global variable
, 	a_Options 		:= []
, 	a_Triggerstring 	:= []
, 	a_OutputFunction 	:= []
, 	a_EnableDisable 	:= []
, 	a_Hotstring		:= []
, 	a_Comment 		:= []
, 	a_Combined		:= []
,	v_LibHotstringCnt 	:= 0
,	v_TotalHotstringCnt := 0
	
	; Prepare TrayTip message taking into account value of command line parameter.
	if (v_SilentMode == "l")
		V1_TrayTip(A_ScriptName . " - Lite mode", TransA["Loading hotstrings from libraries..."], "1")
	else 
		V1_TrayTip(A_ScriptName, TransA["Loading hotstrings from libraries..."], "1")
	
	for key, value in ini_LoadLib ; Load (triggerstring, hotstring) definitions if enabled
		if (value)
			F_LoadDefinitionsFromFile(key)
	f_StoreIsLoaded := true
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_ToggleLibrary()	;load / unload d(t, o, h)
{
	global ;assume-global mode of operation
	local 	v_LibraryFlag := 0, name := SubStr(V1_A_ThisMenuItem, 1, -4)	;without file extension
	
	V1_Menu("EnDisLib", "ToggleCheck", V1_A_ThisMenuItem)	;future: don't ready .ini file, instead use appropriate table
	v_LibraryFlag := V1_IniRead(ini_HADConfig, "LoadLibraries", V1_A_ThisMenuItem)
	v_LibraryFlag := !(v_LibraryFlag)
	V1_Iniwrite(v_LibraryFlag, ini_HADConfig, "LoadLibraries", V1_A_ThisMenuItem)
	
	if (v_LibraryFlag)
	{
 		F_LoadDefinitionsFromFile(V1_A_ThisMenuItem)	; load definitions from library file (.csv) into memory and to tables: -> F_CreateHotstring
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The (triggerstring, hotstring) definitions have been uploaded from library file"] . ":" . "`n`n" . V1_A_ThisMenuItem)
	}
	else
	{
		F_UnloadHotstringsFromFile(V1_A_ThisMenuItem)
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The (triggerstring, hotstring) definitions stored in the following library file have been unloaded from memory"] . ":" . "`n`n" . V1_A_ThisMenuItem)
	}
	F_ValidateIniLibSections()	; Load from / to Config.ini from Libraries folder
	F_UpdateSelHotLibDDL()
	F_Clear()					;clear all fields of HS3 / HS4 GUI
	F_RefreshListOfLibraryTips()
	F_RefreshTips()
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_UnloadHotstringsFromFile(nameoffile)	;removes library from memory, not from the database
{
	global ;assume-global mode of operation
	local	Name := SubStr(nameoffile, 1, -4), key := 0, value := "", Table := "", Column := "", Kept := [], Stopped := V1_Assoc()

	for key, value in a_Library
		if (value = Name)
		{
			if (a_EnableDisable[key] = "En")
				Stopped[a_Triggerstring[key]] := true
			F_SwitchOff(key)
		}
		else
			Kept.Push(key)
	for Column in ["a_Id", "a_Options", "a_Triggerstring", "a_OutputFunction", "a_EnableDisable", "a_Hotstring", "a_Comment", "a_Library"]
	{
		Table := []
		for key in Kept
			Table.Push(%Column%[key])
		%Column% := Table
	}
	for key, value in a_Triggerstring	;the same triggerstring may be defined also in another library
		if (Stopped[value]) and (a_EnableDisable[key] = "En")
			F_ModifyHDef(value, a_Options[key], a_Hotstring[key], a_OutputFunction[key], true, a_Library[key]), Stopped[value] := ""
	v_TotalHotstringCnt := a_Id.Length
	UpdateLibraryCounter(v_LibHotstringCnt, v_TotalHotstringCnt)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadDefinitionsFromFile(nameoffile)	;loads definitions d(t, o, h) of the library from the database into memory
{
	global ;assume-global mode
	local 	Name := SubStr(nameoffile, 1, -4), Item := ""

	for Item in o_Store.Definitions(Name)
	{
		if (Item.Enabled)
			F_ModifyHDef(Item.Trigger, Item.Options, Item.Hotstring, Item.Function, true, nameoffile)
		F_AddToTables(Item.Id, Name, Item.Options, Item.Trigger, Item.Function, Item.Enabled ? "En" : "Dis", Item.Hotstring, Item.Comment)
	}
	UpdateLibraryCounter(v_LibHotstringCnt, v_TotalHotstringCnt)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_CheckCreateLibraryFolder()
{
	global ;assume-global mode of operation
	local	ExitValue := 0

	if (!InStr(FileExist(ini_HADL), "D"))				; if  there is no "Libraries" subfolder 
	{
		V1_FileCreateDir(ini_HADL)	; Future: check against errors
		if (V1_ErrorLevel)
		{
			ExitValue := 9
			V1_MsgBox(c_MB_I_Error, SubStr(A_ScriptName, 1, -4) .  ":" . A_Space . TransA["error"], TransA[ "The following folder wasn't created for some reason"] . ":" . "`n`n" . ini_HADL . A_Space . TransA["Folder couldn't be created for some reason."] . "`n" . TransA["Exiting"] . "." . "`n`n" . TransA["Error no."] . A_Space . ExitValue . ".")
			ExitApp(ExitValue) ; subfolder wasn't created for some reason.
		}
		V1_MsgBox(c_MB_I_Exclamation, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], TransA["There is no Libraries subfolder and no lbrary (*.csv) file exists!"] . "`n`n" . ini_HADL . "`n`n" . TransA["folder was created"] . ".")
	}	
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_ValidateIniLibSections() ;fills in ini_LoadLib[] and ini_ShowTipsLib[]
{
	global ;assume-global mode of operation
	local 		v_ConfigLibrary 	:= ""
			,	o_Libraries 		:= []
			,	v_LibFileName 		:= ""
			,	key 				:= 0
			,	value 			:= ""
			,	TempLoadLib 		:= ""
			,	TempShowTipsLib 	:= ""
			,	v_LibFlagTemp 		:= ""
			,	FlagFound 		:= false
			,	PriorityFlag 		:= false
			, 	ValueTemp 		:= 0
			,	SectionTemp 		:= ""
			
	ini_LoadLib := V1_Assoc(), ini_ShowTipsLib := V1_Assoc()	; this associative array is used to store information about Libraries\*.csv files to be loaded
	
	TempLoadLib := V1_IniRead(ini_HADConfig, "LoadLibraries")	;Read the whole section. No way to detect errors.
	
	for key, value in o_Store.Libraries()
		o_Libraries.Push(value . ".csv")

;Check if Config.ini contains in section [Libraries] file names which are actually in library subfolder. Synchronize [Libraries] section with content of subfolder.
;Parse the TempLoadLib.
	for key, value in o_Libraries
	{
		FlagFound := false
		Loop Parse, TempLoadLib, "`n", "`r"
		{
			v_LibFileName 	:= SubStr(A_LoopField, 1, InStr(A_LoopField, "=") - 1)
,			v_LibFlagTemp 	:= SubStr(A_LoopField, InStr(A_LoopField, "=") + 1)
			if (value == v_LibFileName)
			{
				ini_LoadLib[value] 	:= v_LibFlagTemp
,				FlagFound 		:= true
			}
		}	
		if !(FlagFound)
			ini_LoadLib[value] := 1
	}
	
;Delete and recreate [Libraries] section of Config.ini mirroring ini_LoadLib associative table.
	V1_IniDelete(ini_HADConfig, "LoadLibraries")	;Delete the whole section. No way to detect errors.
	for key, value in ini_LoadLib
		SectionTemp .= key . "=" . value . "`n"
	
	V1_IniWrite(SectionTemp, ini_HADConfig, "LoadLibraries")	;Write the whole section. No way to detect errors.
	
	SectionTemp := ""
;Check if Config.ini contains in section [ShowTipsLibraries] file names which are actually in library subfolder. Synchronize [Libraries] section with content of subfolder.
;Parse the TempLoadLib.
	TempShowTipsLib := V1_IniRead(ini_HADConfig, "ShowTipsLibraries")	;Read the whole section. No way to detect errors.
	for key, value in o_Libraries
	{
		FlagFound := false
		Loop Parse, TempShowTipsLib, "`n", "`r"
		{
			v_LibFileName 	:= SubStr(A_LoopField, 1, InStr(A_LoopField, "=") - 1)
,			v_LibFlagTemp 	:= SubStr(A_LoopField, InStr(A_LoopField, "=") + 1)
			if (value == v_LibFileName)
			{
				ini_ShowTipsLib[value] 	:= v_LibFlagTemp
,				FlagFound 			:= true
			}
		}
		if !(FlagFound)
			ini_ShowTipsLib[value] := 1
	}
	
;Delete and recreate [ShowTipsLibraries] section of Config.ini mirroring ini_ShowTipsLib associative table.
	V1_IniDelete(ini_HADConfig, "ShowTipsLibraries")	;Delete the whole section. No way to detect errors.
	for key, value in ini_ShowTipsLib
		SectionTemp .= key . "=" . value . "`n"

	V1_IniWrite(SectionTemp, ini_HADConfig, "ShowTipsLibraries")	;Write the whole section. No way to detect errors.
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ImportLibrary()	;static hotstrings from the file .ahk, e.g. :*:btw/::by the way
{
	global	;assume-global mode
	local 	File := "", Name := "", Rows := [], BegCom := false, M := "", Line := ""

	V1_Gui(F_WhichGui() . ":" . A_Space . "+OwnDialogs")
	File := V1_FileSelectFile("3", v_ScriptDir, TransA["Choose (.ahk) file containing (triggerstring, hotstring) definitions for import"], "AutoHotkey (*.ahk)")
	if (!File)
		return
	SplitPath(File, , , , &Name)
	Loop Parse, V1_FileRead(File), "`n", "`r"
	{
		Line := Trim(A_LoopField)
		if (SubStr(Line, 1, 2) = "/*")
			BegCom := true
		if (!BegCom) and (RegExMatch(Line, "^:([^:]*):(.+?)::(.+)$", &M)) and (!InStr(Line, c_TextDelimiter))
			Rows.Push([M[1], M[2], "SI", "En", M[3], "", 0])
		if (SubStr(Line, -2) = "*/")
			BegCom := false
	}
	if (!Rows.Length)
	{
		V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], TransA["The selected file is empty. Process of import will be interrupted."])
		return
	}
	if (o_Store.Has(Name))
	{
		V1_MsgBox("52", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], TransA["Such file already exists"] . ":" . "`n`n" . Name . ".csv" . "`n`n" . TransA["Do you want to overwrite it?"])
		if (V1_MsgResult != "Yes")
			return
		F_UnloadHotstringsFromFile(Name . ".csv")
	}
	o_Store.Db.Transaction(() => (o_Store.ReplaceLibrary(Name, {Preamble: "", Eol: "`r`n", FinalEol: true, Rows: Rows}, 1), o_Store.Touch(o_Store.LibraryId(Name))))
	F_LoadDefinitionsFromFile(Name . ".csv")
	F_RefreshLibraries()
	V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Library has been imported."] . "`n`n" . Name . ".csv: " . Rows.Length)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_HowManyLines(TheWholeFile) ;how many not empty lines, not commented out, contains a file
{
	local BegCom := false, TotalLines := 0
	
	Loop Parse, TheWholeFile, "`n", "`r" A_Space "" A_Tab
	{
		if (!A_LoopField)	;ignore empty lines
			Continue
		if (SubStr(A_LoopField, 1, 2) = "/*")	;ignore comments
		{
			BegCom := true
			Continue
		}
		if (BegCom) and (SubStr(A_LoopField, -2) = "*/") ;ignore comments
		{
			BegCom := false
			Continue
		}
		if (BegCom)
			Continue
		if (SubStr(A_LoopField, 1, 1) = ";")	;ignore comments
			Continue
		TotalLines++
	}
	return TotalLines
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ExportLibraryStatic()
{
	global	;assume-global mode
	local	LibraryName := "", Progress := 100, TotalLines := 9999
,			OutVarTemp := 0, OutVarTempX := 0, OutVarTempY := 0, OutVarTempW := 0, OutVarTempH := 0
,			HS3GuiWinX := 0, HS3GuiWinY := 0, HS3GuiWinW := 0, HS3GuiWinH := 0, ExportGuiWinW := 0, ExportGuiWinH := 0
,			OutFileName := "", OutNameNoExt := "", LibrariesDir := "", OutputFile := "", TheWholeFile := "", line := ""
,			Options := "", Trigger := "", Function := "", EnDis := "", Hotstring := "", Comment := "", a_MenuHotstring := []
,			WhichGUI := ""		
,			Header := "
(
; This file is result of export from Hotstrings.ahk application (https://github.com/mslonik/Hotstrings).
#SingleInstance force 			; Only one instance of this script may run at a time!
#NoEnv  						; Recommended for performance and compatibility with future AutoHotkey releases.
#Warn  						; Enable warnings to assist with detection of common errors.
SendMode Input  				; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%		; Ensures a consistent starting directory.
FileEncoding, UTF-8		 		; Sets the default encoding for FileRead, FileReadLine, Loop Read, FileAppend, and FileOpen(). Unicode UTF-16, little endian byte order (BMP of ISO 10646). Useful for .ini files which by default are coded as UTF-16. https://docs.microsoft.com/pl-pl/windows/win32/intl/code-page-identifiers?redirectedfrom=MSDN
)"
	WhichGUI := F_WhichGui()
	V1_Gui(WhichGUI . ":" . A_Space . "+OwnDialogs")
	LibraryName := V1_FileSelectFile("3", ini_HADL . "\", TransA["Choose library file (.csv) for export"], "CSV Files (*.csv)]")
	if (!LibraryName)
		return
	
	SplitPath(LibraryName, &OutFileName, , , &OutNameNoExt)
	LibrariesDir := ini_HADL . "\ExportedLibraries"
	if !InStr(FileExist(LibrariesDir), "D")
		V1_FileCreateDir(LibrariesDir)
	OutputFile := ini_HADL . "\ExportedLibraries\" . OutNameNoExt . "." . "ahk"
	
	if (FileExist(OutputFile))
	{
		V1_MsgBox("52", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], TransA["Such file already exists"] . ":" . "`n`n" . OutputFile . "`n`n" . TransA["Do you want to overwrite it?"] . "`n`n" . TransA["If you answer `"Yes`", the existing file will be deleted. If you answer `"No`", the current task will be continued and new content will be added to existing file."])
		if (V1_MsgResult = "Yes")
			V1_FileDelete(OutputFile)
	}	
	
	V1_Gui("Export: New", "+Border -Resize -MaximizeBox -MinimizeBox +HwndExportGuiHwnd +Owner +OwnDialogs", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Export to .ahk with static definitions of hotstrings"])
	V1_Gui("Export: Margin", c_xmarg, c_ymarg)
	V1_Gui("Export: Color", c_WindowColor, c_ControlColor)
	V1_Gui("Export: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	
	V1_Gui("Export: Add", "Text", "x0 y0 HwndIdExport_T1", "TransA[`"Conversion of .csv library file into new .ahk file containing static (triggerstring, hotstring) definitions`"]")
	V1_Gui("Export: Add", "Progress", "x0 y0 HwndIdExport_P1 cBlue", "0")
	V1_Gui("Export: Add", "Text", "x0 y0 HwndIdExport_T2", TransA["Exported"] . A_Space . TotalLines . A_Space . TransA["of"] . A_Space . TotalLines . A_Space . TransA["(triggerstring, hotstring) definitions"] . A_Space . "(" . Progress . A_Space . "%" . ")")
	Progress 		:= 0
,	TotalLines 	:= 0

	V1_P := V1_ControlPos("Pos", IdExport_T1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	v_xNext := c_xmarg
,	v_yNext := c_ymarg
	V1_GuiControl("Move", IdExport_T1, "x" v_xNext . A_Space . "y" v_yNext)
	;Gui, Export: Show, Center AutoSize
	v_yNext += c_HofText + c_ymarg
	V1_GuiControl("Move", IdExport_T2, "x" v_xNext . A_Space . "y" v_yNext)
	;Gui, Export: Show, Center AutoSize
	V1_P := V1_ControlPos("Pos", IdExport_T2), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	v_wNext := OutVarTempW
,	v_hNext := c_HofText
	V1_GuiControl("Move", IdExport_P1, "x" v_xNext . A_Space . "y" v_yNext . A_Space . "w" v_wNext . A_Space . "h" . v_hNext)
	v_yNext += c_HofText + c_ymarg
	V1_GuiControl("Move", IdExport_T2, "x" v_xNext . A_Space . "y" v_yNext)
	;Gui, Export: Show, Center AutoSize
	Progress   := 0
,	TotalLines := 0
	V1_GuiControl("", IdExport_T2, TransA["Exported"] . A_Space . TotalLines . A_Space . TransA["of"] . A_Space . TotalLines . A_Space . TransA["(triggerstring, hotstring) definitions"] . A_Space . "(" . Progress . A_Space . "%" . ")")
	;Gui, Export: Show, Center AutoSize	
	V1_Gui("Export: Show", "Hide")
	
	Switch WhichGUI, false
	{
		Case "HS3": V1_P := V1_WinGetPos("ahk_id" . HS3GuiHwnd), HS3GuiWinX := V1_P.X, HS3GuiWinY := V1_P.Y, HS3GuiWinW := V1_P.W, HS3GuiWinH := V1_P.H
		Case "HS4": V1_P := V1_WinGetPos("ahk_id" . HS4GuiHwnd), HS3GuiWinX := V1_P.X, HS3GuiWinY := V1_P.Y, HS3GuiWinW := V1_P.W, HS3GuiWinH := V1_P.H
	}
	DetectHiddenWindows(true)
	V1_P := V1_WinGetPos("ahk_id" . ExportGuiHwnd), ExportGuiWinW := V1_P.W, ExportGuiWinH := V1_P.H
	DetectHiddenWindows(false)
	V1_Gui("Export: Show", "x" . HS3GuiWinX + (HS3GuiWinW - ExportGuiWinW) / 2 . A_Space . "y" . HS3GuiWinY + (HS3GuiWinH - ExportGuiWinH) / 2 . A_Space . "AutoSize")
	V1_Gui(WhichGUI . ":" . A_Space . "+Disabled")
	
	TheWholeFile := F_LibraryText(LibraryName)
	TotalLines := F_HowManyLines(TheWholeFile)
	
	if (TotalLines = 0)
	{
		V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], TransA["The selected file is empty. Process of export will be interrupted."])
		return
	}
	line .= Header . "`n`n"
	Loop Parse, TheWholeFile, "`n", "`r" A_Space "" A_Tab
	{
		if (SubStr(A_LoopField, 1, 2) = "/*")	;ignore comments
		{
			BegCom := true
			Continue
		}
		if (BegCom) and (SubStr(A_LoopField, -2) = "*/") ;ignore comments
		{
			BegCom := false
			Continue
		}
		if (BegCom)
			Continue
		if (SubStr(A_LoopField, 1, 1) = ";")	;ignore comments
			Continue
		if (!A_LoopField)	;ignore empty lines
			Continue
		
		Loop Parse, A_LoopField, c_TextDelimiter, A_Space "" A_Tab
		{
			Switch A_Index, false
			{
				Case 1: Options 	:= A_LoopField
				Case 2: Trigger 	:= A_LoopField
				Case 3: Function 	:= A_LoopField
				Case 4: EnDis 		:= A_LoopField
				Case 5: Hotstring 	:= A_LoopField
				Case 6: Comment 	:= A_LoopField
			}
		}
		if (EnDis = "Dis")
		{
			line .= ";" . A_Space
		}
		if (InStr(Function, "M"))
		{
			a_MenuHotstring := StrSplit(Hotstring, c_MHDelimiter)
			Loop a_MenuHotstring.Length
			{
				if (A_Index = 1)
				{
					line .= ":" Options . ":" . Trigger . "::" . a_MenuHotstring[A_Index] . A_Space
					if (Comment)
						line .= ";" . Comment . A_Space . ";" . TransA["Warning, code generated automatically for definitions based on menu, see documentation of Hotstrings application for further details."]
					else
						line .= ";" . TransA["Warning, code generated automatically for definitions based on menu, see documentation of Hotstrings application for further details."]
					line .= "`n"
				}
				else
				{
					line .=  ";" . A_Space . ":" Options . ":" . Trigger . "::" . a_MenuHotstring[A_Index] . A_Space 
					if (Comment)
						line .= ";" . Comment . A_Space . ";" . TransA["Warning, code generated automatically for definitions based on menu, see documentation of Hotstrings application for further details."]
					else
						line .= ";" . TransA["Warning, code generated automatically for definitions based on menu, see documentation of Hotstrings application for further details."]
					line .= "`n"
				}
			}
		}
		else
		{
			line .= ":" . Options . ":" . Trigger . "::" . Hotstring . A_Space
			if (Comment)
				line .= ";" . Comment
			line .= "`n"
		}
		
		Progress := Round((A_Index / TotalLines) * 100)
		V1_GuiControl("", IdExport_T2, TransA["Exported"] . A_Space . A_Index . A_Space . TransA["of"] . A_Space . TotalLines . A_Space . TransA["(triggerstring, hotstring) definitions"] . A_Space . "(" . Progress . A_Space . "%" . ")")
		V1_GuiControl("", IdExport_P1, Progress)
	}
	V1_FileAppend(line, OutputFile, "UTF-8")
	V1_Gui(WhichGUI . ":" . A_Space . "-Disabled")
	V1_Gui("Export: Destroy")
	V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Library has been exported"] . ":" . "`n`n" . OutputFile)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ExportLibraryDynamic()
{
	global	;assume-global mode
	local	LibraryName := "", Progress := 100, TotalLines := 9999
,			OutVarTemp := 0, OutVarTempX := 0, OutVarTempY := 0, OutVarTempW := 0, OutVarTempH := 0
,			HS3GuiWinX := 0, HS3GuiWinY := 0, HS3GuiWinW := 0, HS3GuiWinH := 0, ExportGuiWinW := 0, ExportGuiWinH := 0
,			OutFileName := "", OutNameNoExt := "", LibrariesDir := "", OutputFile := "", TheWholeFile := "", line := ""
,			Options := "", Trigger := "", Function := "", EnDis := "", Hotstring := "", Comment := "", a_MenuHotstring := []
,			WhichGUI := ""
,			Header := "
(
; This file is result of export from Hotstrings.ahk application (https://github.com/mslonik/Hotstrings).
#SingleInstance force 			; Only one instance of this script may run at a time!
#NoEnv  						; Recommended for performance and compatibility with future AutoHotkey releases.
#Warn  						; Enable warnings to assist with detection of common errors.
SendMode Input  				; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%		; Ensures a consistent starting directory.
FileEncoding, UTF-8		 		; Sets the default encoding for FileRead, FileReadLine, Loop Read, FileAppend, and FileOpen(). Unicode UTF-16, little endian byte order (BMP of ISO 10646). Useful for .ini files which by default are coded as UTF-16. https://docs.microsoft.com/pl-pl/windows/win32/intl/code-page-identifiers?redirectedfrom=MSDN
)"

	WhichGUI := F_WhichGui()
	V1_Gui(WhichGUI . ":" . A_Space . "+OwnDialogs")
	LibraryName := V1_FileSelectFile("3", ini_HADL, TransA["Choose library file (.csv) for export"], "CSV Files (*.csv)]")
	if (!LibraryName)
		return
	
	SplitPath(LibraryName, &OutFileName, , , &OutNameNoExt)
	LibrariesDir := ini_HADL . "\ExportedLibraries"
	if !InStr(FileExist(LibrariesDir), "D")
		V1_FileCreateDir(LibrariesDir)
	OutputFile := ini_HADL . "\ExportedLibraries\" . OutNameNoExt . "." . "ahk"
	
	if (FileExist(OutputFile))
	{
		V1_MsgBox("52", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], TransA["Such file already exists"] . ":" . "`n`n" . OutputFile . "`n`n" . TransA["Do you want to overwrite it?"] . "`n`n" . TransA["If you answer `"Yes`", the existing file will be deleted. If you answer `"No`", the current task will be continued and new content will be added to existing file."])
		if (V1_MsgResult = "Yes")
			V1_FileDelete(OutputFile)
	}	
	
	V1_Gui("Export: New", "+Border -Resize -MaximizeBox -MinimizeBox +HwndExportGuiHwnd +Owner +OwnDialogs", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["Export to .ahk with dynamic definitions of hotstrings"])
	V1_Gui("Export: Margin", c_xmarg, c_ymarg)
	V1_Gui("Export: Color", c_WindowColor, c_ControlColor)
	V1_Gui("Export: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	
	V1_Gui("Export: Add", "Text", "x0 y0 HwndIdExport_T1", "TransA[`"Conversion of .csv library file into new .ahk file containing dynamic (triggerstring, hotstring) definitions`"]")
	V1_Gui("Export: Add", "Progress", "x0 y0 HwndIdExport_P1 cBlue", "0")
	V1_Gui("Export: Add", "Text", "x0 y0 HwndIdExport_T2", TransA["Exported"] . A_Space . TotalLines . A_Space . TransA["of"] . A_Space . TotalLines . A_Space . TransA["(triggerstring, hotstring) definitions"] . A_Space . "(" . Progress . A_Space . "%" . ")")
	TotalLines 	:= 0
,	Progress 		:= 0	
	
	V1_P := V1_ControlPos("Pos", IdExport_T1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	v_xNext := c_xmarg
	v_yNext := c_ymarg
	V1_GuiControl("Move", IdExport_T1, "x" v_xNext . A_Space . "y" v_yNext)
	;Gui, Export: Show, Center AutoSize
	v_yNext += c_HofText + c_ymarg
	V1_GuiControl("Move", IdExport_T2, "x" v_xNext . A_Space . "y" v_yNext)
	;Gui, Export: Show, Center AutoSize
	V1_P := V1_ControlPos("Pos", IdExport_T2), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	v_wNext := OutVarTempW
	v_hNext := c_HofText
	V1_GuiControl("Move", IdExport_P1, "x" v_xNext . A_Space . "y" v_yNext . A_Space . "w" v_wNext . A_Space . "h" . v_hNext)
	v_yNext += c_HofText + c_ymarg
	V1_GuiControl("Move", IdExport_T2, "x" v_xNext . A_Space . "y" v_yNext)
	;Gui, Export: Show, Center AutoSize
	Progress   := 0
	TotalLines := 0
	V1_GuiControl("", IdExport_T2, TransA["Exported"] . A_Space . TotalLines . A_Space . TransA["of"] . A_Space . TotalLines . A_Space . TransA["(triggerstring, hotstring) definitions"] . A_Space . "(" . Progress . A_Space . "%" . ")")
	;Gui, Export: Show, Center AutoSize	
	V1_Gui("Export: Show", "Hide")
	
	Switch WhichGUI, false
	{
		Case "HS3": V1_P := V1_WinGetPos("ahk_id" . HS3GuiHwnd), HS3GuiWinX := V1_P.X, HS3GuiWinY := V1_P.Y, HS3GuiWinW := V1_P.W, HS3GuiWinH := V1_P.H
		Case "HS4": V1_P := V1_WinGetPos("ahk_id" . HS4GuiHwnd), HS3GuiWinX := V1_P.X, HS3GuiWinY := V1_P.Y, HS3GuiWinW := V1_P.W, HS3GuiWinH := V1_P.H
	}
	DetectHiddenWindows(true)
	V1_P := V1_WinGetPos("ahk_id" . ExportGuiHwnd), ExportGuiWinW := V1_P.W, ExportGuiWinH := V1_P.H
	DetectHiddenWindows(false)
	V1_Gui("Export: Show", "x" . HS3GuiWinX + (HS3GuiWinW - ExportGuiWinW) / 2 . A_Space . "y" . HS3GuiWinY + (HS3GuiWinH - ExportGuiWinH) / 2 . A_Space . "AutoSize")
	V1_Gui(WhichGUI . ":" . A_Space . "+Disabled")
	
	TheWholeFile := F_LibraryText(LibraryName)
	TotalLines := F_HowManyLines(TheWholeFile)
	
	if (TotalLines = 0)
	{
		V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], TransA["The selected file is empty. Process of export will be interrupted."])
		return
	}
	line .= Header . "`n`n"
	Loop Parse, TheWholeFile, "`n", "`r" A_Space "" A_Tab
	{
		if (!A_LoopField)	;ignore empty lines
			Continue
		if (SubStr(A_LoopField, 1, 2) = "/*")	;ignore comments
		{
			BegCom := true
			Continue
		}
		if (BegCom) and (SubStr(A_LoopField, -2) = "*/") ;ignore comments
		{
			BegCom := false
			Continue
		}
		if (BegCom)
			Continue
		if (SubStr(A_LoopField, 1, 1) = ";")	;ignore comments
			Continue
		
		Loop Parse, A_LoopField, c_TextDelimiter, A_Space "" A_Tab
		{
			Switch A_Index, false
			{
				Case 1: Options 	:= A_LoopField
				Case 2: Trigger 	:= A_LoopField
				Case 3: Function 	:= A_LoopField
				Case 4: EnDis 		:= A_LoopField
				Case 5: Hotstring 	:= A_LoopField
				Case 6: Comment 	:= A_LoopField
			}
		}
		if (EnDis = "Dis")
		{
			line .= ";" . A_Space
		}
		if (InStr(Function, "M"))
		{
			a_MenuHotstring := StrSplit(Hotstring, c_MHDelimiter)
			Loop a_MenuHotstring.Length
			{
				if (A_Index = 1)
				{
						;line .= ":" Options . ":" . Trigger . "::" . a_MenuHotstring[A_Index] . A_Space
					line .= "Hotstring(" . "`"" . ":" . Options . ":" . Trigger . "`"" . "," . A_Space . "`"" . a_MenuHotstring[A_Index] . "`"" . "," . A_Space . EnDis . ")"
					if (Comment)
						line .= ";" . Comment . A_Space . ";" . TransA["Warning, code generated automatically for definitions based on menu, see documentation of Hotstrings application for further details."]
					else
						line .= ";" . TransA["Warning, code generated automatically for definitions based on menu, see documentation of Hotstrings application for further details."]
					line .= "`n"
				}
				else
				{
					line .=  ";" . A_Space . "Hotstring(" . "`"" . ":" . Options . ":" . Trigger . "`"" . "," . A_Space . "`"" . a_MenuHotstring[A_Index] . "`"" . "," . A_Space . EnDis . ")"
					if (Comment)
						line .= ";" . Comment . A_Space . ";" . TransA["Warning, code generated automatically for definitions based on menu, see documentation of Hotstrings application for further details."]
					else
						line .= ";" . TransA["Warning, code generated automatically for definitions based on menu, see documentation of Hotstrings application for further details."]
					line .= "`n"
				}
			}
		}
		else
		{
			line .= "Hotstring(" . "`"" . ":" . Options . ":" . Trigger . "`"" . "," . A_Space . "`"" . Hotstring . "`"" . "," . A_Space . EnDis . ")"
			if (Comment)
				line .= ";" . Comment
			line .= "`n"
		}
		
		Progress := Round((A_Index / TotalLines) * 100)
		V1_GuiControl("", IdExport_T2, TransA["Exported"] . A_Space . A_Index . A_Space . TransA["of"] . A_Space . TotalLines . A_Space . TransA["(triggerstring, hotstring) definitions"] . A_Space . "(" . Progress . A_Space . "%" . ")")
		V1_GuiControl("", IdExport_P1, Progress)
	}
	V1_FileAppend(line, OutputFile, "UTF-8")
	V1_Gui(WhichGUI . ":" . A_Space . "-Disabled")
	V1_Gui("Export: Destroy")
	V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Library has been exported"] . ":" . "`n`n" . OutputFile)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
