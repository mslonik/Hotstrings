;Downloads from the Internet. Start: RunApp.ps1 -Steps steps_net.ahk
Step("version on the server", () => (F_GuiVersionUpdate(), F_VerUpdCheckServ(), Expect(RegExMatch(V1_GuiControlGet("", IdVerUpd4), "^\d+\.\d+\.\d+$") > 0, 1), V1_GuiControlGet("", IdVerUpd4)))
Step("published release can be downloaded", () => (File := A_ScriptDir "\release.zip", Expect(T_Updater.Download(T_Updater.ZipAddress(F_ServerVersion()), File), ""), Expect(T_Updater.Unpack(File, A_ScriptDir "\release"), ""), Expect(T_Updater.Check(A_ScriptDir "\release\Hotstrings-" F_ServerVersion() "\v2", F_ServerVersion()), "")))
Addresses()	;files on the server which are used by the application: they must not be moved without a change here
{
	local Pos := 1, M, n := 0, whr := ComObject("WinHttp.WinHttpRequest.5.1"), Text := ""
	loop files, A_ScriptDir "\src\*.ahk"
		Text .= FileRead(A_LoopFileFullPath, "UTF-8")
	while (Pos := RegExMatch(Text, "https://raw\.githubusercontent\.com/mslonik/Hotstrings/[^`"\s]+", &M, Pos))
		Pos += M.Len, n++, whr.Open("GET", M[0], false), whr.Send(), Expect(whr.Status, 200, M[0])
	return n " addresses"
}
Step("addresses on GitHub", Addresses)
DownloadAll()
{
	local n := 0, Before := o_Store.Libraries().Length, Files := F_PublicLibrariesFrom(F_WebText("https://api.github.com/repos/mslonik/Hotstrings-Libraries/contents")), Item
	Expect(Files.Length > 40, 1), F_DownloadPublicLibraries()
	for Item in Files
		n += FileExist(ini_HADL "\" Item.Name) != ""
	Expect(n, Files.Length, "files"), Expect(o_Store.Libraries().Length >= Files.Length, 1)
	loop files, ini_HADL "\*.part"
		throw Error("left: " A_LoopFileName)
	return Files.Length " files, libraries " Before " -> " o_Store.Libraries().Length ", definitions " a_Id.Length
}
Step("download public libraries", DownloadAll)
Step("download again: nothing new", () => (F_DownloadPublicLibraries()))
