# Opens .\syspulse.exe the way a user would, takes pictures of its real window, and closes it.
# Fails when no window appears or the program doesn't end cleanly.
param([string]$Out = 'screenshots', [string[]]$Keys = @())
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class Win {
  [StructLayout(LayoutKind.Sequential)] public struct Rect { public int L, T, R, B; }
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr w, out Rect r);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr w);
}
'@
[void][Win]::SetProcessDPIAware()
New-Item -ItemType Directory -Force $Out | Out-Null

$app = Start-Process (Resolve-Path '.\syspulse.exe') -PassThru
$end = (Get-Date).AddSeconds(30)
do { Start-Sleep -Milliseconds 250; $app.Refresh() } until ($app.HasExited -or $app.MainWindowHandle -ne 0 -or (Get-Date) -gt $end)
if ($app.HasExited) { throw "syspulse.exe ended with code $($app.ExitCode) before it had a window" }
if ($app.MainWindowHandle -eq 0) { $app.Kill(); throw 'no window after 30 seconds' }
Write-Host "window: '$($app.MainWindowTitle)'"
[void][Win]::SetForegroundWindow($app.MainWindowHandle)
Start-Sleep -Seconds 9

function Save-Picture([string]$name) {
    $r = New-Object Win+Rect
    [void][Win]::GetWindowRect($app.MainWindowHandle, [ref]$r)
    $bmp = New-Object System.Drawing.Bitmap ($r.R - $r.L), ($r.B - $r.T)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.CopyFromScreen($r.L, $r.T, 0, 0, $bmp.Size)
    $bmp.Save((Join-Path (Resolve-Path $Out) "$name.png"))
    $g.Dispose(); $bmp.Dispose()
    Write-Host "$name.png is $($r.R - $r.L) x $($r.B - $r.T)"
}
Save-Picture 'overview'
Write-Host ("memory {0:N0} MB, processor time {1:N1} s" -f ($app.WorkingSet64 / 1MB), $app.TotalProcessorTime.TotalSeconds)

[void]$app.CloseMainWindow()
if (-not $app.WaitForExit(10000)) { $app.Kill(); throw 'still running 10 seconds after its window was closed' }
Write-Host "exit code $($app.ExitCode)"
if ($app.ExitCode -ne 0) { throw 'it did not end cleanly' }
