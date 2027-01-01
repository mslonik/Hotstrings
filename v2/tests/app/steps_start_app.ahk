;The first start: "Ask once, instead of three times, where to put the files at the first start." Each test is a first start, its messages are in T_Messages. Answer 2: folder of the application, e.g. on a pendrive
Count(Text, What) => (StrReplace(Text, What, , , &n := 0), n)
Step("one question", () => (Expect(Count(T_Messages, "`n2. "), 1, T_Messages), Expect(InStr(T_Messages, "2. ") > 0, 1, T_Messages)))
Step("one information at the end", () => (Expect(Count(T_Messages, "have been created in this folder"), 1, T_Messages), Expect(InStr(T_Messages, "Download public libraries") > 0, 1), Expect(InStr(T_Messages, "does not exist"), 0, T_Messages)))
Files(Folder)
{
	local Name
	for Name in ["Config.ini", "Hotstrings.db", "Libraries", "Languages\English.txt", "Log"]
		Expect(FileExist(Folder "\" Name) != "", 1, Name)
	Expect(v_ScriptDir, Folder), Expect(ini_HADConfig, Folder "\Config.ini"), Expect(ini_HADL, Folder "\Libraries"), Expect(Saved("Configuration", "HADL"), Folder "\Libraries")
}
Step("all files are in one place", () => Files(A_ScriptDir))
