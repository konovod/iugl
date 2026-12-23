# Builds the native iugl library (nonogl.dll + nonogl.lib) into bin.
# ASCII only: Windows PowerShell 5.1 reads scripts as ANSI.
param(
    [string]$LazarusDir = $env:LAZARUS_DIR,
    [string]$MingwDir = $env:MINGW_DIR
)
$ErrorActionPreference = 'Stop'
$argsList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $PSScriptRoot 'build-native.ps1'))
if ($LazarusDir) { $argsList += @('-LazarusDir', $LazarusDir) }
if ($MingwDir) { $argsList += @('-MingwDir', $MingwDir) }
& powershell @argsList
if ($LASTEXITCODE -ne 0) { throw 'native build failed' }
