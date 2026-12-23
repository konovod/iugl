# Runs the library checks: Crystal specs and the Pascal wrapper smoke test.
# ASCII only: Windows PowerShell 5.1 reads scripts as ANSI.
param(
    [switch]$SkipBuild,
    [switch]$SkipPascal
)
$ErrorActionPreference = 'Stop'
if (-not $SkipBuild) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'build.ps1')
    if ($LASTEXITCODE -ne 0) { throw 'build failed' }
}
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'test-crystal.ps1')
if ($LASTEXITCODE -ne 0) { throw 'Crystal specs failed' }
if (-not $SkipPascal) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'test-nonogl-pascal.ps1')
    if ($LASTEXITCODE -ne 0) { throw 'Pascal smoke failed' }
}
