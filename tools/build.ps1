# Fetches the pinned Blood UI packages when missing, then builds .\syspulse.exe.
# Options go to `blood build`. Works in PowerShell 7 and Windows PowerShell 5.1.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

if (-not (Get-Command blood -ErrorAction SilentlyContinue)) {
    throw "Blood 0.0.23 isn't on PATH; see docs/install.md"
}
& (Join-Path $PSScriptRoot 'fetch-blood-ui.ps1')

& blood build --release @args syspulse.app.main -o syspulse.exe
if ($LASTEXITCODE -ne 0) { throw "blood build failed with exit code $LASTEXITCODE" }
