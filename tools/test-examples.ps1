# Builds the minimal Crystal and Pascal examples against the library.
# ASCII only: Windows PowerShell 5.1 reads scripts as ANSI.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$bin = Join-Path $root 'bin'
$build = Join-Path $root 'build\examples'
New-Item -ItemType Directory -Force -Path $build | Out-Null

$crystal = (Get-Command crystal -ErrorAction Stop).Source
$crystalDir = Split-Path -Parent $crystal
$env:CRYSTAL_LIBRARY_PATH = "$bin;$(Join-Path $crystalDir 'lib')"
$env:CRYSTAL_PATH = "$(Join-Path $root 'src');$(& $crystal env CRYSTAL_PATH)"
& $crystal build (Join-Path $root 'examples\crystal\hello.cr') -o (Join-Path $build 'hello-crystal.exe')
if ($LASTEXITCODE -ne 0) { throw 'Crystal example build failed' }
& $crystal build (Join-Path $root 'examples\crystal\controls.cr') -o (Join-Path $build 'controls-crystal.exe')
if ($LASTEXITCODE -ne 0) { throw 'Crystal controls example build failed' }
& $crystal build (Join-Path $root 'examples\crystal\gallery.cr') -o (Join-Path $build 'gallery-crystal.exe')
if ($LASTEXITCODE -ne 0) { throw 'Crystal gallery example build failed' }

$fpc = $null
if ($env:LAZARUS_DIR) {
    $cand = Join-Path $env:LAZARUS_DIR 'fpc\3.2.2\bin\x86_64-win64\fpc.exe'
    if (Test-Path $cand) { $fpc = $cand }
    if (-not $fpc -and (Test-Path (Join-Path $env:LAZARUS_DIR 'fpc'))) {
        $found = Get-ChildItem (Join-Path $env:LAZARUS_DIR 'fpc') -Recurse -Filter 'fpc.exe' -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -like '*x86_64-win64*' } | Select-Object -First 1
        if ($found) { $fpc = $found.FullName }
    }
}
if (-not $fpc) {
    $cmd = Get-Command fpc.exe -ErrorAction SilentlyContinue
    if ($cmd) { $fpc = $cmd.Source }
}
if ($fpc) {
    & $fpc -Mobjfpc -Sh "-Fu$(Join-Path $root 'pascal\nonogl')" "-FE$build" "-FU$build" (Join-Path $root 'examples\pascal\hello.pas')
    if ($LASTEXITCODE -ne 0) { throw 'Pascal example build failed' }
} else {
    Write-Host 'SKIP Pascal example: fpc.exe not found'
}
Write-Host 'examples build ok'
