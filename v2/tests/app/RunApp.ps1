# Functional test of the whole application in an isolated copy. Needs Python 3. Exit code: 0 = no errors.
# Usage: .\RunApp.ps1 [-Steps steps_full.ahk | steps_pictures.ahk] [-Libraries <folder, only read>]
param([string]$Steps = 'steps_full.ahk', [string]$Libraries = "$env:LOCALAPPDATA\Hotstrings\Libraries", [int]$TimeLimit = 50)

$Out = "$env:TEMP\hotstrings_apptest_$PID"
python -I "$PSScriptRoot\build_test.py" (Resolve-Path "$PSScriptRoot\..\..").Path $Libraries $Out "$PSScriptRoot\$Steps"
if ($LASTEXITCODE) { exit 2 }
$Info = New-Object Diagnostics.ProcessStartInfo "$env:ProgramFiles\AutoHotkey\v2\AutoHotkey64.exe", "/ErrorStdOut=utf-8 `"$PSScriptRoot\..\OnOwnDesktop.ahk`" $TimeLimit `"$Out\HotstringsV2.ahk`"$(if ($Steps -like '*silent*') { ' l' })"
$Info.UseShellExecute = $false
$Info.RedirectStandardOutput = $true
$Info.RedirectStandardError = $true
$Info.StandardOutputEncoding = [Text.Encoding]::UTF8
$Info.StandardErrorEncoding = [Text.Encoding]::UTF8
$Process = [Diagnostics.Process]::Start($Info)
$Text = $Process.StandardOutput.ReadToEndAsync(); $Errors = $Process.StandardError.ReadToEndAsync()
$InTime = $Process.WaitForExit($TimeLimit * 1000 + 5000) -and $Process.ExitCode -ne 3
if (-not $Process.HasExited) { $Process.Kill(); $Process.WaitForExit() }
($Text.Result + $Errors.Result) -split "`r?`n" | Where-Object { $_ -match '^(ok|FAIL|EVENT|STEPS|\w+ \d+x\d+)|==>' }
if ($Steps -like '*pictures*') { "Pictures: $Out" } else { Remove-Item $Out -Recurse -Force }
if (-not $InTime) { 'TIME LIMIT EXCEEDED'; exit 3 }
exit $Process.ExitCode
