# Runs .\syspulse-probe.exe and compares what it says with what Windows' own tools say.
$ErrorActionPreference = 'Stop'
$text = & .\syspulse-probe.exe
if ($LASTEXITCODE -ne 0) { throw "the probe ended with code $LASTEXITCODE" }
$text
$os = Get-CimInstance Win32_OperatingSystem
$wrong = @()

if (($text -match '^memory')[0] -notmatch 'total (\d+) used (\d+)') { throw 'no memory line' }
$total = [double]$Matches[1]; $used = [double]$Matches[2]
$same = $os.TotalVisibleMemorySize * 1KB
$theirs = $same - $os.FreePhysicalMemory * 1KB
if ($total -ne $same) { $wrong += "total memory: $total, Windows says $same" }
# Other programs keep running between the two readings.
if ([math]::Abs($used - $theirs) -gt 0.03 * $total) { $wrong += "used memory: $used, Windows says $theirs" }

if (($text -match '^uptime')[0] -notmatch '(\d+) s') { throw 'no uptime line' }
if ([math]::Abs([double]$Matches[1] - [Environment]::TickCount64 / 1000) -gt 10) { $wrong += "uptime: $($Matches[1]) s" }

foreach ($line in $text -match '^disk  +\S: ') {
    if ($line -notmatch '(\S): \(.*total (\d+) used (\d+)') { throw "unexpected: $line" }
    $d = [IO.DriveInfo]::new($Matches[1])
    if ([double]$Matches[2] -ne $d.TotalSize) { $wrong += "size of $($d.Name): $($Matches[2]), Windows says $($d.TotalSize)" }
    if ([math]::Abs([double]$Matches[3] - ($d.TotalSize - $d.TotalFreeSpace)) -gt 1GB) { $wrong += "use of $($d.Name): $($Matches[3])" }
}

$running = @{}
foreach ($p in Get-CimInstance Win32_Process) { $running[[string]$p.ProcessId] = $p }
$compared = 0
foreach ($line in $text -match "^  \d+`t") {
    $f = $line.Trim() -split "`t"
    $p = $running[$f[0]]
    # The probe itself, and anything else that ended since.
    if (-not $p) { continue }
    $compared++
    if ($p.Name -ne $f[-1]) { $wrong += "process $($f[0]): '$($f[-1])', Windows says '$($p.Name)'" }
    if ([double]$f[2] -gt $p.WorkingSetSize * 1.5 + 5MB) { $wrong += "memory of $($p.Name): $($f[2]), its whole working set is $($p.WorkingSetSize)" }
}
if ($compared -lt 4) { $wrong += "only $compared processes could be compared" }

if ($wrong) { throw ($wrong -join "`n") }
Write-Host "compared with Windows: memory, uptime, drives and $compared processes agree"
