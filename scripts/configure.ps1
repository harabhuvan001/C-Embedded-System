param(
  [ValidateSet("embedded-debug", "embedded-release", "emulator-debug", "emulator-release")]
  [string]$Preset = "embedded-debug",
  [string]$Board = "stm32f407g-discovery"
)

. (Join-Path $PSScriptRoot "common.ps1")

$repoRoot = Get-RepoRoot
$cmake = Resolve-CMakePath
$ninja = Resolve-NinjaPath
$buildDir = Join-Path $repoRoot "build/$Preset"
$toolchainFile = Join-Path $repoRoot "cmake/toolchains/arm-none-eabi-gcc.cmake"
$buildType = if ($Preset -like "*release") { "Release" } else { "Debug" }

& $cmake `
  -S $repoRoot `
  -B $buildDir `
  -G Ninja `
  -D "CMAKE_MAKE_PROGRAM=$ninja" `
  -D "CMAKE_TOOLCHAIN_FILE=$toolchainFile" `
  -D "TARGET_PLATFORM=embedded" `
  -D "BOARD=$Board" `
  -D "CMAKE_BUILD_TYPE=$buildType" `
  -D "CMAKE_EXPORT_COMPILE_COMMANDS=ON"

if ($LASTEXITCODE -ne 0) {
  throw "CMake configure failed with exit code $LASTEXITCODE"
}
