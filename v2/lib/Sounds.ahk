/*
	Purpose:	Sounds of events. They are played in the background, so nobody waits until a sound ends.
	Notes:	A sound is one of 88 piano notes with chosen duration. It is calculated only once, saved as a .wav file (the name is the same as in WAVgenerator), and later loaded from it:
			creating takes 11 ms (250 ms of sound) to 74 ms (2 s), loading 0.07 ms. When the application is running, sounds are kept in memory.
			A file may be replaced with any other .wav file under the same name.
			Files WAVlib.ahk and PianoNotes.ahk are copies from https://github.com/mslonik/WAVgenerator, see Test_Sounds.ahk.
*/
#Requires AutoHotkey v2.0

class T_Sounds
{
	__New(Folder)
	{
		this.Folder := Folder, this.Tones := Map()	;"frequency|duration" -> content of .wav file
	}

	static Frequency(Key) => F_NoteFreq(F_PianoNotes()[Key])	;number of the piano key, from left to right -> frequency [Hz], e.g. 47 -> 391.9954

	static List()	;for DropDownList: "1 A0 27.50000|2 ..."
	{
		local Note, Text := ""
		for Note in F_PianoNotes()
			Text .= Note "|"
		return RTrim(Text, "|")
	}

	File(Key, Duration) => this.Folder "\" F_NoteFileName(F_PianoNotes()[Key], Duration)

	Tone(Frequency, Duration, IsSaved := false)	;IsSaved: it is a setting and not only a trial, so the file should be ready for the next start
	{
		local Name := Frequency "|" Duration, Key, Path := "", Wav := this.Tones.Has(Name) ? this.Tones[Name] : ""
		if (Wav and !IsSaved)
			return Wav
		Key := F_KeyNearest(Frequency), Key := Key ? Key : 49, Duration := IsNumber(Duration) and Duration > 0 ? Round(Duration) : 250, Path := this.File(Key, Duration)
		if (!Wav)
			Wav := F_WavLoad(Path)
		if (!Wav)
			Frequency := T_Sounds.Frequency(Key), Wav := F_WavCreate(Duration, F_SamplesPerSec(Frequency)), F_WavTone(Wav, Frequency)
		if (IsSaved and !FileExist(Path))
			try	;without the file it only has to be calculated again after the next start
				DirCreate(this.Folder), F_WavSave(Wav, Path)
		return this.Tones[Name] := Wav
	}

	Play(Frequency, Duration) => F_WavPlay(this.Tone(Frequency, Duration), false, true)	;a new sound replaces the previous one
}
