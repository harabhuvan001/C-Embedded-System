param(
  [ValidateSet("embedded-debug", "embedded-release", "emulator-debug", "emulator-release")]
  [string]$Preset = "embedded-debug",
  [string]$Board = "stm32f407g-discovery",
  [switch]$SkipConfigure
)

. (Join-Path $PSScriptRoot "common.ps1")

$repoRoot = Get-RepoRoot
$cmake = Resolve-CMakePath
$buildDir = Join-Path $repoRoot "build/$Preset"
$cacheFile = Join-Path $buildDir "CMakeCache.txt"

if (-not $SkipConfigure -and -not (Test-Path $cacheFile)) {
  & (Join-Path $PSScriptRoot "configure.ps1") -Preset $Preset -Board $Board
}

& $cmake --build $buildDir --target firmware.elf
if ($LASTEXITCODE -ne 0) {
  throw "CMake build failed with exit code $LASTEXITCODE"
}
