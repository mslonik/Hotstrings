/*
	Purpose:	Automatic update of the application: downloads the last release from GitHub, checks it and replaces files of the program. Used by the window Version / Update.
	Safety:	Only files of the program are replaced. Settings, libraries, database, languages, log and sounds are never touched, also if the new version contained files with such names.
			The new version is checked before anything is replaced: number of the version, and AutoHotkey itself checks the whole code (/validate).
			The old files are moved to the folder "Previous version". If anything goes wrong in the middle, they are moved back.
	Notes:	Nothing is displayed here, each function returns "" or a description of the problem. Save this file as UTF-8 with BOM.
*/
#Requires AutoHotkey v2.0

class T_Updater
{
	static Repository := "mslonik/Hotstrings", Main := "HotstringsV2.ahk", Old := "Previous version", TimeLimit := 60	;s, for the check of the code
	static Personal := "i)^(Config\.ini|Libraries|Languages|Log|Sounds|Previous version|Application hotstrings and hotkeys\.txt|.*\.db.*|.*\.exe)$"

	static LatestAddress => "https://api.github.com/repos/" this.Repository "/releases/latest"
	static ZipAddress(Version) => "https://github.com/" this.Repository "/archive/refs/tags/v" Version ".zip"

	static Latest(Text)	;Text: answer of GitHub about the last release. Returns e.g. "4.1.1", "" if it is not available
	{
		local M := ""
		return RegExMatch(Text, '"tag_name"\s*:\s*"v?(\d+\.\d+\.\d+)"', &M) ? M[1] : ""
	}

	static IsGit(Dir)	;a copy made with git has to be updated with git, otherwise changes would be mixed
	{
		while (Dir != "")
		{
			if (FileExist(Dir "\.git"))
				return true
			Dir := InStr(Dir, "\") ? RegExReplace(Dir, "\\[^\\]*$") : ""
		}
		return false
	}

	static Update(Version, Target, MainName)	;Target: folder v2 of the installed application, MainName: name of the running script
	{
		local Temp := A_Temp "\HotstringsUpdate_" ProcessExist() "_" A_TickCount, Problem := "", New := ""
		try
		{
			DirCreate(Temp)
			if (Problem := this.Download(this.ZipAddress(Version), Temp "\new.zip"))
				return Problem
			if (Problem := this.Unpack(Temp "\new.zip", Temp "\new"))
				return Problem
			loop files, Temp "\new\*", "D"	;Hotstrings-4.1.1
				if (FileExist(A_LoopFilePath "\v2\" this.Main))
					New := A_LoopFilePath "\v2"
			if (New = "")
				return "The downloaded file is damaged."
			if (Problem := this.Check(New, Version))
				return Problem
			return this.Replace(New, Target, MainName)
		}
		catch as UpdateError
			return UpdateError.Message " " UpdateError.Extra
		finally
			try DirDelete(Temp, true)
	}

	static Download(Address, File)
	{
		try
			Download(Address, File)
		catch as DownloadError
			return "The file could not be downloaded: " Address " " DownloadError.Message
		return FileExist(File) and FileGetSize(File) > 1000 ? "" : "The file could not be downloaded: " Address
	}

	static Unpack(Zip, Dir)
	{
		local Code := 1
		DirCreate(Dir)
		if (FileExist(A_WinDir "\System32\tar.exe"))	;Windows 10, version 1803 or later
			Code := RunWait('"' A_WinDir '\System32\tar.exe" -xf "' Zip '" -C "' Dir '"', , "Hide")
		else
			Code := RunWait('powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -LiteralPath ' "'" StrReplace(Zip, "'", "''") "' -DestinationPath '" StrReplace(Dir, "'", "''") "'" ' -Force"', , "Hide")
		return Code ? "The downloaded file is damaged." : ""
	}

	static Check(New, Version)
	{
		local M := "", Log := New "\..\check.txt", Pid := 0, Text := ""
		if (!RegExMatch(FileRead(New "\" this.Main, "UTF-8"), 'AppVersion\s*:=\s*"([\d.]+)"', &M) or M[1] != Version)
			return "The downloaded file contains another version: " (M ? M[1] : "?")
		Run(A_ComSpec ' /c ""' A_AhkPath '" /ErrorStdOut=utf-8 /validate "' New "\" this.Main '" > "' Log '" 2>&1"', New, "Hide", &Pid)
		if (ProcessWaitClose(Pid, this.TimeLimit))
		{
			RunWait(A_ComSpec " /c taskkill /F /T /PID " Pid, , "Hide")
			return "The new version could not be checked."
		}
		Text := Trim(FileRead(Log, "UTF-8"), " `t`r`n")
		return Text = "" ? "" : "The new version does not work with this version of AutoHotkey (" A_AhkVersion "):`n" SubStr(Text, 1, 500)
	}

	static Replace(New, Target, MainName)
	{
		local Backup := Target "\" this.Old, Names := [], Name := "", Own := "", Done := [], Item := ""
		loop files, New "\*", "FD"
			if (!RegExMatch(A_LoopFileName, this.Personal))
				Names.Push(A_LoopFileName)
		try
		{
			if (DirExist(Backup))
				DirDelete(Backup, true)
			DirCreate(Backup)
			for Name in Names
			{
				Own := Name = this.Main ? MainName : Name, Item := {Name: Own, IsNew: !FileExist(Target "\" Own), IsMoved: false}, Done.Push(Item)
				if (!Item.IsNew)
					this.Move(Target "\" Own, Backup "\" Own), Item.IsMoved := true
				if (DirExist(New "\" Name))
					DirCopy(New "\" Name, Target "\" Own)
				else
					FileCopy(New "\" Name, Target "\" Own)
			}
		}
		catch as ReplaceError
		{
			while (Done.Length)	;everything back
			{
				Item := Done.Pop()
				if (Item.IsNew or Item.IsMoved)	;otherwise the old one is still in its place
					this.Delete(Target "\" Item.Name)
				if (Item.IsMoved)
					try this.Move(Backup "\" Item.Name, Target "\" Item.Name)
			}
			try DirDelete(Backup, true)
			return "The files could not be replaced, so the present version stays: " ReplaceError.Message " " ReplaceError.Extra
		}
		return ""
	}

	static Move(From, To) => DirExist(From) ? DirMove(From, To, "R") : FileMove(From, To)

	static Delete(Path)
	{
		try DirExist(Path) ? DirDelete(Path, true) : FileDelete(Path)
	}
}
