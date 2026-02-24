Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Resolve-ToolPath {
  param(
    [Parameter(Mandatory = $true)]
    [string]$ToolName,
    [string[]]$CandidatePaths = @()
  )

  $command = Get-Command $ToolName -ErrorAction SilentlyContinue
  if ($command) {
    return $command.Source
  }

  foreach ($candidate in $CandidatePaths) {
    if ($candidate -and (Test-Path $candidate)) {
      return $candidate
    }
  }

  throw "Tool '$ToolName' not found. Install it or add it to PATH."
}

function Get-RepoRoot {
  return (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
}

function Resolve-OpenOcdPath {
  $candidates = @(
    "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\xpack-dev-tools.openocd-xpack_Microsoft.Winget.Source_8wekyb3d8bbwe\xpack-openocd-0.12.0-7\bin\openocd.exe"
  )

  $packageRoot = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Packages"
  if (Test-Path $packageRoot) {
    $dynamicPath = Get-ChildItem $packageRoot -Directory -Filter "xpack-dev-tools.openocd-xpack*" |
      ForEach-Object {
        Get-ChildItem $_.FullName -Recurse -Filter "openocd.exe" -ErrorAction SilentlyContinue |
          Select-Object -First 1 -ExpandProperty FullName
      } |
      Select-Object -First 1
    if ($dynamicPath) {
      $candidates = @($dynamicPath) + $candidates
    }
  }

  return Resolve-ToolPath -ToolName "openocd" -CandidatePaths $candidates
}

function Resolve-NinjaPath {
  $candidates = @(
    "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\Ninja-build.Ninja_Microsoft.Winget.Source_8wekyb3d8bbwe\ninja.exe"
  )
  return Resolve-ToolPath -ToolName "ninja" -CandidatePaths $candidates
}

function Resolve-CMakePath {
  $candidates = @(
    "C:\Program Files\CMake\bin\cmake.exe"
  )
  return Resolve-ToolPath -ToolName "cmake" -CandidatePaths $candidates
}

function Resolve-QemuArmPath {
  $candidates = @(
    "C:\Program Files\qemu\qemu-system-arm.exe"
  )
  return Resolve-ToolPath -ToolName "qemu-system-arm" -CandidatePaths $candidates
}

function Resolve-PyOcdPath {
  $candidates = @(
    (Join-Path $env:APPDATA "Python\Python312\Scripts\pyocd.exe"),
    (Join-Path $env:USERPROFILE "AppData\Roaming\Python\Python312\Scripts\pyocd.exe")
  )
  return Resolve-ToolPath -ToolName "pyocd" -CandidatePaths $candidates
}

function Get-BoardConfig {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Board
  )

  $repoRoot = Get-RepoRoot
  $configPath = Join-Path $repoRoot "boards/$Board/board.json"
  if (-not (Test-Path $configPath)) {
    throw "Board config not found: $configPath"
  }

  return Get-Content $configPath -Raw | ConvertFrom-Json
}

function Resolve-ArmSizePath {
  $candidates = @(
    "C:\Program Files (x86)\Arm GNU Toolchain arm-none-eabi\14.2 rel1\bin\arm-none-eabi-size.exe"
  )
  return Resolve-ToolPath -ToolName "arm-none-eabi-size" -CandidatePaths $candidates
}
