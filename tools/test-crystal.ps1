# Builds and runs the headless Crystal specs for the GUI runtime
# (declarative reconciliation, node reuse, invalidation, scrolling).
# Requires bin\iugl.dll and bin\iugl.lib built by tools\build.ps1.
# ASCII only: Windows PowerShell 5.1 reads scripts as ANSI.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$bin = Join-Path $root 'bin'
$crystal = (Get-Command crystal -ErrorAction Stop).Source
$crystalDir = Split-Path -Parent $crystal
$env:CRYSTAL_LIBRARY_PATH = "$bin;$(Join-Path $crystalDir 'lib')"
$env:CRYSTAL_PATH = "$(Join-Path $root 'src');$(& $crystal env CRYSTAL_PATH)"
$env:PATH = "$bin;$env:PATH"
# The specs exercise retained tree state only; keep them off the GL/desktop path.
$env:IUGL_HEADLESS = '1'
Push-Location $root
try {
    & $crystal spec 'spec\reactive_spec.cr' 'spec\scroll_spec.cr' 'spec\defaults_spec.cr' 'spec\controls_spec.cr' 'spec\shape_spec.cr' 'spec\edit_spec.cr' --no-color
    if ($LASTEXITCODE -ne 0) { throw "Crystal specs failed ($LASTEXITCODE)" }
} finally {
    Pop-Location
}
