;	List of 88 piano keys: key no. left-to-right, note name, frequency in [Hz].
;	Source: https://en.wikipedia.org/wiki/Piano_key_frequencies. The same data is in 20240202_Piano.csv.
;	Used also by Hotstrings (https://github.com/mslonik/Hotstrings), which contains a copy: change only the file in WAVgenerator.
;	Please remember to save this file as UTF-8.

#Requires AutoHotkey v2.0

;==================================================
;Returns array of all the keys, e.g. "61 A5 880.0000"
F_PianoNotes()
{
	vList := "
	( LTrim Join|
		1 A0 27.50000
		2 A♯0/B♭0 29.13524
		3 B0 30.86771
		4 C1 Pedal C 32.70320
		5 C♯1/D♭1 34.64783
		6 D1 36.70810
		7 D♯1/E♭1 38.89087
		8 E1 41.20344
		9 F1 43.65353
		10 F♯1/G♭1 46.24930
		11 G1 48.99943
		12 G♯1/A♭1 51.91309
		13 A1 55.00000
		14 A♯1/B♭1 58.27047
		15 B1 61.73541
		16 C2 Deep C 65.40639
		17 C♯2/D♭2 69.29566
		18 D2 73.41619
		19 D♯2/E♭2 77.78175
		20 E2 82.40689
		21 F2 87.30706
		22 F♯2/G♭2 92.49861
		23 G2 97.99886
		24 G♯2/A♭2 103.8262
		25 A2 110.0000
		26 A♯2/B♭2 116.5409
		27 B2 123.4708
		28 C3 130.8128
		29 C♯3/D♭3 138.5913
		30 D3 146.8324
		31 D♯3/E♭3 155.5635
		32 E3 164.8138
		33 F3 174.6141
		34 F♯3/G♭3 184.9972
		35 G3 195.9977
		36 G♯3/A♭3 207.6523
		37 A3 220.0000
		38 A♯3/B♭3 233.0819
		39 B3 246.9417
		40 C4 Middle C 261.6256
		41 C♯4/D♭4 277.1826
		42 D4 293.6648
		43 D♯4/E♭4 311.1270
		44 E4 329.6276
		45 F4 349.2282
		46 F♯4/G♭4 369.9944
		47 G4 391.9954
		48 G♯4/A♭4 415.3047
		49 A4 A440 440.0000
		50 A♯4/B♭4 466.1638
		51 B4 493.8833
		52 C5 Tenor C 523.2511
		53 C♯5/D♭5 554.3653
		54 D5 587.3295
		55 D♯5/E♭5 622.2540
		56 E5 659.2551
		57 F5 698.4565
		58 F♯5/G♭5 739.9888
		59 G5 783.9909
		60 G♯5/A♭5 830.6094
		61 A5 880.0000
		62 A♯5/B♭5 932.3275
		63 B5 987.7666
		64 C6 Soprano C (High C) 1046.502
		65 C♯6/D♭6 1108.731
		66 D6 1174.659
		67 D♯6/E♭6 1244.508
		68 E6 1318.510
		69 F6 1396.913
		70 F♯6/G♭6 1479.978
		71 G6 1567.982
		72 G♯6/A♭6 1661.219
		73 A6 1760.000
		74 A♯6/B♭6 1864.655
		75 B6 1975.533
		76 C7 Double high C 2093.005
		77 C♯7/D♭7 2217.461
		78 D7 2349.318
		79 D♯7/E♭7 2489.016
		80 E7 2637.020
		81 F7 2793.826
		82 F♯7/G♭7 2959.955
		83 G7 3135.963
		84 G♯7/A♭7 3322.438
		85 A7 3520.000
		86 A♯7/B♭7 3729.310
		87 B7 3951.066
		88 C8 Eighth octave 4186.009
	)"
	return StrSplit(vList, "|")
}

;==================================================
;Returns array of objects used to draw the keyboard:
;	Name:	key no. and note code, e.g. "61 A5"
;	Black:	true for black keys
;	Whites:	number of white keys to the left of this key
F_PianoKeys()
{
	oKeys := [], vWhites := 0
	for vNote in F_PianoNotes()
	{
		RegExMatch(vNote, "^\d+ \S+", &oMatch)
		vBlack := InStr(vNote, Chr(0x266F)) > 0		;sharp sign
		oKeys.Push({Name: oMatch[0], Black: vBlack, Whites: vWhites})
		if !vBlack
			vWhites++
	}
	return oKeys
}

;==================================================
;e.g. "61 A5 880.0000" -> "61_A5_880_0000_Hz_1000_ms.wav"
;"/" is not allowed in file names: "62 A♯5/B♭5 932.3275" -> "62_A♯5-B♭5_932_3275_Hz_1000_ms.wav"
F_NoteFileName(vNote, vDuration, vWave := "sine")
{
	RegExMatch(vNote, "^(\d+) (\S+)", &oMatch)
	return oMatch[1] . "_" . StrReplace(oMatch[2], "/", "-") . "_" . F_FreqFileName(F_NoteFreq(vNote), vDuration, vWave)
}

;==================================================
;Waves other than sine are added at the end, so files of different waves do not overwrite each other: "440_5_Hz_1000_ms_square.wav"
;Name for a frequency which does not belong to any key, e.g. "440.5" -> "440_5_Hz_1000_ms.wav"
F_FreqFileName(vFreq, vDuration, vWave := "sine")
{
	return StrReplace(vFreq, ".", "_") . "_Hz_" . vDuration . "_ms" . (vWave = "sine" ? "" : "_" . vWave) . ".wav"
}

;==================================================
;Returns piano key no. for exactly the same frequency, e.g. 880 -> 61, or 0 if there is no such key
F_KeyByFreq(vFreq)
{
	if IsNumber(vFreq)
		for vIndex, vNote in F_PianoNotes()
			if (Number(F_NoteFreq(vNote)) = Number(vFreq))		;as numbers, because texts "880" and "880.0000" are different
				return vIndex
	return 0
}

;==================================================
;Returns piano key no. which is the nearest one for the ear, e.g. 400 Hz -> 47 (G4, 392 Hz), or 0 if vFreq is not a frequency
F_KeyNearest(vFreq)
{
	if !IsNumber(vFreq) or (vFreq <= 0)
		return 0
	return Max(1, Min(88, Round(49 + 12 * Log(vFreq / 440) / Log(2))))		;key 49 = A4 = 440 Hz, 12 keys = 1 octave = twice the frequency
}

;==================================================
;e.g. "61 A5 880.0000" -> "880.0000"
F_NoteFreq(vNote)
{
	return SubStr(vNote, InStr(vNote, " ", , -1) + 1)
}
