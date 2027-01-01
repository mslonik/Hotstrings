# Runs all test files at the same time. Exit code: 0 = everything passed.
# Usage: .\RunAll.ps1 [-Libraries <folder with .csv files, only read>]
param([string]$Libraries = "$env:LOCALAPPDATA\Hotstrings\Libraries", [int]$TimeLimit = 60)

$Ahk = "$env:ProgramFiles\AutoHotkey\v2\AutoHotkey64.exe"
$Failed = 0
$Jobs = foreach ($File in Get-ChildItem "$PSScriptRoot\Test_*.ahk") {
	$Info = New-Object Diagnostics.ProcessStartInfo $Ahk, "/ErrorStdOut=utf-8 `"$PSScriptRoot\OnOwnDesktop.ahk`" $TimeLimit `"$($File.FullName)`" `"$Libraries`""
	$Info.UseShellExecute = $false
	$Info.RedirectStandardOutput = $true
	$Info.RedirectStandardError = $true
	$Info.StandardOutputEncoding = [Text.Encoding]::UTF8
	$Info.StandardErrorEncoding = [Text.Encoding]::UTF8
	$Process = [Diagnostics.Process]::Start($Info)
	[pscustomobject]@{ Name = $File.Name; Process = $Process; Out = $Process.StandardOutput.ReadToEndAsync(); Err = $Process.StandardError.ReadToEndAsync() }
}
$End = (Get-Date).AddSeconds($TimeLimit)
foreach ($Job in $Jobs) {
	$Left = [math]::Max(0, [int]($End - (Get-Date)).TotalMilliseconds)
	$InTime = $Job.Process.WaitForExit($Left)
	if (-not $InTime) { $Job.Process.Kill(); $Job.Process.WaitForExit() }
	"=== $($Job.Name)"
	$Job.Out.Result
	$Job.Err.Result
	if (-not $InTime) { "TIME LIMIT EXCEEDED"; $Failed++ }
	elseif ($Job.Process.ExitCode -ne 0) { "exit code $($Job.Process.ExitCode)"; $Failed++ }
}
if ($Failed) { "$Failed test file(s) FAILED" } else { "All test files passed" }
exit $Failed
