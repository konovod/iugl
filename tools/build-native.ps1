# Builds native/nonogl/nonogl.lpr with Free Pascal into bin\nonogl.dll and
# bin\nonogl.lib (import library for the Crystal linker).
# ASCII only: Windows PowerShell 5.1 reads scripts as ANSI.
[CmdletBinding()]
param(
    [string]$LazarusDir = $env:LAZARUS_DIR,
    [string]$MingwDir = $env:MINGW_DIR
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$bin = Join-Path $root 'bin'
$build = Join-Path $root 'build\native'
$src = Join-Path $root 'native\nonogl\src'
$lpr = Join-Path $root 'native\nonogl\nonogl.lpr'
New-Item -ItemType Directory -Force -Path $bin, $build | Out-Null

$fpc = $null
if ($LazarusDir) {
    $cand = Join-Path $LazarusDir 'fpc\3.2.2\bin\x86_64-win64\fpc.exe'
    if (Test-Path $cand) { $fpc = $cand }
    if (-not $fpc -and (Test-Path (Join-Path $LazarusDir 'fpc'))) {
        $found = Get-ChildItem (Join-Path $LazarusDir 'fpc') -Recurse -Filter 'fpc.exe' -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -like '*x86_64-win64*' } | Select-Object -First 1
        if ($found) { $fpc = $found.FullName }
    }
}
if (-not $fpc -and $env:FPC) {
    if (Test-Path $env:FPC) { $fpc = $env:FPC }
}
if (-not $fpc) {
    $cmd = Get-Command fpc.exe -ErrorAction SilentlyContinue
    if ($cmd) { $fpc = $cmd.Source }
}
if (-not $fpc) {
    $cmd = Get-Command fpc -ErrorAction SilentlyContinue
    if ($cmd) { $fpc = $cmd.Source }
}
if (-not $fpc) {
    throw 'fpc.exe not found (set LAZARUS_DIR or add fpc.exe to PATH)'
}

$sw = [System.Diagnostics.Stopwatch]::StartNew()
Write-Host "building nonogl.dll with $fpc ..."
& $fpc -Twin64 -Mdelphi -O2 -Xs -vew -WG "-Fu$src" "-FU$build" "-FE$build" $lpr
if ($LASTEXITCODE -ne 0) { throw "fpc failed with $LASTEXITCODE" }
$dll = Join-Path $build 'nonogl.dll'
if (-not (Test-Path $dll)) { throw "nonogl.dll not produced in $build" }
Copy-Item $dll (Join-Path $bin 'nonogl.dll') -Force

# Import library: gendef + dlltool (mingw) or lib.exe (MSVC).
$gendef = $null
if ($MingwDir) {
    $candidate = Join-Path $MingwDir 'gendef.exe'
    if (Test-Path $candidate) { $gendef = $candidate }
}
if (-not $gendef) {
    $cmd = Get-Command gendef.exe -ErrorAction SilentlyContinue
    if ($cmd) { $gendef = $cmd.Source }
}
$checkedInDef = Join-Path $root 'native\nonogl\nonogl.def'
if (-not $gendef -and -not (Test-Path $checkedInDef)) {
    throw 'gendef.exe not found (set MINGW_DIR or put it on PATH)'
}

Push-Location $build
try {
    $def = Join-Path $build 'nonogl.def'
    if ($gendef) {
        & $gendef nonogl.dll | Out-Null
        if (-not (Test-Path $def)) { throw 'gendef did not produce nonogl.def' }
    } else {
        Copy-Item $checkedInDef $def -Force
        Write-Host 'gendef not found, using checked-in native/nonogl/nonogl.def'
    }
    $libOut = Join-Path $bin 'nonogl.lib'
    $dlltool = $null
    if ($MingwDir) {
        $candidate = Join-Path $MingwDir 'dlltool.exe'
        if (Test-Path $candidate) { $dlltool = $candidate }
    }
    if (-not $dlltool) {
        $cmd = Get-Command dlltool.exe -ErrorAction SilentlyContinue
        if ($cmd) { $dlltool = $cmd.Source }
    }
    if (-not $dlltool -and $gendef) {
        $candidate = Join-Path (Split-Path -Parent $gendef) 'dlltool.exe'
        if (Test-Path $candidate) { $dlltool = $candidate }
    }
    if ($dlltool) {
        & $dlltool -k -d $def -l $libOut
        if ($LASTEXITCODE -ne 0) { throw "dlltool failed with $LASTEXITCODE" }
    } else {
        $libExe = Get-ChildItem 'C:\Program Files (x86)\Microsoft Visual Studio' -Recurse `
            -Filter 'lib.exe' -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -like '*Hostx64\x64*' } |
            Select-Object -First 1
        if (-not $libExe) { throw 'dlltool.exe and lib.exe not found' }
        & $libExe.FullName /def:$def /machine:x64 /out:$libOut | Out-Null
        if ($LASTEXITCODE -ne 0) { throw 'lib.exe failed' }
    }
    if (-not (Test-Path $libOut)) { throw 'import library was not produced' }
} finally {
    Pop-Location
}

$sw.Stop()
Write-Host ("library: {0} bytes dll, {1} bytes lib -> bin ({2:n1} s)" -f
    (Get-Item (Join-Path $bin 'nonogl.dll')).Length,
    (Get-Item (Join-Path $bin 'nonogl.lib')).Length, $sw.Elapsed.TotalSeconds)
