param(
  [ValidateSet("embedded-debug", "embedded-release")]
  [string]$Preset = "embedded-debug",
  [string]$Board = "stm32f407g-discovery",
  [ValidateSet("pyocd", "openocd")]
  [string]$Backend = "pyocd"
)

. (Join-Path $PSScriptRoot "common.ps1")

$repoRoot = Get-RepoRoot
$boardConfig = Get-BoardConfig -Board $Board
$elfPath = Join-Path $repoRoot "build/$Preset/firmware.elf"

if (-not (Test-Path $elfPath)) {
  throw "Firmware image not found: $elfPath. Run scripts/build.ps1 first."
}

if ($Backend -eq "pyocd") {
  $pyocd = Resolve-PyOcdPath
  if (-not $boardConfig.pyocd_target) {
    throw "Board config missing pyocd_target: boards/$Board/board.json"
  }
  & $pyocd flash -t $boardConfig.pyocd_target $elfPath
  if ($LASTEXITCODE -ne 0) {
    throw "pyOCD flash failed with exit code $LASTEXITCODE"
  }
}
else {
  $openocd = Resolve-OpenOcdPath
  $openocdConfig = Join-Path $repoRoot "boards/$Board/openocd.cfg"
  if (-not (Test-Path $openocdConfig)) {
    throw "OpenOCD config not found: $openocdConfig"
  }
  & $openocd -f $openocdConfig -c "program $elfPath verify reset exit"
  if ($LASTEXITCODE -ne 0) {
    throw "OpenOCD flash failed with exit code $LASTEXITCODE"
  }
}
