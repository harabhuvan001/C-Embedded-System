param(
  [string]$Board = "stm32f407g-discovery"
)

. (Join-Path $PSScriptRoot "common.ps1")

$pyocd = Resolve-PyOcdPath
$boardConfig = Get-BoardConfig -Board $Board

if (-not $boardConfig.pyocd_target) {
  throw "Board config missing pyocd_target: boards/$Board/board.json"
}

& $pyocd list
if ($LASTEXITCODE -ne 0) {
  throw "pyOCD probe check failed with exit code $LASTEXITCODE"
}
