# Builds and smoke-tests the Pascal OOP wrapper over nonogl.dll.
# ASCII only (Windows PowerShell 5.1). Artifacts stay in build\nonogl-pascal-smoke.
param(
    [switch]$SkipBuild,
    [switch]$SkipIfGraphicsUnavailable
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

function Get-LogText {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return '' }
    $text = Get-Content -LiteralPath $Path -Raw -ErrorAction SilentlyContinue
    if ($null -eq $text) { return '' }
    return $text.Trim()
}

function Format-ProcessLogs {
    param([string]$StdOutPath, [string]$StdErrPath)
    $parts = @()
    $outText = Get-LogText $StdOutPath
    $errText = Get-LogText $StdErrPath
    if ($errText -ne '') { $parts += "stderr: $errText" }
    if ($outText -ne '') { $parts += "stdout: $outText" }
    if ($parts.Count -eq 0) { return 'no process output' }
    return ($parts -join ' | ')
}

function Start-CapturedProcess {
    param([string]$FilePath, [string]$Arguments, [string]$StdOutPath, [string]$StdErrPath)
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $FilePath
    $psi.Arguments = $Arguments
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $proc = New-Object System.Diagnostics.Process
    $proc.StartInfo = $psi
    if (-not $proc.Start()) { throw "failed to start $FilePath" }
    return @{
        Process = $proc
        OutTask = $proc.StandardOutput.ReadToEndAsync()
        ErrTask = $proc.StandardError.ReadToEndAsync()
        OutPath = $StdOutPath
        ErrPath = $StdErrPath
        Saved = $false
    }
}

function Save-ProcessLogs {
    param($Run)
    if ($Run.Saved) { return }
    $outText = ''
    $errText = ''
    try {
        if ($Run.OutTask.Wait(5000)) { $outText = [string]$Run.OutTask.Result }
    } catch { $outText = '' }
    try {
        if ($Run.ErrTask.Wait(5000)) { $errText = [string]$Run.ErrTask.Result }
    } catch { $errText = '' }
    [System.IO.File]::WriteAllText($Run.OutPath, $outText)
    [System.IO.File]::WriteAllText($Run.ErrPath, $errText)
    $Run.Saved = $true
}

Add-Type @'
using System;
using System.Runtime.InteropServices;
public class NglSmokeInput {
    [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref POINT p);
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, UIntPtr e);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint flags);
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

    $probeOut = Join-Path $out 'probe.out'
    $probeErr = Join-Path $out 'probe.err'
    $smokeOut = Join-Path $out 'smoke.out'
    $smokeErr = Join-Path $out 'smoke.err'
    foreach ($log in @($probeOut, $probeErr, $smokeOut, $smokeErr)) {
        Remove-Item -LiteralPath $log -ErrorAction SilentlyContinue
    }

    $probeRun = Start-CapturedProcess -FilePath $exe -Arguments '--probe' `
        -StdOutPath $probeOut -StdErrPath $probeErr
    $probe = $probeRun.Process
    try {
        if (-not $probe.WaitForExit(10000)) { throw 'wrapper graphics probe did not finish' }
    } finally {
        if (-not $probe.HasExited) { $probe.Kill(); $probe.WaitForExit() }
        Save-ProcessLogs $probeRun
    }
    $probeCode = $probe.ExitCode
    if ($probeCode -ne 0) {
        $probeError = Get-LogText $probeErr
        $probeDiag = Format-ProcessLogs $probeOut $probeErr
        if ($SkipIfGraphicsUnavailable -and $probeCode -eq 69 -and
            $probeError -like '*NGP_SMOKE_UNAVAILABLE:*') {
            Write-Host "SKIP wrapper smoke: graphics unavailable ($probeError)"
            exit 0
        }
        throw "wrapper graphics probe failed ($probeCode): $probeDiag"
    }

    $png = Join-Path $out 'smoke.png'
    if (Test-Path $png) { Remove-Item $png -Force }
    $smokeRun = Start-CapturedProcess -FilePath $exe -Arguments ('"' + $png + '"') `
        -StdOutPath $smokeOut -StdErrPath $smokeErr
    $p = $smokeRun.Process
    try {
        $hwnd = [IntPtr]::Zero
        for ($i = 0; $i -lt 40; $i++) {
            Start-Sleep -Milliseconds 100
            $p.Refresh()
            if ($p.HasExited) {
                Save-ProcessLogs $smokeRun
                throw "wrapper smoke exited early ($($p.ExitCode)): $(Format-ProcessLogs $smokeOut $smokeErr)"
            }
            if ($p.MainWindowHandle -ne [IntPtr]::Zero -and
                [NglSmokeInput]::IsWindowVisible($p.MainWindowHandle)) {
                $hwnd = $p.MainWindowHandle
                break
            }
        }
        if ($hwnd -eq [IntPtr]::Zero) { throw 'wrapper smoke window not found' }
        [void][NglSmokeInput]::ShowWindow($hwnd, 5)
        [void][NglSmokeInput]::SetWindowPos($hwnd, [IntPtr](-1), 0, 0, 0, 0, 0x43)
        [void][NglSmokeInput]::BringWindowToTop($hwnd)
        [void][NglSmokeInput]::SetForegroundWindow($hwnd)
        Start-Sleep -Milliseconds 300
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
        Save-ProcessLogs $smokeRun
        if ($p.ExitCode -ne 0) {
            throw "wrapper smoke failed ($($p.ExitCode)): $(Format-ProcessLogs $smokeOut $smokeErr)"
        }
    } finally {
        if (-not $p.HasExited) { $p.Kill(); $p.WaitForExit() }
        Save-ProcessLogs $smokeRun
    }
    if (-not (Test-Path $png)) { throw 'wrapper smoke did not produce a capture' }
    if ((Get-Item $png).Length -lt 1000) { throw 'wrapper smoke capture is empty' }
    Write-Host 'wrapper smoke ok'
} finally {
    Pop-Location
}
