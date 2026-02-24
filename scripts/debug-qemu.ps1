param(
  [ValidateSet("emulator-debug", "emulator-release")]
  [string]$Preset = "emulator-debug",
  [string]$Board = "qemu-stm32vldiscovery",
  [int]$Port = 3333
)

. (Join-Path $PSScriptRoot "common.ps1")

$repoRoot = Get-RepoRoot
$boardConfig = Get-BoardConfig -Board $Board
$qemu = Resolve-QemuArmPath
$elfPath = Join-Path $repoRoot "build/$Preset/firmware.elf"

if (-not (Test-Path $elfPath)) {
  throw "Firmware image not found: $elfPath. Run scripts/build.ps1 first."
}

if (-not $boardConfig.qemu_machine) {
  throw "Board config missing qemu_machine: boards/$Board/board.json"
}

$args = @(
  "-M", $boardConfig.qemu_machine,
  "-nographic",
  "-monitor", "none",
  "-serial", "null",
  "-S",
  "-gdb", "tcp::$Port",
  "-kernel", "`"$elfPath`""
)
if ($boardConfig.qemu_cpu) {
  $args += @("-cpu", $boardConfig.qemu_cpu)
}

Write-Host "QEMU GDB server listening on port $Port"
& $qemu @args
if ($LASTEXITCODE -ne 0) {
  throw "QEMU gdb server failed with exit code $LASTEXITCODE"
}
