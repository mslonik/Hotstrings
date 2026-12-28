F_ChangeLibNameOK()
{
	global	;assume-global mode of operation
	local	SelectedLibraryName := "", key := 0

	V1_Gui("ALib: Submit", "NoHide")
	if (v_NewLib == "")
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Enter a new library name"])
		return
	}
	v_NewLib .= ".csv"
	SelectedLibraryName := V1_GuiControlGet("", IdDDL2)	;Select hotstring library (drop down list), retrieves the conntents of the control.
	V1_FileMove(ini_HADL . "\" . SelectedLibraryName, ini_HADL . "\" . v_NewLib)
	if (V1_ErrorLevel)
	{
		V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["error"], TransA["Something went wrong on time of file rename. Perhaps file was occupied by any process?"])
		return
	}
	else
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The library"] . "`n`n" . SelectedLibraryName . "`n`n" . TransA["has been renamed to"] . "`n`n" . v_NewLib)
		if (WinExist("ahk_id" HS3GuiHwnd))
			V1_Gui("HS3: -Disabled")
		if (WinExist("ahk_id" HS4GuiHwnd))
			V1_Gui("HS4: -Disabled")
		V1_Gui("ALib: Destroy")
		F_ValidateIniLibSections()
		F_RefreshListOfLibraries()	; this function calls F_RefreshListOfLibraryTips() as both options are interrelated
		F_UpdateSelHotLibDDL()
		for key, _ in a_Library
			if (a_Library[key] = SubStr(SelectedLibraryName, 1, -4))
				a_Library[key] := SubStr(v_NewLib, 1, -4)
	}	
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

	V1_Gui(F_WhichGui() . ":" . A_Space . "Submit", "NoHide")
	if (!v_SelectHotstringLibrary) or (v_SelectHotstringLibrary = TransA["↓ Click here to select hotstring library ↓"])
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["At first select library name which you intend to delete."])
		return
	}
	V1_MsgBox(32+4, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["question"], TransA["The selected library file will be permanently deleted."] . "`n" . TransA["Are you sure?"] . "`n`n" . v_SelectHotstringLibrary)
	if (V1_MsgResult = "Yes")
	{
		Critical("On")
		F_GuiHS3_EnDis("Disable")	;EnDis = "Disable" or "Enable"
		F_UnloadHotstringsFromFile(v_SelectHotstringLibrary)
		V1_FileDelete(ini_HADL . "\" . v_SelectHotstringLibrary)
		if (V1_ErrorLevel)
			V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Something went wrong on time of file removal."			])
		F_ValidateIniLibSections()
		F_RefreshListOfLibraries()	; this function calls F_RefreshListOfLibraryTips() as both options are interrelated
		F_UpdateSelHotLibDDL()	
		a_Combined := []				;in order to refresh arrays of triggerstring tips
		F_LoadHotstringsFromLibraries()	;in order to refresh arrays of triggerstring tips
		F_LoadTTperLibrary()
		F_Sort_a_Triggers(&a_Combined, ini_TipsSortAlphabetically, ini_TipsSortByLength)	;in order to refresh arrays of triggerstring tips
		V1_LV_Delete()
		F_GuiHS3_EnDis("Enable")	;EnDis = "Disable" or "Enable"
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The library has been deleted, its content have been removed from memory."] . "`n`n" . v_SelectHotstringLibrary)
		Critical("Off")
		return
	}
	if (V1_MsgResult = "No")
		return
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_DeleteLibrary()
{
	global	;assume-global mode of operation
	local	SelectedLibraryName := "", SelectedLibraryFile := "", temp := 0

	SelectedLibraryName := V1_GuiControlGet("", IdDDL2)	;Select hotstring library (drop down list), retrieves the conntents of the control. v_SelectHotstringLibrary
	if (!SelectedLibraryName) or (SelectedLibraryName = TransA["↓ Click here to select hotstring library ↓"])	;if SelectedLibraryName is empty
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["In order to Delete selected library filename at first select one from drop down list."])
		return
	}
	F_UnloadHotstringsFromFile(SelectedLibraryName)
	V1_FileDelete(ini_HADL . "\" . SelectedLibraryName)
	if (V1_ErrorLevel)
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Something went wrong on time of file removal."	])
	F_ValidateIniLibSections()
	F_RefreshListOfLibraries()		; this function calls F_RefreshListOfLibraryTips() as both options are interrelated
	F_UpdateSelHotLibDDL()
	a_Combined := []				;in order to refresh arrays of triggerstring tips
	F_LoadHotstringsFromLibraries()	;in order to refresh arrays of triggerstring tips
	F_LoadTTperLibrary()
	F_Sort_a_Triggers(&a_Combined, ini_TipsSortAlphabetically, ini_TipsSortByLength)	;in order to refresh arrays of triggerstring tips
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ALibOK()
{
	global	;assume-global mode
	local	LastChosenLibraryName := "", WhichGui := F_WhichGui()

	V1_Gui("ALib: Submit", "NoHide")
	if (v_NewLib == "")
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Enter a name for the new library"])
		if (WhichGui = "HS3")
			V1_Gui("HS3: -Disabled")
		if (WhichGui = "HS4")
			V1_Gui("HS4: -Disabled")
		return
	}
	v_NewLib .= ".csv"
	if !FileExist(ini_HADL . "\" . v_NewLib)
	{
		V1_FileAppend("", ini_HADL . "\" . v_NewLib, "UTF-8")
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
		
		F_ValidateIniLibSections()
		F_RefreshListOfLibraries()	; this function calls F_RefreshListOfLibraryTips() as both options are interrelated
		F_UpdateSelHotLibDDL()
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
		F_ValidateIniLibSections()
		F_LoadHotstringsFromLibraries()
		F_LoadTTperLibrary()
		F_Sort_a_Triggers(&a_Combined, ini_TipsSortAlphabetically, ini_TipsSortByLength)
		F_RefreshListOfLibraries()	; this function calls F_RefreshListOfLibraryTips() as both options are interrelated
		F_UpdateSelHotLibDDL()
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_AddHotstring()
{
	global ;v_EnDis ;assume-global mode of operation
	local 	vHotstring := "", NewOptions := "", OldOptions := ""
		, 	f_ChangeExisting := false	;this flag is set if only existing definition must be changed (no need to create a new one)
 		,	SendFun := "", Overwrite := ""
		,	key := 0
		,	DuplicatedKey := 0
		, 	value := "", WhichGuiEnable := "", TheWholeFile := "", LibraryHeader := ""
		,	HC2SubstOpt := ""	;hotstring (definition) C2 substitute options (string); variable to keep that user wants to set up C2 option for order of letters; actually what is set for Hotstring function is "" option instead of "C2" option

	;1. Read all inputs.
	WhichGuiEnable := F_WhichGui()
	if (F_ReadUserInputs(&vHotstring, &NewOptions, &SendFun))	;return true (1) in case of any problem. 
		return
	
	;2. Create or modify (triggerstring, hotstring) definition according to inputs. 
	V1_Gui("HS3: Default")	;All of the ListView function operate upon the current default GUI window.
	for key, value in a_Triggerstring	;at first check if the same triggerstring does not exist in the same library
	{
		if (a_Triggerstring[key] == v_Triggerstring) 
			and (a_Library[key] = SubStr(v_SelectHotstringLibrary, 1, -4))	;case sensitive string comparison!
		{
			OldOptions 		:= a_Options[key]
		,	f_ChangeExisting := true	;if exist in the same library, no new definition is required, so set the flag (existing definition will be just changed)
		,	DuplicatedKey		:= key
			break
		}
	}
	if (!f_ChangeExisting)
	{			;second check, look into the same library / definition if they do not differ from each other when case is checked
		key := 0	;the seconu use of "for" loop require zeroing of index variable
		for key, value in a_Triggerstring
		{
			if (a_Triggerstring[key] = v_Triggerstring) 
				and (a_Library[key] = SubStr(v_SelectHotstringLibrary, 1, -4))	;case insensitive string comparison!
			{
				OldOptions 		:= a_Options[key]
				if (InStr(OldOptions, "C", false)) and (InStr(NewOptions, "C", false))	;if old definitions had C option set and new definition has C option set and they are not identical.
				{
					f_ChangeExisting := false
					break
				}
				else
				{
					V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["In order to add similar definition to existing one use C option for both definitions (old and new) and change the case of triggerstrings."])
					return
				}
			}
		}
	}

	key := 0	;the seconu use of "for" loop require zeroing of index variable
	for key, value in a_Triggerstring	;third check, this time check all other libraries if the same definition does not exist elsewhere. If it does, ask user what to do.
	{
		if (a_Library[key] != SubStr(v_SelectHotstringLibrary, 1, -4))	
			and (a_Triggerstring[key] = v_Triggerstring)				;case insensitive string comparison!
		{
			f_ChangeExisting := false
			V1_MsgBox(c_MB_I_Info + c_MB_B_YesNo, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The triggerstring"] . A_Space . "`"" .  v_Triggerstring . "`"" . A_Space .  TransA["already exists in another library"] . ":" . A_Space . a_Library[key] . "." . "csv" . "`n`n" . TransA["Do you want to proceed?"] . "`n`n" . TransA["If you answer `"No`" edition of the current definition will be interrupted."] . "`n" . TransA["If you answer `"Yes`" definition existing in another library will not be changed."])
			if (V1_MsgResult = "No")
			{
				Switch WhichGuiEnable, false	;Enable all GuiControls for time of adding / editing of d(t, o, h)	
				{
					Case "HS3":
						V1_GuiControl("+Redraw", IdListView1)	; -Readraw: This option serves as a hint to the control that allows it to allocate memory only once rather than each time a row is added, which greatly improves row-adding performance (it may also improve sorting performance).
						F_GuiHS3_EnDis("Enable")
					Case "HS4": 	F_GuiHS4_EnDis("Enable")
				}
				return
			}
			if (V1_MsgResult = "Yes")
				break
		}
	}
	
	; 3. Modify existing definition
	if (f_ChangeExisting)	;modify existing definition
	{
		if (NewOptions = OldOptions) and (vHotstring == a_Hotstring[DuplicatedKey]) and (SendFun = a_OutputFunction[DuplicatedKey]) and (v_Comment == a_Comment[DuplicatedKey])
		{
			V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["New definition is identical with existing one. Please try again."])
			return
		}
		Switch WhichGuiEnable, false	;Disable all GuiControls for time of adding / editing of d(t, o, h)	
		{
			Case "HS3":	F_GuiHS3_EnDis("Disable")
			Case "HS4": 	F_GuiHS4_EnDis("Disable")
		}

		Overwrite := F_ChangeExistingDef(OldOptions, NewOptions, a_Triggerstring[DuplicatedKey], a_Library[DuplicatedKey], SendFun, vHotstring, v_Comment, a_EnableDisable[DuplicatedKey])
		if (Overwrite = "Yes")
		{
			V1_Gui("HS3Search: Destroy")
			F_ChangeDefInArrays(DuplicatedKey, NewOptions, SendFun, vHotstring, v_Comment)
			F_ModifyLV(v_Triggerstring, NewOptions, SendFun, vHotstring, v_Comment)

			;7. Delete library file.
			TheWholeFile := V1_FileRead(ini_HADL . "\" . v_SelectHotstringLibrary)
			LibraryHeader 	:= F_ExtractHeader(TheWholeFile)
			if (LibraryHeader)
				LibraryHeader 	:= "/*`n" . LibraryHeader . "`n*/`n`n"
			,	TheWholeFile	:= ""
			V1_FileDelete(ini_HADL . "\" . v_SelectHotstringLibrary)

			;8. Save List View into the library file.
			if (LibraryHeader)
				V1_FileAppend(LibraryHeader, ini_HADL . "\" . v_SelectHotstringLibrary, "UTF-8")
			F_SaveLVintoLibFile()
			Switch WhichGuiEnable, false	;Enable all GuiControls for time of adding / editing of d(t, o, h)
			{
				Case "HS3":	F_GuiHS3_EnDis("Enable")	
				Case "HS4": 	F_GuiHS4_EnDis("Enable")
			}
			V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) . A_Space . TransA["information"], TransA["New settings are now applied."], "10")	;dissapears after 10 s
			return
		}
		if (Overwrite = "No")
		{
			Switch WhichGuiEnable, false	;Enable all GuiControls for time of adding / editing of d(t, o, h)	
			{
				Case "HS3":
                         V1_GuiControl("+Redraw", IdListView1)	; -Readraw: This option serves as a hint to the control that allows it to allocate memory only once rather than each time a row is added, which greatly improves row-adding performance (it may also improve sorting performance).
                         F_GuiHS3_EnDis("Enable")	
				Case "HS4": 	F_GuiHS4_EnDis("Enable")
			}
			return
		}
	}

	; 4. Create new definition
	Switch WhichGuiEnable, false	;Disable all GuiControls for time of adding / editing of d(t, o, h)	
	{
		Case "HS3":	F_GuiHS3_EnDis("Disable")
		Case "HS4": 	F_GuiHS4_EnDis("Disable")
	}
	F_ModifyHDef(v_Triggerstring, NewOptions, vHotstring, SendFun, true, v_SelectHotstringLibrary)

	; 5. Update global arrays
	F_UpdateGlobalArrays(NewOptions, SendFun, "En", vHotstring)

	;6. Update and sort List View. ;future: gui parameter for sorting
	V1_LV_Add("Select",  "En", v_Triggerstring, NewOptions, SendFun, vHotstring, v_Comment)
	V1_LV_ModifyCol(2, "Sort")
	F_LV1_CopyContentToHS3()

	;7. Delete library file. 
	TheWholeFile := V1_FileRead(ini_HADL . "\" . v_SelectHotstringLibrary)
	LibraryHeader	:= F_ExtractHeader(TheWholeFile)
	if (LibraryHeader)
		LibraryHeader 	:= "/*`n" . LibraryHeader . "`n*/`n`n"
,		TheWholeFile	:= ""	

	V1_FileDelete(ini_HADL . "\" . v_SelectHotstringLibrary)

	;8. Save List View into the library file.
	if (LibraryHeader)
		V1_FileAppend(LibraryHeader, ini_HADL . "\" . v_SelectHotstringLibrary, "UTF-8")
	F_SaveLVintoLibFile()

	;9. Increment library counter.
	UpdateLibraryCounter(++v_LibHotstringCnt, ++v_TotalHotstringCnt)
	Switch WhichGuiEnable, false	;Enable all GuiControls for time of adding / editing of d(t, o, h)	
	{
		Case "HS3":	F_GuiHS3_EnDis("Enable")
		Case "HS4": 	F_GuiHS4_EnDis("Enable")
	}
	V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Hotstring added to the file"] . A_Space . v_SelectHotstringLibrary . "!", "10")	;this line should be the very last and user confirmation shouldn't be required (10 s, last parameter)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SaveLVintoLibFile()
{
	global	;assume-global mode of operation

	V1_FileAppend(F_ConvertListViewIntoTxt(), ini_HADL . "\" . v_SelectHotstringLibrary, "UTF-8")
	V1_GuiControl("+Redraw", IdListView1)	;Afterward, use GuiControl, +Redraw to re-enable redrawing (which also repaints the control).
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_UpdateGlobalArrays(NewOptions, SendFunFileFormat, EnDis, TextInsert)
{
	global	;assume-global mode of operation
	local	temp := ""
	a_Library			.Push(SubStr(v_SelectHotstringLibrary, 1, -4))
	a_Triggerstring	.Push(v_Triggerstring)
	a_Options	.Push(NewOptions)
	a_OutputFunction	.Push(SendFunFileFormat)
	a_EnableDisable	.Push(EnDis)
	a_Hotstring		.Push(TextInsert)
	a_Comment			.Push(v_Comment)
	a_Combined		.Push(v_Triggerstring . c_TextDelimiter . NewOptions . c_TextDelimiter . EnDis . c_TextDelimiter . TextInsert)
	F_Sort_a_Triggers(&a_Combined, ini_TipsSortAlphabetically, ini_TipsSortByLength)
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ChangeDefInArrays(key, NewOptions, SendFun, TextInsert, v_Comment)
{
	global	;assume-global mode of operation
	local	index := 0

	a_Triggerstring[key] 	:= v_Triggerstring
, 	a_Options[key] 	:= NewOptions
, 	a_OutputFunction[key] 	:= SendFun
, 	a_Hotstring[key] 		:= TextInsert
, 	a_Comment[key] 		:= v_Comment
	for index, _ in a_Combined	;recreate array a_Combined
		a_Combined[index] := a_Triggerstring[index] . c_TextDelimiter . a_Options[index] . c_TextDelimiter . a_EnableDisable[index] . c_TextDelimiter . a_Hotstring[index]
	F_Sort_a_Triggers(&a_Combined, ini_TipsSortAlphabetically, ini_TipsSortByLength)	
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
	local 	NoOnTheList := 0, Temp1 := "", SourceLibrary := "", DestinationLibrary := "", SearchedTriggerstring := ""
,			Triggerstring := "", TriggOpt := "", OutFun := "", EnDis := "", Hotstring := "", Comment := ""
,			WhichRow := 0, TheWholeFile := "", LibraryHeader := ""

	DetectHiddenWindows(true)
	if WinExist("ahk_id"  HS3SearchHwnd)	;In case HS3Search was available (only hidden) on time of Move, it must be destroyed. If it is not destroyed, it shows old search results, so before Move.
		V1_Gui("HS3Search: Destroy")
	DetectHiddenWindows(false)
	V1_Gui("HS3:			+Disabled")
	V1_Gui("MoveLibs: 	Default")
	V1_Gui("MoveLibs: 	Submit", "NoHide")
	NoOnTheList := V1_LV_GetNext("S")
	OutputDebug("NoOnTheList:" . NoOnTheList . "`n")
	if (NoOnTheList = 0)
	{
		V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["There is the only one library, so you can't move definition to another library."])
		V1_Gui("HS3:			-Disabled")
		V1_Gui("MoveLibs: 	Destroy")
		return
	}	
	F_GuiHS3_EnDis("Disable")			;Disable all GuiControls for deletion time d(t, o, h)

	DestinationLibrary := V1_LV_GetText(NoOnTheList)	;row number DestinationLibrary into OutputVar = v_SelectHotstringLibrary
	V1_Gui("HS3:			-Disabled")
	V1_Gui("MoveLibs: 	Destroy")
	SourceLibrary := V1_GuiControlGet("", IdDDL2)

	V1_Gui("HS3:			Default")
	WhichRow := V1_LV_GetNext(, "Focused")
	EnDis := V1_LV_GetText(WhichRow, 1)
	Triggerstring := V1_LV_GetText(WhichRow, 2)
	TriggOpt := V1_LV_GetText(WhichRow, 3)
	OutFun := V1_LV_GetText(WhichRow, 4)
	Hotstring := V1_LV_GetText(WhichRow, 5)
	Comment := V1_LV_GetText(WhichRow, 6)

	V1_GuiControl("ChooseString", IdDDL2, DestinationLibrary)
	V1_Gui("HS3: 		Submit", "NoHide")	;this line is necessary to v_SelectHotstringLibrary <- DestinationLibrary
	F_SelectLibrary()	;DestinationLibrary 
	Loop V1_LV_GetCount()
	{
		Temp1 := V1_LV_GetText(A_Index, 2)
		if (Temp1 == Triggerstring)
		{
			V1_MsgBox("308", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], TransA["The selected triggerstring already exists in destination library file:"] . "`n`n" 	. Triggerstring . "`n" 	. DestinationLibrary . "`n`n" . TransA["Do you want to replace it with source definition?"])
			if (V1_MsgResult = "Yes")
			{
				V1_LV_Delete(A_Index)
			}
			if (V1_MsgResult = "No")
			{
				V1_Gui("HS3:			-Disabled")
				V1_Gui("HS3:			Default")
				F_GuiHS3_EnDis("Enable")
				return
			}
		}
	}
	
	V1_LV_Add("", EnDis, Triggerstring, TriggOpt, OutFun, Hotstring, Comment) ;add to ListView
	V1_LV_ModifyCol(2, "Sort")
	TheWholeFile := V1_FileRead(ini_HADL . "\" . DestinationLibrary)

	LibraryHeader	:= F_ExtractHeader(TheWholeFile)
	if (LibraryHeader)
		LibraryHeader 	:= "/*`n" . LibraryHeader . "`n*/`n`n"
,		TheWholeFile	:= ""	
	V1_FileDelete(ini_HADL . "\" . DestinationLibrary)	;delete the old destination file.
	if (LibraryHeader)
		V1_FileAppend(LibraryHeader, ini_HADL . "\" . DestinationLibrary, "UTF-8")
	V1_FileAppend(F_ConvertListViewIntoTxt(), ini_HADL . "\" . DestinationLibrary, "UTF-8")
	
	V1_GuiControl("ChooseString", IdDDL2, SourceLibrary)
	V1_Gui("HS3: 		Submit", "NoHide")	;this line is necessary to v_SelectHotstringLibrary <- SourceLibrary
	F_SelectLibrary() ;Remove the definition from source table / file.
	Loop V1_LV_GetCount()
	{
		Temp1 := V1_LV_GetText(A_Index, 2)
		if (Temp1 == Triggerstring)
		{
			V1_LV_Delete(A_Index)
			break
		}
	}
	TheWholeFile := V1_FileRead(ini_HADL . "\" . SourceLibrary)
	LibraryHeader	:= F_ExtractHeader(TheWholeFile)
	if (LibraryHeader)
		LibraryHeader 	:= "/*`n" . LibraryHeader . "`n*/`n`n"
,		TheWholeFile	:= ""	
	V1_FileDelete(ini_HADL . "\" . SourceLibrary)	;delete the old source filename.
	if (LibraryHeader)
		V1_FileAppend(LibraryHeader, ini_HADL . "\" . SourceLibrary, "UTF-8")
	V1_FileAppend(F_ConvertListViewIntoTxt(), ini_HADL . "\" . SourceLibrary, "UTF-8")
	F_LoadLibrariesToTables()	; Hotstrings are already loaded by function F_LoadHotstringsFromLibraries(), but auxiliary tables have to be loaded again. Those (auxiliary) tables are used among others to fill in LV_ variables.
	V1_GuiControl("ChooseString", IdDDL2, DestinationLibrary)
	V1_Gui("HS3: 		Submit", "NoHide")	;this line is necessary to v_SelectHotstringLibrary <- DestinationLibrary
	F_SelectLibrary()	;DestinationLibrary
	Loop V1_LV_GetCount()
	{
		v_SearchedTriggerString := V1_LV_GetText(A_Index, 2)
		if (v_SearchedTriggerString == Triggerstring)
		{
			V1_LV_Modify(A_Index, "Vis +Select +Focus")
			break
		}
	}
	F_GuiHS3_EnDis("Enable")			;Enable all GuiControls after deletion
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_RemoveFromSearchTable(triggerstring)
{
	global	;assume-global mode of operation
	local	temp 	:= SubStr(v_SelectHotstringLibrary, 1, -4)
		,	key 		:= 0
		,	value 	:= ""

	for key, value in a_Triggerstring
		if (value == triggerstring) and (a_Library[key] = temp)
		{
			a_Library			.RemoveAt(key)
			a_Triggerstring	.RemoveAt(key)
			a_Options			.RemoveAt(key)
			a_OutputFunction	.RemoveAt(key)
			a_EnableDisable	.RemoveAt(key)
			a_Hotstring		.RemoveAt(key)
			a_Comment			.RemoveAt(key)
			break
		}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_DeleteHotstring()
{
	global ;assume-global mode
	local 	LibraryFullPathAndName 	:= ini_HADL . "\" . v_SelectHotstringLibrary
		, 	TheWholeFile 			:= ""
		, 	LibraryHeader 			:= ""
		,	SelectedRow 			:= 0
		, 	EnDis 				:= ""
		, 	OldOptions 			:= ""
		,	triggerstring 			:= ""
		, 	options 				:= ""
		, 	hotstring 			:= ""
		,	outfun 				:= ""

	V1_Gui("HS3: Default")
	F_GuiHS3_EnDis("Disable")			;Disable all GuiControls for deletion time d(t, o, h)	
	V1_Gui("HS3: +OwnDialogs")
	
	SelectedRow := V1_LV_GetNext()
	if (!SelectedRow) 
	{
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Select a row in the list-view, please!"])
		F_GuiHS3_EnDis("Enable")			;Enable all GuiControls for deletion time d(t, o, h)	
		return
	}
	EnDis := V1_LV_GetText(SelectedRow, 1)	;enabled or disabled definition
	triggerstring := V1_LV_GetText(SelectedRow, 2)	;triggerstring
	options := V1_LV_GetText(SelectedRow, 3)	;options
	outfun := V1_LV_GetText(SelectedRow, 4)	;output function
	hotstring := V1_LV_GetText(SelectedRow, 5)	;hotstring
	V1_MsgBox(c_MB_DB_2nd + c_MB_I_Info + c_MB_B_YesNo, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Selected definition d(t, o, h) will be deleted. Do you want to proceed?"] . "`n`n" . TransA["triggerstring"] . ":" 	. A_Space . triggerstring . "`n" . TransA["options"] . ":" 		. A_Space . options . "`n" . TransA["hotstring"] . ":" 		. A_Space . hotstring)
	OldOptions := options		
	if (V1_MsgResult = "No")
	{
		F_GuiHS3_EnDis("Enable")			;Enable all GuiControls for deletion time d(t, o, h)	
		return
	}	
	
	;1. Remove selected library file.
	TheWholeFile := V1_FileRead(LibraryFullPathAndName)
	LibraryHeader :=  F_ExtractHeader(TheWholeFile)
	if (LibraryHeader)
		LibraryHeader 	:= "/*`n" . LibraryHeader . "`n*/`n`n"
	,	TheWholeFile	:= ""
	V1_FileDelete(LibraryFullPathAndName)

	;2. Disable selected hotstring.

	;In order to switch off, some options have to run in "reversed" state:
	if (EnDis = "En")	;only if definition is enabled, at first try to disable it (if it is disabled, just delete it)
	{
		if (InStr(options, "C2"))
			options := StrReplace(options, "C2", "")	;actually "C2" isn't allowed / existing argument of "Hotstring" function can understand so just before this function is called the "NewOptions" string is checked if there is "C2" available. If it does, "C2" is replaced with "".
		if (InStr(options, "*"))
			options := StrReplace(options, "*", "*0")
		if (InStr(options, "B0"))
			options := StrReplace(options, "B0", "B")
		if (InStr(options, "O"))
			options := StrReplace(options, "O", "O0")
		if (InStr(options, "Z"))
			options := StrReplace(options, "Z", "Z0")

		F_ModifyHDef(triggerstring, options, hotstring, outfun, false, v_SelectHotstringLibrary)	;disable this definition
	}
	
	;3. Remove selected row from List View.
	V1_LV_Delete(SelectedRow)
	
	;4. Save List View into the library file.
	if (LibraryHeader)
		V1_FileAppend(LibraryHeader, LibraryFullPathAndName, "UTF-8")
	V1_FileAppend(F_ConvertListViewIntoTxt(), LibraryFullPathAndName, "UTF-8")
	
	;5. Decrement library counter.
	UpdateLibraryCounter(--v_LibHotstringCnt, --v_TotalHotstringCnt)
	
	;6. Remove from "Search" tables. Unfortunately index (SelectedRow) is sufficient only for one table, and in Searching there is "super table" containing all definitions from all available tables.
	F_RemoveFromSearchTable(triggerstring)
	;7. Recreate triggerstring tips.
	F_Recreate_CombinedTable()
	F_Sort_a_Triggers(&a_Combined, ini_TipsSortAlphabetically, ini_TipsSortByLength)	
	F_GuiHS3_EnDis("Enable")			;Enable all GuiControls for deletion time d(t, o, h)
	V1_Gui("HS3Search: Destroy")
	V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The definition"] . ":" . "`n`n" . TransA["triggerstring"] . ":" 	. A_Space . triggerstring . "`n" . TransA["options"] . ":" 		. A_Space . OldOptions . "`n" . TransA["hotstring"] . ":" 		. A_Space . hotstring . "`n`n" . TransA["was just deleted from"] . "`n`n" . TransA["Library name:"] 		. A_Space . v_SelectHotstringLibrary, "10")	;10 s timeout
	F_SearchSimilarDef(triggerstring)		;try to enable other definition starting from the same triggestring
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ConvertListViewIntoTxt()
{
	local txt := "", txt1 := "", txt2 := "", txt3 := "", txt4 := "", txt5 := "", txt6 := ""
	Loop V1_LV_GetCount()
	{
		txt1 := V1_LV_GetText(A_Index, 3)	;options
		txt2 := V1_LV_GetText(A_Index, 2)	;triggerstring
		txt3 := V1_LV_GetText(A_Index, 4)	;function
		txt4 := V1_LV_GetText(A_Index, 1)	;EnDis
		txt5 := V1_LV_GetText(A_Index, 5)	;hotstring
		txt6 := V1_LV_GetText(A_Index, 6)	;comment
		txt .= txt1 . c_TextDelimiter . txt2 . c_TextDelimiter . txt3 . c_TextDelimiter . txt4 . c_TextDelimiter . txt5 . c_TextDelimiter . txt6 . "`n"	;library file format: options‖triggerstring‖function‖EnDis‖hotstring‖comment
	}
	return txt
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_SearchSimilarDef(Triggerstring)	;search for similar definition and enable it
{
	global	;assume-global mode of operation
	local	key := 0

	for key, _ in a_Triggerstring
	{
		if (a_Triggerstring[key] == Triggerstring) ;case sensitive string comparison!
		and (a_EnableDisable[key] = "En")
		{
			V1_MsgBox(c_MB_I_Info, SubStr(A_ScriptName, 1, -4) . A_Space . TransA["information"], TransA["Found another definition which will be enabled"] . ":" . "`n`n" . TransA["triggerstring"] . ":" 	. A_Space . a_Triggerstring[key] 	. "`n" . TransA["options"] . ":" 		. A_Space . a_Options[key] 		. "`n" . TransA["hotstring"] . ":" 		. A_Space . a_Hotstring[key] 		. "`n" . TransA["output function"] . ":" 	. A_Space . a_OutputFunction[key] 	. "`n" . TransA["library"] . ":" 		. A_Space . a_Library[key])
			F_ModifyHDef(a_Triggerstring[key], a_Options[key], a_Hotstring[key], a_OutputFunction[key], true, a_Library[key])
		}
	}
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_LoadHotstringsFromLibraries()
{
	global ; assume-global mode of operation
	local key := "", value := ""

	a_Library 		:= []	;initialization of global variable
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
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_LoadTTperLibrary()	;Load Triggerstring Tips per library, as specified in Config.ini (variable ini_ShowTipsLib)
{
	global 	;assume-global mode
	local 	key := "", value := ""

	for key, value in ini_ShowTipsLib
		if (value) and (ini_LoadLib[key])
			F_LoadTriggTipsFromFile(key)
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_LoadTriggTipsFromFile(LibraryFilename)
{
	global ;assume-global mode of operation
	local	key := 0,	value := "", TheWholeFile := ""	;LibraryFilename containts extenstion
,			BegCom := false, ExternalIndex := 0
,			tmp1 := "", tmp2 := "", tmp3 := "", tmp4 := ""
,			LibraryName := SubStr(LibraryFilename, 1, -4)	;LibraryFilename without extension

	TheWholeFile := V1_FileRead(ini_HADL . "\" . LibraryFilename)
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
		
          ExternalIndex++
		Loop Parse, A_LoopField, c_TextDelimiter
		{
			Switch A_Index, false
			{
				Case 1:	tmp2 := A_LoopField
				Case 2:	tmp1 := A_LoopField
				Case 4:	tmp3 := A_LoopField
				Case 5:	tmp4 := A_LoopField
			}
		}
		a_Combined.Push(tmp1 . c_TextDelimiter . tmp2 . c_TextDelimiter . tmp3 . c_TextDelimiter . tmp4)
	}	
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_UnloadTriggTipsFromMemory(LibraryFilename)
{
	global ;assume-global mode of operation
	local	key := 0,	value := ""
		, 	LibraryName := SubStr(LibraryFilename, 1, -4)	;remove extension
		,	key2 := 0
	
	for key, value in a_Library
	{
		if (value = LibraryName)
		{
			while (a_Library[key] = LibraryName)
			{
				a_Library			.RemoveAt(key)
				a_Triggerstring	.RemoveAt(key)
				a_Options			.RemoveAt(key)
				a_EnableDisable	.RemoveAt(key)
				a_OutputFunction	.RemoveAt(key)
				a_Hotstring		.RemoveAt(key)
				a_Comment			.RemoveAt(key)
			}
		}
	}
	F_Recreate_CombinedTable()
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_Recreate_CombinedTable()
{
	global ;assume-global mode of operation
	local	key := 0,	key2 := 0, value := ""

	a_Combined := []
	for key, value in ini_ShowTipsLib
	{
		if (value)
		{
			for key2, _ in a_Library
				if (a_Library[key2] = SubStr(key, 1, -4))	;remove extension
					a_Combined.Push(a_Triggerstring[key2] . c_TextDelimiter . a_Options[key2] . c_TextDelimiter . a_EnableDisable[key2] . c_TextDelimiter . a_Hotstring[key2])
		}
	}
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
		F_LoadTriggTipsFromFile(V1_A_ThisMenuItem)
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The (triggerstring, hotstring) definitions have been uploaded from library file"] . ":" . "`n`n" . V1_A_ThisMenuItem)
	}
	else
	{
		F_UnloadHotstringsFromFile(V1_A_ThisMenuItem)
		F_UnloadTriggTipsFromMemory(V1_A_ThisMenuItem)
		V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["The (triggerstring, hotstring) definitions stored in the following library file have been unloaded from memory"] . ":" . "`n`n" . V1_A_ThisMenuItem)
	}
	F_ValidateIniLibSections()	; Load from / to Config.ini from Libraries folder
	F_UpdateSelHotLibDDL()
	F_Clear()					;clear all fields of HS3 / HS4 GUI
	F_RefreshListOfLibraryTips()
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_UnloadHotstringsFromFile(nameoffile)
{	
	global ;assume-global mode of operation
	local	v_TheWholeFile := ""
		,	TriggerString 	:= ""
		,	Options 		:= ""
		,	HotString 	:= ""
		,	OutFun		:= ""
		,	Library		:= ""
		, 	key := 0, value := ""
		,	FilenameWitoutExt := SubStr(nameoffile, 1, -4)
	
	for key, value in a_Library
	{
		if (value = FilenameWitoutExt)
		{
			Options := a_Options[key]
			if (InStr(Options, "*"))
				Options := StrReplace(Options, "*", "*0")
			if (InStr(Options, "B0"))
				Options := StrReplace(Options, "B0", "B")
			if (InStr(Options, "O"))
				Options := StrReplace(Options, "O", "O0")
			if (InStr(Options, "Z"))
				Options := StrReplace(Options, "Z", "Z0")
			TriggerString 	:= a_Triggerstring[key]
		,	HotString		:= a_Hotstring[key]
		,	OutFun		:= a_OutputFunction[key]

		if (a_EnableDisable[key] = "En")
			F_ModifyHDef(TriggerString, Options, HotString, OutFun, false, FilenameWitoutExt)	
		}
	}
	key := 0, value := ""
	for key, value in a_Library
	{
		if (value = FilenameWitoutExt)
		{
			while (a_Library[key] = FilenameWitoutExt)
			{
				a_Library			.RemoveAt(key)
				a_Triggerstring	.RemoveAt(key)
				a_Options			.RemoveAt(key)
				a_EnableDisable	.RemoveAt(key)
				a_OutputFunction	.RemoveAt(key)
				a_Hotstring		.RemoveAt(key)
				a_Comment			.RemoveAt(key)
				--v_TotalHotstringCnt
			}
		}
	}
	UpdateLibraryCounter(v_LibHotstringCnt, v_TotalHotstringCnt)
}
; ------------------------------------------------------------------------------------------------------------------------------------
F_LoadDefinitionsFromFile(nameoffile) ; load definitions d(t, o, h) from library file (.csv) into memory and to tables: -> F_CreateHotstring
{
	global ;assume-global mode
	local 	name 		:= SubStr(nameoffile, 1, -4) ;filename without extension
		, 	TheWholeFile 	:= ""
		,	BegCom 		:= false
		,	Triggerstring 	:= ""
		,	Hotstring := ""
		, 	options := ""
	
	F_CheckFileEncoding(ini_HADL . "\" . nameoffile)	;additional check if library files encoding is equal to UTF-8 with BOM 
	TheWholeFile := V1_FileRead(ini_HADL . "\" . nameoffile)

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
		
		F_CreateHotstring(A_LoopField, nameoffile)
		Loop Parse, A_LoopField, c_TextDelimiter
		{
			Switch A_Index, false
			{
				Case 1:	
					options := A_LoopField
					a_Options.Push(A_LoopField)
				Case 2:	
					Triggerstring := A_LoopField
					a_Triggerstring.Push(Triggerstring)
				Case 3:	a_OutputFunction.Push(A_LoopField)
				Case 4:	a_EnableDisable.Push(A_LoopField)
				Case 5:	
					Hotstring := A_LoopField
					if (InStr(A_LoopField, c_MHDelimiter))
						options := "multi"
					else
						options := ""
					a_Hotstring.Push(A_LoopField)
				Case 6:	a_Comment.Push(A_LoopField)
			}
		}
		++v_TotalHotstringCnt
		a_Library.Push(name) ;for function Search
	}
	UpdateLibraryCounter(v_LibHotstringCnt, v_TotalHotstringCnt)
}
 ; ------------------------------------------------------------------------------------------------------------------------------------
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
	
	Loop Files, ini_HADL . "\*.csv"
		o_Libraries.Push(A_LoopFileName)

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
F_LoadLibrariesToTables()
{ 
	global	;assume-global mode
	local 	name := "", varSearch := "", tabSearch := "", BegCom := false

		a_Library 				:= []
	,	a_Options 			:= []
	,	a_Triggerstring 			:= []
	,	a_OutputFunction 			:= []
	,	a_EnableDisable 			:= []
	,	a_Hotstring				:= []
	,	a_Comment 				:= []
	
	; Prepare TrayTip message taking into account value of command line parameter.
	if (v_SilentMode == "l")
		V1_TrayTip(A_ScriptName . " - Lite mode", TransA["Loading hotstrings from libraries..."], "1")
	else 
		V1_TrayTip(A_ScriptName, TransA["Loading hotstrings from libraries..."], "1")
	
	;Here content of libraries is loaded into set of tables
	Loop Files, ini_HADL . "\*.csv"
	{
		Loop
		{
			varSearch := V1_FileReadLine(A_LoopFilePath, A_Index)
			if (V1_ErrorLevel)
				break
			if (SubStr(varSearch, 1, 1) = ";")	;catch the comments
				continue
			if (SubStr(varSearch, 1, 2) = "/*")	;catch beginning of the first comment in the file = beginning of header
			{
				BegCom := true
				continue
			}
			if (BegCom) and (SubStr(varSearch, -2) = "*/") ;catch the end of the last comment in the file = end of of header
			{
				BegCom := false
				continue
			}
			if (BegCom)
				continue
			if (!varSearch)	;ignore empty lines
				continue

			name 	:= SubStr(A_LoopFileName, 1, -4)
,			tabSearch := StrSplit(varSearch, c_TextDelimiter)
,			a_Library			.Push(name)
,			a_Options	.Push(tabSearch[1])
,			a_Triggerstring	.Push(tabSearch[2])
,			a_OutputFunction	.Push(tabSearch[3])
,			a_EnableDisable	.Push(tabSearch[4])
,			a_Hotstring		.Push(tabSearch[5])
,			a_Comment			.Push(tabSearch[6])
		}
	}
	V1_TrayTip(A_ScriptName, TransA["Hotstrings have been loaded"], "1")
}
; - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
F_ImportLibrary()
{
	global	;assume-global mode
	local 	HS3GuiWinX := 0, HS3GuiWinY := 0, HS3GuiWinW := 0, HS3GuiWinH := 0
,			ImportGuiWinW := 0, ImportGuiWinH := 0
,			OutputFile := "", OutNameNoExt := ""
,			TotalLines := 9999, line := "", Progress := 100
,			a_Hotstring := [], Options := "", Trigger := "", Hotstring := ""
,			TheWholeFile := ""
,			OutVarTemp := 0, 	OutVarTempX := 0, 	OutVarTempY := 0, 	OutVarTempW := 0, 	OutVarTempH := 0
,			xNext := 0, 		yNext := 0, 			wNext := 0, 			hNext := 0
,			NewStr := "", LibraryName := ""
,			key := "", value := 0, f_ExistedLib := false, BegCom := false
,			EnDis := "En", OutFun := "SI", Comment := "", WhichGUI := ""

	WhichGUI := F_WhichGui()
	V1_Gui(WhichGUI . ":" . A_Space . "+OwnDialogs")
	LibraryName := V1_FileSelectFile("3", v_ScriptDir, TransA["Choose (.ahk) file containing (triggerstring, hotstring) definitions for import"], "AutoHotkey (*.ahk)")
	if (!LibraryName)
		return
	SplitPath(LibraryName, , , , &OutNameNoExt)
	OutputFile := ini_HADL . "\" . OutNameNoExt . ".csv"
	
	if (FileExist(OutputFile))
	{
		V1_MsgBox("52", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], TransA["Such file already exists"] . ":" . "`n`n" . OutputFile . "`n`n" . TransA["Do you want to overwrite it?"] . "`n`n" . TransA["If you answer `"Yes`", the existing file will be overwritten. This is recommended choice. If you answer `"No`", new content will be added to existing file."])
		if (V1_MsgResult = "Yes")	;check if it was loaded. if yes, recommend restart of application, because "Total" counter and Hotstrings definitions will be incredible.
		{
			for key, value in ini_LoadLib
				if (key = OutNameNoExt)
					f_ExistedLib := true
			V1_FileDelete(OutputFile)
		}
	}
	
	NewStr := RegExReplace(TransA["Import from .ahk to .csv"], "&", "")
	
	V1_Gui("Import: New", "+Border -Resize -MaximizeBox -MinimizeBox +HwndImportGuiHwnd +Owner +OwnDialogs", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . NewStr)
	V1_Gui("Import: Margin", c_xmarg, c_ymarg)
	V1_Gui("Import: Color", c_WindowColor, c_ControlColor)
	V1_Gui("Import: Font", "s" . c_FontSize . A_Space . "norm" . A_Space . "c" . c_FontColor, c_FontType)
	
	V1_Gui("Import: Add", "Text", "x0 y0 HwndIdImport_T1", TransA["Conversion of .ahk file into new .csv file (library) and loading of that new library"])
	V1_Gui("Import: Add", "Progress", "x0 y0 HwndIdImport_P1 cBlue", "0")
	V1_Gui("Import: Add", "Text", "x0 y0 HwndIdImport_T2", TransA["Converted"] . A_Space . Progress . A_Space . TransA["of"] . A_Space . TotalLines . A_Space . TransA["(triggerstring, hotstring) definitions"] . A_Space . "(" . Progress . A_Space . "%" . ")")
	TotalLines := 0
, 	Progresss := 0
	V1_P := V1_ControlPos("Pos", IdImport_T1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	xNext := c_xmarg
,	yNext := c_ymarg
	V1_GuiControl("Move", IdImport_T1, "x" xNext . A_Space . "y" yNext)
;Gui, Import: Show, Center AutoSize
	yNext += c_HofText + c_ymarg
	V1_GuiControl("Move", IdImport_T2, "x" xNext . A_Space . "y" yNext)
	V1_P := V1_ControlPos("Pos", IdImport_T1), OutVarTempX := V1_P.X, OutVarTempY := V1_P.Y, OutVarTempW := V1_P.W, OutVarTempH := V1_P.H
	wNext := OutVarTempW
,	hNext := c_HofText
	V1_GuiControl("Move", IdImport_P1, "x" xNext . A_Space . "y" yNext . A_Space . "w" wNext . A_Space . "h" . hNext)
	yNext += c_HofText + c_ymarg
	V1_GuiControl("Move", IdImport_T2, "x" xNext . A_Space . "y" yNext)
;Gui, Import: Show, Center AutoSize
	V1_Gui("Import: Show", "Hide")
	
	Switch WhichGUI, false
	{
		Case "HS3": V1_P := V1_WinGetPos("ahk_id" . HS3GuiHwnd), HS3GuiWinX := V1_P.X, HS3GuiWinY := V1_P.Y, HS3GuiWinW := V1_P.W, HS3GuiWinH := V1_P.H
		Case "HS4": V1_P := V1_WinGetPos("ahk_id" . HS4GuiHwnd), HS3GuiWinX := V1_P.X, HS3GuiWinY := V1_P.Y, HS3GuiWinW := V1_P.W, HS3GuiWinH := V1_P.H
	}
	DetectHiddenWindows(true)
	V1_P := V1_WinGetPos("ahk_id" . ImportGuiHwnd), ImportGuiWinW := V1_P.W, ImportGuiWinH := V1_P.H
	DetectHiddenWindows(false)
	V1_Gui(WhichGUI . ":" . A_Space . "+Disabled")
	V1_Gui("Import: Show", "x" . HS3GuiWinX + (HS3GuiWinW - ImportGuiWinW) / 2 . A_Space . "y" . HS3GuiWinY + (HS3GuiWinH - ImportGuiWinH) / 2 . A_Space . "AutoSize")
	
	TheWholeFile := V1_FileRead(LibraryName)
	TotalLines := F_HowManyLines(TheWholeFile)
	
	if (TotalLines = 0)
	{
		V1_MsgBox("48", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], TransA["The selected file is empty. Process of import will be interrupted."])
		return
	}
	if (WhichGui = "HS4") ;in order to have access to ListView even when HS4 is active, temporarily default gui is switched to HS3.
		V1_Gui("HS3: Default")
	V1_GuiControl("Count" . TotalLines . A_Space . "-Redraw", IdListView1)	;This option serves as a hint to the control that allows it to allocate memory only once rather than each time a row is added, which greatly improves row-adding performance (it may also improve sorting performance).
	V1_LV_Delete()
	
	BegCom := false
	Loop Parse, TheWholeFile, "`n", "`r" A_Space "" A_Tab
	{
		if (!A_LoopField)							;ignore empty lines
			Continue
		if (SubStr(A_LoopField, 1, 2) = "/*") ;don't read lines containing comments
		{
			BegCom := true
			Continue
		}
		if (BegCom) and (SubStr(A_LoopField, -2) = "*/") ;ignore lines containing comments
		{
			BegCom := false
			Continue
		}
		if (BegCom)								;ignore lines containing comments
			Continue
		if (SubStr(A_LoopField, 1, 1) = ";")			;ignore lines containing comments
			Continue
		Loop Parse, A_LoopField, ":", "`r"
		{
			Switch A_Index, false
			{
				Case 2: Options := A_LoopField
				Case 3: Trigger := A_LoopField
				Case 5: Hotstring := A_LoopField
			}
		}
		V1_LV_Add("", EnDis, Trigger, Options, OutFun, Hotstring)
		Progress := Round((A_Index / TotalLines) * 100)
		V1_GuiControl("", IdImport_T2, TransA["Converted"] . A_Space . A_Index . A_Space . TransA["of"] . A_Space . TotalLines . A_Space . TransA["(triggerstring, hotstring) definitions"] . A_Space . "(" . Progress . A_Space . "%" . ")")
		V1_GuiControl("", IdImport_P1, Progress)
	}
	V1_LV_ModifyCol(2, "Sort")
	TheWholeFile := ""
	V1_GuiControl("", IdImport_T1, TransA["Saving of sorted content into .csv file (library)"])
	Loop V1_LV_GetCount()
	{
		Options := V1_LV_GetText(A_Index, 1)
		Trigger := V1_LV_GetText(A_Index, 2)
		Hotstring := V1_LV_GetText(A_Index, 3)
		line := Options . c_TextDelimiter . Trigger . c_TextDelimiter . OutFun . c_TextDelimiter . EnDis . c_TextDelimiter . Hotstring . c_TextDelimiter . Comment
		TheWholeFile .= line . "`n"
		Progress := Round((A_Index / TotalLines) * 100)
		V1_GuiControl("", IdImport_P1, Progress)
		V1_GuiControl("", IdImport_T2, TransA["Saved"] . A_Space . A_Index . A_Space . TransA["of"] . A_Space . TotalLines . A_Space . TransA["(triggerstring, hotstring) definitions"] . A_Space . "(" . Progress . A_Space . "%" . ")")
	}	
	V1_FileAppend(TheWholeFile, OutputFile, "UTF-8")
	
	V1_LV_Delete()
	V1_GuiControl("+Redraw", IdListView1)	;Afterward, use GuiControl, +Redraw to re-enable redrawing (which also repaints the control).
	V1_Gui(WhichGUI . ":" . A_Space . "-Disabled")
	V1_Gui("Import: Destroy")
	
	V1_MsgBox("64", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["information"], TransA["Library has been imported."])
	if (f_ExistedLib)
	{
		V1_MsgBox("", "48", SubStr(A_ScriptName, 1, -4) . ":" . A_Space . TransA["warning"], "TransA[`"The already imported file already existed. As a consequence some (triggerstring, hotstring) definitions could also exist and `"`"Total`"`" could be incredible. Therefore application will be now restarted in order to correctly apply the changes.`"]")
		F_SaveGUIPos()
		ini_GuiReload := true
		V1_IniWrite(ini_GuiReload, ini_HADConfig, "GraphicalUserInterface", "GuiReload")
		Reload()
	}
	else 
	{
		F_ValidateIniLibSections()
		F_RefreshListOfLibraries()	; this function calls F_RefreshListOfLibraryTips() as both options are interrelated
		F_UpdateSelHotLibDDL()
		F_LoadDefinitionsFromFile(OutNameNoExt . ".csv")
		F_LoadTriggTipsFromFile(OutNameNoExt . ".csv")
	}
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
	
	TheWholeFile := V1_FileRead(LibraryName)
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
	
	TheWholeFile := V1_FileRead(LibraryName)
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
