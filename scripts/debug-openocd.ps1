param(
  [string]$Board = "generic-arm"
)

. (Join-Path $PSScriptRoot "common.ps1")

$repoRoot = Get-RepoRoot
$openocd = Resolve-OpenOcdPath
$openocdConfig = Join-Path $repoRoot "boards/$Board/openocd.cfg"

if (-not (Test-Path $openocdConfig)) {
  throw "OpenOCD config not found: $openocdConfig"
}

& $openocd -f $openocdConfig -c "gdb_port 3333"
