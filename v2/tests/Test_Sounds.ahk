#Requires AutoHotkey v2.0
#Include TestCommon.ahk
#Include ..\lib\WAVlib.ahk
#Include ..\lib\PianoNotes.ahk
#Include ..\lib\Sounds.ahk
/*
	Purpose:	Sounds of events. Nothing is played: only the last step, F_WavPlay, is not tested here (see WAVgenerator).
	Notes:	Repository WAVgenerator is expected next to the repository Hotstrings. If it is not there, the copies are not compared.
*/
global T_Folder := A_Temp "\hotstrings_test_sounds_" ProcessExist()
T_RunAll()

T_New() => (DirExist(T_Folder) ? DirDelete(T_Folder, true) : 0, T_Sounds(T_Folder))

T_Pitch(Wav)	;number of periods in 1 s: the sign changes twice in each period
{
	local n := NumGet(Wav, 46, "UInt"), Changes := 0, Last := 0, v
	loop n
		if (v := NumGet(Wav, 56 + 2 * A_Index, "Short"))
			Changes += Last and (v > 0) != (Last > 0), Last := v
	return Changes * NumGet(Wav, 24, "UInt") / n / 2
}

T_Files()
{
	local Text := ""
	loop files, T_Folder "\*.*"
		Text .= A_LoopFileName " "
	return Text
}

Test_ListOfNotes()
{
	local L := StrSplit(T_Sounds.List(), "|")
	T_Equal(L.Length, 88), T_Equal(L[1], "1 A0 27.50000"), T_Equal(L[47], "47 G4 391.9954"), T_Equal(InStr(L[88], "88 C8"), 1), T_Equal(T_Sounds.Frequency(49), "440.0000")
}

Test_ToneIsRight()
{
	local S := T_New(), W := S.Tone("391.9954", 1000)
	T_Equal(Abs(T_Pitch(W) - 392) < 2, 1, T_Pitch(W)), T_Equal(NumGet(W, 46, "UInt"), 22050, "1 s"), T_Equal(NumGet(S.Tone("880.0000", 50), 46, "UInt"), 1103, "50 ms")
}

Test_SettingIsSavedAsFile()
{
	local S := T_New(), W := S.Tone("391.9954", 250, true), Next
	T_Equal(T_Files(), "47_G4_391_9954_Hz_250_ms.wav "), Next := T_Sounds(T_Folder).Tone("391.9954", 250)
	T_Equal(Next.Size, W.Size), T_Equal(DllCall("msvcrt\memcmp", "Ptr", W, "Ptr", Next, "Ptr", W.Size, "Cdecl Int"), 0, "the same sound after the next start")
}

Test_TrialIsNotSaved()	;going through the list must not leave dozens of files
{
	local S := T_New()
	S.Tone("440.0000", 250), S.Tone("880.0000", 300), T_Equal(DirExist(T_Folder), ""), S.Tone("440.0000", 250, true), T_Equal(T_Files(), "49_A4_440_0000_Hz_250_ms.wav ", "chosen after a trial")
}

Test_SoundStaysInMemory()
{
	local S := T_New(), W := S.Tone("440.0000", 250, true)
	DirDelete(T_Folder, true), T_Equal(ObjPtr(S.Tone("440.0000", 250)), ObjPtr(W)), S.Tone("440.0000", 250, true), T_Equal(T_Files() != "", 1, "a deleted file is created again")
}

Test_OwnFileIsUsed()	;any .wav file under the same name
{
	local S := T_New(), W := F_WavCreate(700), File := S.File(47, 250)
	DirCreate(T_Folder), F_WavTone(W, 1000), F_WavSave(W, File), T_Equal(NumGet(S.Tone("391.9954", 250, true), 46, "UInt"), NumGet(W, 46, "UInt")), T_Equal(FileGetSize(File), W.Size, "it is not overwritten")
}

Test_DamagedFile()
{
	local S := T_New(), File := S.File(47, 250)
	DirCreate(T_Folder), FileAppend("nothing", File), T_Equal(NumGet(S.Tone("391.9954", 250), 46, "UInt"), 5513, "the sound is calculated")
}

Test_OldAndWrongSettings()	;up to version 4.1.0 any frequency was possible
{
	local S := T_New()
	S.Tone(400, 250, true), S.Tone("wrong", "", true), T_Equal(T_Files(), "47_G4_391_9954_Hz_250_ms.wav 49_A4_440_0000_Hz_250_ms.wav ")
}

Test_FolderCannotBeCreated()
{
	local S := T_Sounds("Z:\no such disk\Sounds")
	T_Equal(S.Tone("440.0000", 100, true).Size > 1000, 1, "it can be played")
}

Test_SpeedOfPreparedSound()	;it is used when somebody is typing
{
	local S := T_New(), t := A_TickCount
	S.Tone("391.9954", 2000), t := A_TickCount
	loop 1000
		S.Tone("391.9954", 2000)
	T_Equal(A_TickCount - t < 200, 1, A_TickCount - t " ms for 1000 sounds")
}

Test_CopiesAreTheSameAsInTheRepository()
{
	local Name, Repository := A_ScriptDir "\..\..\..\WAVgenerator\Lib\"
	T_New()
	if (!DirExist(Repository))
		return T_Out("      repository WAVgenerator not found, not compared")
	for Name in ["WAVlib.ahk", "PianoNotes.ahk"]
		T_Equal(StrReplace(FileRead(A_ScriptDir "\..\lib\" Name, "UTF-8"), "`r") == StrReplace(FileRead(Repository Name, "UTF-8"), "`r"), 1, Name)
}
