param(
  [string]$Board = "stm32f407g-discovery",
  [int]$Port = 3333
)

. (Join-Path $PSScriptRoot "common.ps1")

$pyocd = Resolve-PyOcdPath
$boardConfig = Get-BoardConfig -Board $Board

if (-not $boardConfig.pyocd_target) {
  throw "Board config missing pyocd_target: boards/$Board/board.json"
}

& $pyocd gdbserver -t $boardConfig.pyocd_target -p $Port
if ($LASTEXITCODE -ne 0) {
  throw "pyOCD gdbserver failed with exit code $LASTEXITCODE"
}
