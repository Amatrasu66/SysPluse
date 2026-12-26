# Uses .\syspulse.exe the way a person would, through Windows' accessibility interface: opens every
# page, sends a test notification, ends a program it started itself, and closes the window. Takes a
# picture of each step. Fails when a step doesn't do what it should.
param([string]$Out = 'screenshots')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class Win {
  [StructLayout(LayoutKind.Sequential)] public struct Rect { public int L, T, R, B; }
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr w, out Rect r);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr w);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint flags, int x, int y, uint data, UIntPtr extra);
}
'@
[void][Win]::SetProcessDPIAware()
New-Item -ItemType Directory -Force $Out | Out-Null
$settings = Join-Path $env:APPDATA 'SysPulse\settings'
if (Test-Path $settings) { throw "$settings exists; this would change it" }

$app = Start-Process (Resolve-Path '.\syspulse.exe') -PassThru
$victim = $null
try {
    $end = (Get-Date).AddSeconds(30)
    do { Start-Sleep -Milliseconds 250; $app.Refresh() } until ($app.HasExited -or $app.MainWindowHandle -ne 0 -or (Get-Date) -gt $end)
    if ($app.HasExited) { throw "syspulse.exe ended with code $($app.ExitCode) before it had a window" }
    if ($app.MainWindowHandle -eq 0) { throw 'no window after 30 seconds' }
    [void][Win]::SetForegroundWindow($app.MainWindowHandle)
    $window = [Windows.Automation.AutomationElement]::FromHandle($app.MainWindowHandle)

    function Get-Shown { $window.FindAll('Descendants', [Windows.Automation.Condition]::TrueCondition) }
    function Find-Shown([string]$like, [int]$seconds = 8) {
        $end = (Get-Date).AddSeconds($seconds)
        do {
            foreach ($e in Get-Shown) { try { if ($e.Current.Name -like $like) { return $e } } catch {} }
            Start-Sleep -Milliseconds 200
        } while ((Get-Date) -lt $end)
        Write-Host "on screen: $((Get-Shown | ForEach-Object { $_.Current.Name } | Select-Object -Unique) -join ' | ')"
        throw "nothing on screen is called '$like'"
    }
    function Invoke-Shown([string]$like) {
        $b = (Find-Shown $like).Current.BoundingRectangle
        [void][Win]::SetCursorPos([int]($b.X + $b.Width / 2), [int]($b.Y + $b.Height / 2))
        Start-Sleep -Milliseconds 80
        [Win]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero)
        Start-Sleep -Milliseconds 60
        [Win]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero)
        Start-Sleep -Milliseconds 400
    }
    function Save-Picture([string]$name) {
        $r = New-Object Win+Rect
        [void][Win]::GetWindowRect($app.MainWindowHandle, [ref]$r)
        $bmp = New-Object System.Drawing.Bitmap ($r.R - $r.L), ($r.B - $r.T)
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.CopyFromScreen($r.L, $r.T, 0, 0, $bmp.Size)
        $bmp.Save((Join-Path (Resolve-Path $Out) "$name.png"))
        $g.Dispose(); $bmp.Dispose()
    }

    Start-Sleep -Seconds 9
    Save-Picture 'overview'
    foreach ($page in 'CPU', 'Memory', 'Storage', 'Network', 'Sensors', 'Settings') {
        Invoke-Shown $page
        Save-Picture $page.ToLower()
    }
    Invoke-Shown 'Light'
    Invoke-Shown 'Overview'
    Save-Picture 'light'
    Invoke-Shown 'Settings'
    Invoke-Shown 'Dark'

    Invoke-Shown 'Alerts'
    Invoke-Shown 'Send a test'
    [void](Find-Shown 'The last notification was delivered*')
    Save-Picture 'alerts'
    Write-Host 'notification: delivered'

    $victim = Start-Process charmap.exe -PassThru
    Start-Sleep -Seconds 2
    [void][Win]::SetForegroundWindow($app.MainWindowHandle)
    Invoke-Shown 'Processes'
    [System.Windows.Forms.SendKeys]::SendWait('^f')
    [System.Windows.Forms.SendKeys]::SendWait('charmap')
    Invoke-Shown '*charmap.exe*'
    Invoke-Shown 'End'
    [void](Find-Shown 'End charmap.exe*')
    Save-Picture 'processes'
    if ($victim.HasExited) { throw 'it ended before the user agreed' }
    Invoke-Shown 'End'
    if (-not $victim.WaitForExit(8000)) { Save-Picture 'not-ended'; throw 'the program is still running' }
    [void](Find-Shown '*has ended.')
    Write-Host "ending a program: done, its exit code is $($victim.ExitCode)"
    Invoke-Shown 'Settings'
    Invoke-Shown 'Light'

    $app.Refresh()
    Write-Host ("memory {0:N0} MB, processor time {1:N1} s" -f ($app.WorkingSet64 / 1MB), $app.TotalProcessorTime.TotalSeconds)
    [void]$app.CloseMainWindow()
    if (-not $app.WaitForExit(10000)) { throw 'still running 10 seconds after its window was closed' }
    if ($app.ExitCode -ne 0) { throw "it ended with code $($app.ExitCode)" }
    Write-Host "closed: exit code 0"

    if (-not (Select-String -Path $settings -Pattern '^theme = light$' -Quiet)) { throw 'the light theme was not saved' }
    $app = Start-Process (Resolve-Path '.\syspulse.exe') -PassThru
    Start-Sleep -Seconds 6
    $app.Refresh()
    Save-Picture 'second-run'
    function Measure-Use([string]$when) {
        $app.Refresh(); $before = $app.TotalProcessorTime
        Start-Sleep -Seconds 14
        $app.Refresh()
        Write-Host ("{0}: {1:N1}% of one logical processor, {2:N0} MB" -f $when, (($app.TotalProcessorTime - $before).TotalSeconds * 100 / 14), ($app.WorkingSet64 / 1MB))
    }
    Measure-Use 'left alone'
    $window = [Windows.Automation.AutomationElement]::FromHandle($app.MainWindowHandle)
    Invoke-Shown 'Pause'
    Measure-Use 'paused'
    Invoke-Shown 'Resume'
    $window.GetCurrentPattern([Windows.Automation.WindowPattern]::Pattern).SetWindowVisualState('Minimized')
    Measure-Use 'minimised'
    [void]$app.CloseMainWindow()
    if (-not $app.WaitForExit(10000) -or $app.ExitCode -ne 0) { throw 'the second run did not end cleanly' }
}
finally {
    foreach ($p in $app, $victim) { if ($p -and -not $p.HasExited) { $p.Kill() } }
}
