# C++ Embedded Systems Scaffold

This repository is a reproducible embedded C++ workspace for Windsurf with:

- CMake + Ninja builds
- ARM GCC cross-toolchain integration
- clangd-friendly compile commands
- OpenOCD flash/debug task wiring

## Requirements

- Windows 10/11
- Git for Windows
- CMake (`Kitware.CMake`)
- Ninja (`Ninja-build.Ninja`)
- LLVM (`LLVM.LLVM`) for `clangd` + `lldb`
- GNU Arm Embedded Toolchain (`Arm.GnuArmEmbeddedToolchain`)
- OpenOCD (`xpack-dev-tools.openocd-xpack`)

Windsurf extensions:

- `llvm-vs-code-extensions.vscode-clangd`
- `ms-vscode.cmake-tools`
- `vadimcn.vscode-lldb`

## Repository Layout

```text
apps/      firmware targets
libs/      reusable modules/drivers
boards/    board configs (linker/OpenOCD)
cmake/     toolchain files and CMake helpers
scripts/   configure/build/flash/debug helpers
docs/      workflow notes
build/     local build outputs (ignored by git)
```

## Configure and Build

From `D:\Windsurf\C++ Embedded Systems`:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\configure.ps1 -Preset embedded-debug
powershell -ExecutionPolicy Bypass -File .\scripts\build.ps1 -Preset embedded-debug
```

Output artifacts:

- `build/embedded-debug/firmware.elf`
- `build/embedded-debug/firmware.bin`
- `build/embedded-debug/firmware.map`
- `build/embedded-debug/compile_commands.json`

## Flash

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\flash.ps1 -Preset embedded-debug
```

By default this uses:

- OpenOCD config: `boards/generic-arm/openocd.cfg`
- Firmware: `build/embedded-debug/firmware.elf`

Update `boards/generic-arm/openocd.cfg` for your exact MCU/debug probe.

## Debug

Use Windsurf `Run and Debug` with:

- `Debug Firmware (LLDB + OpenOCD)` launch config

The flow starts OpenOCD as a background task, then LLDB connects on port `3333`.

## Supported Targets

- Current scaffold target: `generic-arm` (placeholder board profile)
- Build presets: `embedded-debug`, `embedded-release`

To add a real board:

1. Copy `boards/generic-arm` to `boards/<your-board>`.
2. Replace linker script and OpenOCD config.
3. Build with `-Board <your-board>` in `scripts/configure.ps1`.
