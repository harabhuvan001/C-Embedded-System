Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

. (Join-Path $PSScriptRoot "common.ps1")

$repoRoot = Get-RepoRoot
$sizeTool = Resolve-ArmSizePath

function Require-File {
  param([string]$Path)
  if (-not (Test-Path $Path)) {
    throw "Required file missing: $Path"
  }
}

Write-Host "=== Build: embedded-debug (stm32f407g-discovery) ==="
& (Join-Path $PSScriptRoot "build.ps1") -Preset "embedded-debug" -Board "stm32f407g-discovery"

Write-Host "=== Build: embedded-release (stm32f407g-discovery) ==="
& (Join-Path $PSScriptRoot "build.ps1") -Preset "embedded-release" -Board "stm32f407g-discovery"

Write-Host "=== Build: emulator-debug (qemu-stm32vldiscovery) ==="
& (Join-Path $PSScriptRoot "build.ps1") -Preset "emulator-debug" -Board "qemu-stm32vldiscovery"

Write-Host "=== Build: emulator-release (qemu-stm32vldiscovery) ==="
& (Join-Path $PSScriptRoot "build.ps1") -Preset "emulator-release" -Board "qemu-stm32vldiscovery"

$artifacts = @(
  (Join-Path $repoRoot "build/embedded-debug/firmware.elf"),
  (Join-Path $repoRoot "build/embedded-debug/firmware.bin"),
  (Join-Path $repoRoot "build/embedded-debug/firmware.map"),
  (Join-Path $repoRoot "build/embedded-debug/compile_commands.json"),
  (Join-Path $repoRoot "build/emulator-debug/firmware.elf"),
  (Join-Path $repoRoot "build/emulator-debug/firmware.bin"),
  (Join-Path $repoRoot "build/emulator-debug/firmware.map"),
  (Join-Path $repoRoot "build/emulator-debug/compile_commands.json")
)

Write-Host "=== Artifact checks ==="
foreach ($file in $artifacts) {
  Require-File -Path $file
}

Write-Host "=== ELF size checks ==="
& $sizeTool (Join-Path $repoRoot "build/embedded-debug/firmware.elf")
if ($LASTEXITCODE -ne 0) {
  throw "arm-none-eabi-size failed for embedded-debug"
}
& $sizeTool (Join-Path $repoRoot "build/emulator-debug/firmware.elf")
if ($LASTEXITCODE -ne 0) {
  throw "arm-none-eabi-size failed for emulator-debug"
}

Write-Host "=== Emulator smoke test ==="
& (Join-Path $PSScriptRoot "run-emulator.ps1") -Preset "emulator-debug" -Board "qemu-stm32vldiscovery" -DurationSeconds 3

Write-Host "CI checks passed."
