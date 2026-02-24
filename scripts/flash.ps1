param(
  [ValidateSet("embedded-debug", "embedded-release")]
  [string]$Preset = "embedded-debug",
  [string]$Board = "generic-arm"
)

. (Join-Path $PSScriptRoot "common.ps1")

$repoRoot = Get-RepoRoot
$openocd = Resolve-OpenOcdPath
$elfPath = Join-Path $repoRoot "build/$Preset/firmware.elf"
$openocdConfig = Join-Path $repoRoot "boards/$Board/openocd.cfg"

if (-not (Test-Path $elfPath)) {
  throw "Firmware image not found: $elfPath. Run scripts/build.ps1 first."
}

if (-not (Test-Path $openocdConfig)) {
  throw "OpenOCD config not found: $openocdConfig"
}

& $openocd -f $openocdConfig -c "program $elfPath verify reset exit"
