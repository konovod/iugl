# Builds and smoke-tests the Pascal OOP wrapper over nonogl.dll.
# ASCII only (Windows PowerShell 5.1). Artifacts stay in build\nonogl-pascal-smoke.
param(
    [switch]$SkipBuild
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$out = Join-Path $root 'build\nonogl-pascal-smoke'

function Find-Fpc {
    if ($env:LAZARUS_DIR) {
        $cand = Join-Path $env:LAZARUS_DIR 'fpc\3.2.2\bin\x86_64-win64\fpc.exe'
        if (Test-Path $cand) { return $cand }
        if (Test-Path (Join-Path $env:LAZARUS_DIR 'fpc')) {
            $found = Get-ChildItem (Join-Path $env:LAZARUS_DIR 'fpc') -Recurse -Filter 'fpc.exe' -ErrorAction SilentlyContinue |
                Where-Object { $_.FullName -like '*x86_64-win64*' } | Select-Object -First 1
            if ($found) { return $found.FullName }
        }
    }
    $cmd = Get-Command fpc.exe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    return $null
}

Add-Type @'
using System;
using System.Runtime.InteropServices;
public class NglSmokeInput {
    [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref POINT p);
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, UIntPtr e);
    public struct POINT { public int X; public int Y; }
}
'@

Push-Location $root
try {
    New-Item -ItemType Directory -Force -Path $out | Out-Null
    $exe = Join-Path $out 'smoke.exe'
    if (-not $SkipBuild) {
        $fpc = Find-Fpc
        if (-not $fpc) {
            Write-Host 'SKIP wrapper smoke: set LAZARUS_DIR or add fpc.exe to PATH'
            exit 0
        }
        & $fpc -Mobjfpc -Sh "-Fu$(Join-Path $root 'pascal\nonogl')" "-FE$out" "-FU$out" (Join-Path $root 'pascal\nonogl\tests\smoke.pas') 2>&1 | ForEach-Object { Write-Host $_ }
        if ($LASTEXITCODE -ne 0) { throw 'wrapper smoke build failed' }
    }
    $dll = Join-Path $root 'bin\nonogl.dll'
    if (-not (Test-Path $dll)) { throw 'bin\nonogl.dll not found' }
    Copy-Item $dll (Join-Path $out 'nonogl.dll') -Force
    $assets = Join-Path $out 'assets'
    New-Item -ItemType Directory -Force -Path $assets | Out-Null
    Copy-Item (Join-Path $root 'spec\fixtures\test.png') (Join-Path $assets 'test.png') -Force
    $png = Join-Path $out 'smoke.png'
    if (Test-Path $png) { Remove-Item $png -Force }
    $p = Start-Process -FilePath $exe -ArgumentList $png -PassThru
    try {
        $hwnd = [IntPtr]::Zero
        for ($i = 0; $i -lt 40; $i++) {
            Start-Sleep -Milliseconds 100
            $p.Refresh()
            if ($p.HasExited) { throw "wrapper smoke exited early ($($p.ExitCode))" }
            if ($p.MainWindowHandle -ne [IntPtr]::Zero) { $hwnd = $p.MainWindowHandle; break }
        }
        if ($hwnd -eq [IntPtr]::Zero) { throw 'wrapper smoke window not found' }
        $pt = New-Object NglSmokeInput+POINT
        $pt.X = 460
        $pt.Y = 120
        [void][NglSmokeInput]::ClientToScreen($hwnd, [ref]$pt)
        [void][NglSmokeInput]::SetCursorPos($pt.X, $pt.Y)
        Start-Sleep -Milliseconds 120
        [NglSmokeInput]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero)
        Start-Sleep -Milliseconds 80
        [NglSmokeInput]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero)
        if (-not $p.WaitForExit(6000)) { throw 'wrapper smoke did not finish' }
        if ($p.ExitCode -ne 0) { throw "wrapper smoke failed ($($p.ExitCode))" }
    } finally {
        if (-not $p.HasExited) { $p.Kill(); $p.WaitForExit() }
    }
    if (-not (Test-Path $png)) { throw 'wrapper smoke did not produce a capture' }
    if ((Get-Item $png).Length -lt 1000) { throw 'wrapper smoke capture is empty' }
    Write-Host 'wrapper smoke ok'
} finally {
    Pop-Location
}
