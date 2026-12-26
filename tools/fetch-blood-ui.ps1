# The Windows counterpart of fetch-blood-ui.sh: Blood's official UI packages, unmodified, into
# .\pkg at the pinned v0.0.23 commit. That script says why they aren't a normal dependency.
$ErrorActionPreference = 'Stop'
$commit = 'f3fc22cb0beab5bef698feaf274a7d472deb61af' # tag v0.0.23
$repo = 'https://github.com/anomalyco/blood.git'

$root = Split-Path -Parent $PSScriptRoot
$pkg = Join-Path $root 'pkg'
$stamp = Join-Path $pkg '.blood-commit'

if ((Test-Path -LiteralPath $stamp) -and (Get-Content -LiteralPath $stamp -Raw).Trim() -eq $commit) {
    Write-Host "pkg already holds Blood $commit"
    return
}
if (Test-Path -LiteralPath $pkg) { throw "$pkg exists but isn't at $commit; move it away and run this again" }

function Invoke-Git {
    & git @args
    if ($LASTEXITCODE -ne 0) { throw "git $($args -join ' ') failed with exit code $LASTEXITCODE" }
}

$work = Join-Path $root ".fetch-blood.$([guid]::NewGuid().ToString('N'))"
try {
    Invoke-Git init -q $work
    # Blood hashes its sources, so line endings have to stay as they are in the repository.
    Invoke-Git -C $work config core.autocrlf false
    Invoke-Git -C $work config core.eol lf
    Invoke-Git -C $work config core.symlinks false
    Invoke-Git -C $work remote add origin $repo
    Invoke-Git -C $work sparse-checkout set --no-cone /LICENSE /THIRD-PARTY-NOTICES.md /pkg/abi/ /pkg/ui/ /pkg/verify/
    Invoke-Git -C $work fetch -q --depth 1 --filter=blob:none origin $commit
    Invoke-Git -C $work -c advice.detachedHead=false checkout -q FETCH_HEAD
    $got = (& git -C $work rev-parse HEAD).Trim()
    if ($got -ne $commit) { throw "fetched $got, expected $commit" }

    Copy-Item (Join-Path $work 'LICENSE') (Join-Path $work 'pkg\BLOOD-LICENSE')
    Copy-Item (Join-Path $work 'THIRD-PARTY-NOTICES.md') (Join-Path $work 'pkg\BLOOD-THIRD-PARTY-NOTICES.md')
    [IO.File]::WriteAllText((Join-Path $work 'pkg\.blood-commit'), "$commit`n")
    Move-Item (Join-Path $work 'pkg') $pkg
    Write-Host "fetched Blood UI packages at $commit into pkg"
}
finally {
    if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
}
