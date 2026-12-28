/*
	Purpose:	Imports all libraries from the folder given as parameter, compares exported files byte by byte and measures time.
	Usage:	Test_RealLibraries.ahk <folder with .csv files>. The folder is only read.
*/
#Requires AutoHotkey v2.0
#Include TestCommon.ahk
#Include ..\lib\HotstringStore.ahk
#Include ..\lib\Pipeline.ahk

if (!A_Args.Length)
	T_Out("Folder with libraries is required"), ExitApp(2)
T_Main(A_Args[1])

T_Ms(Fn, Repeat := 1)
{
	local a := 0, b := 0, f := 0
	DllCall("QueryPerformanceFrequency", "Int64*", &f), DllCall("QueryPerformanceCounter", "Int64*", &a)
	loop Repeat
		Fn()
	DllCall("QueryPerformanceCounter", "Int64*", &b)
	return Round((b - a) * 1000 / f / Repeat, 3) " ms"
}

T_Main(Folder)
{
	local Path := T_TempDb(), S := T_HotstringStore(Path), Out := A_Temp "\hotstrings_test_export.csv", Same := 0, Bad := 0, Files := 0, R, M, D, Lib, Layer := T_Layer(), No := 0
	T_Out("import of all files: " T_Ms(ImportAll))
	ImportAll()
	{
		loop files Folder "\*.csv"
		{
			Files++
			R := S.ImportCsv(A_LoopFileFullPath, true)
			for M in R.Malformed
				T_Out("malformed: " A_LoopFileName " line " M.Line ": " M.Reason)
			if (R.Malformed.Length)
				continue
			S.ExportCsv(R.Name, Out)
			if (T_SameBytes(A_LoopFileFullPath, Out))
				Same++
			else
				Bad++, T_Out("DIFFERENT after export: " A_LoopFileName)
		}
	}
	T_Out("files: " Files ", identical after export: " Same ", different: " Bad ", definitions: " S.Count() ", duplicated triggerstrings: " S.Duplicates().Length)
	T_Out("add of one definition: " T_Ms(() => S.Add("AbbreviationsEnglish", "*Z", "zzbench" (++No) "/", "SI", "x"), 50))
	T_Out("add + export of AbbreviationsEnglish.csv: " T_Ms(() => (S.Add("AbbreviationsEnglish", "*Z", "zzbench" (++No) "/", "SI", "x"), S.ExportCsv("AbbreviationsEnglish", Out)), 5))
	T_Out("tips for prefix 'ap': " T_Ms(() => S.Tips("ap", 10), 200))
	T_Out("tips, nothing found: " T_Ms(() => S.Tips("qzx", 10), 200))
	T_Out("load into recognizer: " T_Ms(LoadAll))
	LoadAll()
	{
		for Lib in S.Libraries()
			for D in S.Definitions(Lib)
				if (D.Enabled)
					Layer.Add(D.Options, D.Trigger, D.Function, D.Hotstring)
	}
	T_Out("recognizer, one character: " T_Ms(() => Layer.Type(Chr(97 + Mod(A_Index, 26))), 1000))
	S.Close(), T_RemoveDb(Path)
	if (FileExist(Out))
		FileDelete(Out)
	ExitApp(Bad)
}

T_SameBytes(a, b)
{
	local x := FileRead(a, "RAW"), y := FileRead(b, "RAW")
	return x.Size = y.Size and DllCall("ntdll\RtlCompareMemory", "Ptr", x, "Ptr", y, "UPtr", x.Size, "UPtr") = x.Size
}
