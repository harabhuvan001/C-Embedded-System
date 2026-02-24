param(
  [ValidateSet("emulator-debug", "emulator-release")]
  [string]$Preset = "emulator-debug",
  [string]$Board = "qemu-stm32vldiscovery",
  [int]$DurationSeconds = 3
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
  "-kernel", "`"$elfPath`""
)
if ($boardConfig.qemu_cpu) {
  $args += @("-cpu", $boardConfig.qemu_cpu)
}

$proc = Start-Process -FilePath $qemu -ArgumentList $args -PassThru -NoNewWindow
Start-Sleep -Seconds $DurationSeconds

if ($proc.HasExited) {
  throw "QEMU exited early with code $($proc.ExitCode)"
}

Stop-Process -Id $proc.Id -Force
Write-Host "QEMU smoke run passed ($DurationSeconds s)."
