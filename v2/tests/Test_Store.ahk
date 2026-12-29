#Requires AutoHotkey v2.0
#Include TestCommon.ahk
#Include ..\lib\HotstringStore.ahk
T_RunAll()

T_With(Fn)	;runs Fn(Store) with temporary database, which is removed afterwards
{
	local Path := T_TempDb(), S := T_HotstringStore(Path)
	try
		Fn(S)
	finally
		S.Close(), T_RemoveDb(Path)
}

T_ImportText(S, Text, Name := "Lib", Skip := false)
{
	local Path := A_Temp "\hotstrings_test_" DllCall("GetCurrentProcessId") ".csv", F := FileOpen(Path, "w", "UTF-8")
	F.Write(Text), F.Close()
	try
		return S.ImportCsv(Path, Skip, 1, Name)
	finally
		FileDelete(Path)
}

Test_AddAndFind()
{
	T_With(Run)
	Run(S)
	{
		S.CreateLibrary("Lib")
		S.Add("Lib", "*Z", "Api/", "SI", "Application Programming Interface", "ż🐘")
		local F := S.Find("api/")
		T_Equal(F.Length, 1), T_Equal(F[1].Trigger, "Api/"), T_Equal(F[1].Comment, "ż🐘"), T_Equal(F[1].Library, "Lib")
	}
}

Test_NumericTriggerKeepsItsForm()
{
	T_With(Run)
	Run(S)
	{
		S.CreateLibrary("Lib")
		S.Add("Lib", "", "007", "SI", "1.50")
		T_Equal(S.Find("007")[1].Trigger, "007"), T_Equal(S.Find("007")[1].Hotstring, "1.50"), T_Equal(S.Find("7").Length, 0)
	}
}

Test_SqlSpecialCharactersAreSafe()
{
	T_With(Run)
	Run(S)
	{
		S.CreateLibrary("Lib"), S.CreateLibrary("O'Brien")
		S.Add("Lib", "*", "it's%_`"/", "SI", "'); DROP TABLE definition;--")
		T_Equal(S.Count(), 1), T_Equal(S.Find("it's%_`"/").Length, 1)
	}
}

Test_UpdateChangesOnlyOneCaseVariant()	;v1: F_ModifyLV compared without case, so "api" was changed instead of "API"
{
	T_With(Run)
	Run(S)
	{
		S.CreateLibrary("Lib")
		local a := S.Add("Lib", "CZ", "api", "SI", "lower"), b := S.Add("Lib", "CZ", "API", "SI", "upper")
		S.Update(b, "CZ", "API", "SI", "changed", "", true)
		T_Equal(S.Definitions("Lib")[1].Hotstring, "lower"), T_Equal(S.Definitions("Lib")[2].Hotstring, "changed")
	}
}

Test_DeleteAndMissingId()
{
	T_With(Run)
	Run(S)
	{
		S.CreateLibrary("Lib")
		local Id := S.Add("Lib", "", "a", "SI", "b")
		S.Delete(Id)
		T_Equal(S.Count(), 0)
		T_Throws(() => S.Delete(Id)), T_Throws(() => S.Update(Id, "", "a", "SI", "b", "", true)), T_Throws(() => S.Add("None", "", "x", "SI", "y"))
	}
}

Test_ForbiddenCharactersAreRefused()
{
	T_With(Run)
	Run(S)
	{
		S.CreateLibrary("Lib")
		T_Throws(() => S.Add("Lib", "", "a", "SI", "x‖y")), T_Throws(() => S.Add("Lib", "", "a", "SI", "x`ny")), T_Throws(() => S.Add("Lib", "", "", "SI", "x"))
		T_Equal(S.Count(), 0)
	}
}

Test_TipsAreSortedLimitedAndEnabledOnly()
{
	T_With(Run)
	Run(S)
	{
		S.CreateLibrary("Lib")
		S.Add("Lib", "", "abc", "SI", "1"), S.Add("Lib", "", "ABa", "SI", "2"), S.Add("Lib", "", "abb", "SI", "3", "", false), S.Add("Lib", "", "b", "SI", "4"), S.Add("Lib", "", "ab%", "SI", "5")
		local T := S.Tips("Ab", 10), Text := "", D
		for D in T
			Text .= D.Trigger " "
		T_Equal(Text, "ab% ABa abc "), T_Equal(S.Tips("ab", 2).Length, 2)
	}
}

Test_ImportExportIsIdentical()
{
	T_With(Run)
	Run(S)
	{
		local Text := "/*`r`nAuthor: ż`r`n*/`r`n`r`n*Z‖a/‖SI‖En‖x ‖`r`nZ‖b‖MSI‖Dis‖1¦2‖note`r`n"
		T_Equal(T_ImportText(S, Text).Count, 2)
		T_Equal(S.LibraryToCsv("Lib"), Text), T_Equal(S.Definitions("Lib")[2].Enabled, 0)
	}
}

Test_LfAndNoFinalEol()
{
	T_With(Run)
	Run(S)
	{
		local Text := "; comment`n‖a‖SI‖En‖x‖"
		T_ImportText(S, Text)
		T_Equal(S.LibraryToCsv("Lib"), Text)
	}
}

Test_MalformedIsRefusedAndOldContentStays()
{
	T_With(Run)
	Run(S)
	{
		T_ImportText(S, "‖old‖SI‖En‖x‖`n")
		T_Throws(() => T_ImportText(S, "‖new‖SI‖En‖x‖`nbroken line`n‖c‖SI‖x`n"))
		T_Equal(S.Definitions("Lib")[1].Trigger, "old")
		local R := T_ImportText(S, "‖new‖SI‖En‖x‖`nbroken line`n", , true)
		T_Equal(R.Count, 1), T_Equal(R.Malformed.Length, 1), T_Equal(R.Malformed[1].Line, 2)
	}
}

Test_ReimportReplaces()
{
	T_With(Run)
	Run(S)
	{
		T_ImportText(S, "‖a‖SI‖En‖x‖`n"), T_ImportText(S, "‖b‖SI‖En‖x‖`n")
		T_Equal(S.Count(), 1), T_Equal(S.Libraries().Length, 1)
	}
}

Test_DuplicatesAreKeptAndReported()
{
	T_With(Run)
	Run(S)
	{
		T_ImportText(S, "‖a‖SI‖En‖1‖`n‖a‖SI‖En‖2‖`n‖A‖SI‖En‖3‖`n")
		T_Equal(S.Count(), 3), T_Equal(S.Duplicates().Length, 1), T_Equal(S.Duplicates()[1][3], 2)
	}
}

Test_FailedTransactionIsRolledBack()
{
	T_With(Run)
	Run(S)
	{
		S.CreateLibrary("Lib")
		T_Throws(() => S.Db.Transaction(Body))
		T_Equal(S.Count(), 0)
		Body()
		{
			S.Add("Lib", "", "a", "SI", "b")
			throw Error("stop")
		}
	}
}

Test_ExportToFile()
{
	T_With(Run)
	Run(S)
	{
		local Path := A_Temp "\hotstrings_export_" DllCall("GetCurrentProcessId") ".csv", B
		T_ImportText(S, "‖a‖SI‖En‖x‖`r`n")
		S.ExportCsv("Lib", Path)
		B := FileRead(Path, "RAW")
		T_Equal(NumGet(B, 0, "UChar"), 0xEF, "BOM"), T_Equal(FileRead(Path, "UTF-8"), "‖a‖SI‖En‖x‖`r`n")
		T_Equal(FileExist(Path ".tmp"), "")
		FileDelete(Path)
	}
}

Test_EmptyLinesAndReplacementCharacterAreKept()
{
	T_With(Run)
	Run(S)
	{
		local Text := "‖a‖SI‖En‖" Chr(0xFFFD) "‖`r`n`r`n`r`n‖b‖SI‖En‖y‖`r`n"
		T_Equal(T_ImportText(S, Text).Malformed.Length, 0), T_Equal(S.LibraryToCsv("Lib"), Text)
	}
}

Test_NotUtf8IsRefused()
{
	T_With(Run)
	Run(S)
	{
		local Path := A_Temp "\hotstrings_ansi_" DllCall("GetCurrentProcessId") ".csv", F := FileOpen(Path, "w", "CP1250")
		F.Write("‖a‖SI‖En‖zażółć‖`n"), F.Close()
		try
			T_Throws(() => S.ImportCsv(Path))
		finally
			FileDelete(Path)
	}
}

T_Lines(S, Name := "Lib") => StrSplit(RTrim(S.LibraryToCsv(Name), "`n"), "`n")

Test_NewDefinitionIsPutInAlphabeticalOrder()	;so the exported file differs only in one line
{
	T_With(Run)
	Run(S)
	{
		T_ImportText(S, "‖abc‖SI‖En‖1‖`n‖abd‖SI‖En‖2‖`n‖b‖SI‖En‖3‖`n")
		S.Add("Lib", "", "ABCD", "SI", "x"), S.Add("Lib", "", "zz", "SI", "x"), S.Add("Lib", "", "a", "SI", "x")
		local Text := "", D
		for D in S.Definitions("Lib")
			Text .= D.Trigger " "
		T_Equal(Text, "a abc ABCD abd b zz ")
	}
}

Test_MoveKeepsTheRecordAndSortsIt()
{
	T_With(Run)
	Run(S)
	{
		T_ImportText(S, "*Z‖b‖MSI‖Dis‖1¦2‖note`n", "A"), T_ImportText(S, "‖a‖SI‖En‖1‖`n‖c‖SI‖En‖2‖`n", "B")
		local Id := S.Definitions("A")[1].Id
		S.Move(Id, "B")
		T_Equal(S.Definitions("A").Length, 0), T_Equal(S.LibraryToCsv("B"), "‖a‖SI‖En‖1‖`n*Z‖b‖MSI‖Dis‖1¦2‖note`n‖c‖SI‖En‖2‖`n")
		T_Equal(S.Definitions("B")[2].Id, Id), T_Throws(() => S.Move(Id, "None")), T_Throws(() => S.Move(999, "A"))
	}
}

Test_EnableRenameDeleteAndHeader()
{
	T_With(Run)
	Run(S)
	{
		T_ImportText(S, "/*`nold`n*/`n`n‖a‖SI‖En‖1‖`n")
		S.SetEnabled(S.Find("a")[1].Id, false), T_Equal(S.Find("a")[1].Enabled, 0), T_Throws(() => S.SetEnabled(999, true))
		T_Equal(S.Preamble("Lib"), "/*`nold`n*/`n`n"), S.SetPreamble("Lib", "/*`nnew`n*/`n")
		T_Equal(S.LibraryToCsv("Lib"), "/*`nnew`n*/`n‖a‖SI‖Dis‖1‖`n")
		S.Rename("Lib", "Other"), T_Equal(S.Has("lib"), 0), T_Equal(S.Has("OTHER"), 1), T_Equal(S.Definitions("Other").Length, 1)
		S.CreateLibrary("Lib"), T_Throws(() => S.Rename("Other", "Lib"))
		S.DeleteLibrary("Other"), T_Equal(S.Has("Other"), 0), T_Equal(S.Count(), 0), T_Throws(() => S.DeleteLibrary("Other"))
	}
}

Test_ChangedLibrariesAndFiles()
{
	T_With(Run)
	Run(S)
	{
		local Path := A_Temp "\hotstrings_sync_" DllCall("GetCurrentProcessId") ".csv"
		try
		{
			T_Write("‖a‖SI‖En‖1‖`n"), S.ImportCsv(Path, false, 1, "Lib"), S.MarkSynchronized("Lib", Path)
			T_Equal(S.Changed().Length, 0), T_Equal(S.IsFileChanged("Lib", Path), 0)
			S.Add("Lib", "", "b", "SI", "2"), T_Equal(S.Changed()[1], "Lib"), T_Equal(S.IsFileChanged("Lib", Path), 0, "the file is still the same")
			S.ExportCsv("Lib", Path), S.MarkSynchronized("Lib", Path), T_Equal(S.Changed().Length, 0), T_Equal(S.IsFileChanged("Lib", Path), 0)
			FileSetTime("20200101000000", Path), T_Equal(S.IsFileChanged("Lib", Path), 0, "only time is different")
			T_Write("‖a‖SI‖En‖changed outside‖`n"), T_Equal(S.IsFileChanged("Lib", Path), 1)
			S.IgnoreFile("Lib", Path), T_Equal(S.IsFileChanged("Lib", Path), 0, "ignored"), T_Equal(S.Changed()[1], "Lib", "database is newer now")
		}
		finally
			if (FileExist(Path))
				FileDelete(Path)
		T_Write(Text)
		{
			local F := FileOpen(Path, "w", "UTF-8")
			F.Write(Text), F.Close()
		}
	}
}

Test_EachChangeMarksTheLibrary()
{
	T_With(Run)
	Run(S)
	{
		local Id, Fn
		T_ImportText(S, "‖a‖SI‖En‖1‖`n"), S.CreateLibrary("B"), Id := S.Find("a")[1].Id
		for Fn in [() => S.Update(Id, "", "a", "SI", "2", "", true), () => S.SetEnabled(Id, false), () => S.SetPreamble("Lib", ";x`n"), () => S.Move(Id, "B"), () => S.Delete(Id)]
		{
			S.Db.Run("UPDATE library SET changed=0"), Fn()
			T_Equal(S.Changed().Length, A_Index = 4 ? 2 : 1, "step " A_Index)
		}
	}
}

Test_OldDatabaseIsUpgraded()
{
	local Path := T_TempDb(), D := T_SQLite(Path), S
	D.Run("CREATE TABLE library (id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE COLLATE NOCASE, preamble TEXT NOT NULL DEFAULT '', eol TEXT NOT NULL, final_eol INTEGER NOT NULL DEFAULT 1, layer INTEGER NOT NULL DEFAULT 1)")
	D.Run("CREATE TABLE definition (id INTEGER PRIMARY KEY, library_id INTEGER NOT NULL REFERENCES library(id) ON DELETE CASCADE, position INTEGER NOT NULL, options TEXT NOT NULL, triggerstring TEXT NOT NULL, trigger_key TEXT NOT NULL, function TEXT NOT NULL, enabled INTEGER NOT NULL, hotstring TEXT NOT NULL, comment TEXT NOT NULL, gap INTEGER NOT NULL DEFAULT 0)")
	D.Run("INSERT INTO library (name, eol) VALUES ('Lib', char(10))"), D.Run("PRAGMA user_version=1"), D.Close()
	try
		S := T_HotstringStore(Path), S.Add("Lib", "", "a", "SI", "1"), T_Equal(S.Changed()[1], "Lib"), S.Close()
	finally
		T_RemoveDb(Path)
}

Test_Backup()
{
	T_With(Run)
	Run(S)
	{
		local Path := T_TempDb(), Copy
		try
		{
			T_ImportText(S, "‖a‖SI‖En‖1‖`n"), S.Backup(Path), S.Add("Lib", "", "b", "SI", "2"), S.Backup(Path)	;the old backup is replaced
			Copy := T_HotstringStore(Path), T_Equal(Copy.Count(), 2), Copy.Close()
		}
		finally
			T_RemoveDb(Path)
	}
}

Test_LibrariesInSequences()
{
	local Path := T_TempDb(), S := T_HotstringStore(Path), Row, Text := ""
	S.CreateLibrary("One"), S.CreateLibrary("Two", , , , 2), T_Equal(S.Layer("One"), 1), T_Equal(S.Layer("Two"), 2)
	S.SetLayer("One", 3), S.Add("One", "*Z", "x/", "SI", "y"), T_Equal(S.Definitions("One")[1].Layer, 3)
	for Row in S.Layers()
		Text .= Row[1] Row[2] " "
	T_Equal(Text, "One3 Two2 "), S.Close(), T_RemoveDb(Path)
}
