;	Shared functions: create, save, load and play .wav data. No code is executed when this file is included.
;	Used by WAVgenerator (https://github.com/mslonik/WAVgenerator) and Hotstrings (https://github.com/mslonik/Hotstrings). Hotstrings contains a copy: change only the file in WAVgenerator.
;	Based on work of jeeswg: https://www.autohotkey.com/boards/viewtopic.php?f=6&t=34584&hilit=WAV
;	Only mono (1 channel) is supported, 8 or 16 bits per sample.

#Requires AutoHotkey v2.0

;==================================================
;Returns Buffer with 58 bytes of header + space for samples.
F_WavCreate(vDuration, vSamplesPerSec := 22050, vBitsPerSample := 16)	;vDuration in [ms]
{
	if (vDuration <= 0 or vSamplesPerSec <= 0)
		throw ValueError("Duration and sampling rate must be greater than 0.")
	if !(vBitsPerSample = 8 or vBitsPerSample = 16)
		throw ValueError("Only 8 or 16 bits per sample are supported.", , vBitsPerSample)
	vBytesPerSample	:= vBitsPerSample // 8
	vSamples			:= Round(vSamplesPerSec * vDuration / 1000)	;always a whole number of samples
	vSizeData			:= vSamples * vBytesPerSample
	vSizeAll			:= 58 + vSizeData + Mod(vSizeData, 2)		;RIFF chunks are padded to even size
	oWav				:= Buffer(vSizeAll, 0)

	StrPut("RIFF", oWav.Ptr, 4, "CP0")				;chunkID
	NumPut("UInt", vSizeAll - 8, oWav, 4)			;chunkSize
	StrPut("WAVE", oWav.Ptr + 8, 4, "CP0")			;format
	StrPut("fmt ", oWav.Ptr + 12, 4, "CP0")			;chunkID; WAVEFORMATEX structure
	NumPut("UInt", 18								;chunkSize
		, "UShort", 1								;wFormatTag; WAVE_FORMAT_PCM
		, "UShort", 1								;nChannels
		, "UInt", vSamplesPerSec					;nSamplesPerSec
		, "UInt", vSamplesPerSec * vBytesPerSample	;nAvgBytesPerSec
		, "UShort", vBytesPerSample					;nBlockAlign
		, "UShort", vBitsPerSample					;wBitsPerSample
		, "UShort", 0, oWav, 16)					;cbSize
	StrPut("fact", oWav.Ptr + 38, 4, "CP0")			;chunkID
	NumPut("UInt", 4, "UInt", vSamples, oWav, 42)	;chunkSize, number of samples per channel
	StrPut("data", oWav.Ptr + 50, 4, "CP0")			;chunkID
	NumPut("UInt", vSizeData, oWav, 54)				;chunkSize
	return oWav
}

;==================================================
;Writes one tone into oWav prepared by F_WavCreate. By default the tone fills all the samples.
;vType: "sin", "tri" (triangle) or "sqr" (square).
;vVolume: from 0 to 1. Default 0.5 is exactly the volume of the command SoundBeep.
;Each sample is calculated from the exact frequency; period is not rounded to a whole number of samples, so the pitch is right.
F_WavTone(oWav, vFreq, vType := "sin", vStartMs := 0, vLengthMs := 0, vVolume := 0.5)
{
	vSamplesPerSec	:= NumGet(oWav, 24, "UInt")
	vBits			:= NumGet(oWav, 34, "UShort")
	vSamples		:= NumGet(oWav, 46, "UInt")
	if !(vType = "sin" or vType = "tri" or vType = "sqr")
		throw ValueError("Unknown type of wave.", , vType)
	if (vFreq * 2 >= vSamplesPerSec)
		throw ValueError("Sampling rate must be more than 2 times higher than the frequency.", , vFreq)
	if (vVolume < 0 or vVolume > 1)
		throw ValueError("Volume must be from 0 to 1.", , vVolume)
	vFirst		:= Round(vSamplesPerSec * vStartMs / 1000)
	vCount		:= vLengthMs ? Round(vSamplesPerSec * vLengthMs / 1000) : vSamples - vFirst
	vCount		:= Max(0, Min(vCount, vSamples - vFirst))
	vFade		:= Min(vSamplesPerSec // 200, vCount)		;the last 5 ms fade out, otherwise a click is heard at the end
	vStep		:= vFreq / vSamplesPerSec				;part of period per sample
	Loop vCount
	{
		vPhase	:= Mod((A_Index - 1) * vStep, 1)
		if (vType = "tri")
			vValue := 1 - 4 * Abs(vPhase - 0.5)			;-1 .. 1 .. -1
		else if (vType = "sqr")
			vValue := vPhase < 0.5 ? 1 : -1
		else
			vValue := Sin(vPhase * 6.283185307179586)
		vValue *= vVolume
		vLeft := vCount - A_Index
		if (vLeft < vFade)
			vValue *= vLeft / vFade
		if (vBits = 8)
			NumPut("UChar", Round(128 + vValue * 127), oWav, 57 + vFirst + A_Index)
		else
			NumPut("Short", Round(vValue * 32767), oWav, 56 + 2 * (vFirst + A_Index))
	}
}

;==================================================
;Existing file is overwritten. Throws OSError if the file cannot be written.
F_WavSave(oWav, vPath)
{
	oFile := FileOpen(vPath, "w", "CP0")		;CP0: never add BOM before "RIFF"
	oFile.RawWrite(oWav)
	oFile.Close()
}

;==================================================
;Loads .wav file of any origin to memory, so it can be played by F_WavPlay. Returns "" if there is no such file or it is damaged.
F_WavLoad(vPath)
{
	try
		oWav := FileRead(vPath, "RAW")
	catch
		return ""
	if (oWav.Size < 44) or (StrGet(oWav.Ptr, 4, "CP0") != "RIFF") or (StrGet(oWav.Ptr + 8, 4, "CP0") != "WAVE") or (NumGet(oWav, 4, "UInt") + 8 > oWav.Size)
		return ""
	return oWav
}

;==================================================
;Plays from memory. If vWait is false, returns at once; the next call stops the previous sound.
;vSystem: true = volume is set by the slider "System sounds" of Windows, as for SoundBeep; false = by the slider of the script.
F_WavPlay(oWav, vWait := false, vSystem := false)
{
	static oPlaying := ""		;keeps the data in memory as long as it is played
	DllCall("winmm\PlaySoundW", "Ptr", oWav, "Ptr", 0, "UInt", (vWait ? 0x6 : 0x7) | (vSystem ? 0x200000 : 0))	;SND_MEMORY | SND_NODEFAULT (| SND_ASYNC) (| SND_SYSTEM)
	oPlaying := oWav
}

;==================================================
F_WavFileName(vPrefix, vFreq, vDuration)
{
	return vPrefix . "_" . vFreq . "_Hz_" . vDuration . "_ms.wav"
}

;==================================================
;Frequencies above 10 kHz need higher sampling rate; otherwise a different, lower tone would be heard.
;Triangle and square contain harmonics, so they sound better with higher sampling rate as well.
F_SamplesPerSec(vFreq, vType := "sin")
{
	return (vFreq > 10000 or vType != "sin") ? 44100 : 22050
}

;==================================================
;Returns frequency typed by user, or "" if it is not a number from 20 to 20000. Decimal comma is accepted.
F_ParseFreq(vText)
{
	vText := StrReplace(Trim(vText), ",", ".")
	if !RegExMatch(vText, "^\d+(\.\d+)?$")
		return ""
	return (vText >= 20 and vText <= 20000) ? vText : ""
}

;==================================================
;Returns array of numbers for a list, e.g. (1, 100, 10, "{:.1f}") -> 0.1, 0.2, ... 10.0
F_Range(vFrom, vTo, vDivider := 1, vFormat := "{}")
{
	oRange := []
	Loop vTo - vFrom + 1
		oRange.Push(Format(vFormat, vDivider = 1 ? vFrom + A_Index - 1 : (vFrom + A_Index - 1) / vDivider))
	return oRange
}
