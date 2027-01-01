;The first start: "Ask once, instead of three times, where to put the files at the first start." Each test is a first start, its messages are in T_Messages. Answer 1: default location
Count(Text, What) => (StrReplace(Text, What, , , &n := 0), n)
Step("one question", () => (Expect(Count(T_Messages, "`n2. "), 1, T_Messages), Expect(InStr(T_Messages, "AppData\HotstringsV2") > 0, 1, T_Messages)))
Step("one information at the end", () => (Expect(Count(T_Messages, "have been created in this folder"), 1, T_Messages), Expect(InStr(T_Messages, "Download public libraries") > 0, 1), Expect(InStr(T_Messages, "does not exist"), 0, T_Messages)))
Files(Folder)
{
	local Name
	for Name in ["Config.ini", "Hotstrings.db", "Libraries", "Languages\English.txt", "Log"]
		Expect(FileExist(Folder "\" Name) != "", 1, Name)
	Expect(v_ScriptDir, Folder), Expect(ini_HADConfig, Folder "\Config.ini"), Expect(ini_HADL, Folder "\Libraries"), Expect(Saved("Configuration", "HADL"), Folder "\Libraries")
}
Step("InputHookManager is switched on by default", () => Expect(Saved("Layers", "UseInputHookManager"), "1"))	;"The InputHookManager should be a default option, enabled in the default Config.ini delivered with Hotstrings." That it really works then: steps_layers.ahk
Step("all files are in one place", () => Files(A_ScriptDir "\AppData\HotstringsV2"))
Later(Name, Fn)	;something was deleted later: no question, it is created again in the same place
{
	FileExist(v_ScriptDir "\" Name) ~= "D" ? DirDelete(v_ScriptDir "\" Name, true) : FileDelete(v_ScriptDir "\" Name)
	Set("T_Messages", ""), Fn(), Expect(Count(T_Messages, "`n2. "), 0, T_Messages), Expect(FileExist(v_ScriptDir "\" Name) != "", 1, Name), Expect(FileExist(A_ScriptDir "\" Name), "", "not in the folder of the application")
}
Step("log folder was deleted", () => Later("Log", F_CheckCreateLogFolder))
Step("language file was deleted", () => Later("Languages\English.txt", () => F_CheckCreateLanguageTxt("English.txt")))
Step("unknown language", () => (Set("T_Messages", ""), F_CheckCreateLanguageTxt("Klingon.txt"), Expect(InStr(T_Messages, "Klingon.txt") > 0 and InStr(T_Messages, "English") > 0, 1, T_Messages), Expect(TransA["enable"], "enable")))
