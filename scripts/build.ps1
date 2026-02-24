param(
  [ValidateSet("embedded-debug", "embedded-release")]
  [string]$Preset = "embedded-debug",
  [switch]$SkipConfigure
)

. (Join-Path $PSScriptRoot "common.ps1")

$repoRoot = Get-RepoRoot
$cmake = Resolve-CMakePath
$buildDir = Join-Path $repoRoot "build/$Preset"
$cacheFile = Join-Path $buildDir "CMakeCache.txt"

if (-not $SkipConfigure -and -not (Test-Path $cacheFile)) {
  & (Join-Path $PSScriptRoot "configure.ps1") -Preset $Preset
}

& $cmake --build $buildDir --target firmware.elf
