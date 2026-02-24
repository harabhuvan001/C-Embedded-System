# C++ Embedded Systems Scaffold

This repository is a reproducible embedded C++ workspace for Windsurf with:

- CMake + Ninja builds
- ARM GCC cross-toolchain integration
- clangd-friendly compile commands
- pyOCD-first flash/debug with OpenOCD fallback
- QEMU emulator run/debug for hardwareless validation
- CI script and GitHub Actions workflow for software-only checks

## Requirements

- Windows 10/11
- Git for Windows
- CMake (`Kitware.CMake`)
- Ninja (`Ninja-build.Ninja`)
- LLVM (`LLVM.LLVM`) for `clangd` + `lldb`
- GNU Arm Embedded Toolchain (`Arm.GnuArmEmbeddedToolchain`)
- OpenOCD (`xpack-dev-tools.openocd-xpack`)
- pyOCD (`pip install pyocd`)
- QEMU (`SoftwareFreedomConservancy.QEMU`)

Windsurf extensions:

- `llvm-vs-code-extensions.vscode-clangd`
- `ms-vscode.cmake-tools`
- `vadimcn.vscode-lldb`

## Repository Layout

```text
apps/      firmware targets
libs/      reusable modules/drivers
boards/    board configs (linker/OpenOCD/pyOCD metadata)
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

Hardwareless emulator build:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\configure.ps1 -Preset emulator-debug -Board qemu-stm32vldiscovery
powershell -ExecutionPolicy Bypass -File .\scripts\build.ps1 -Preset emulator-debug -Board qemu-stm32vldiscovery
```

Output artifacts:

- `build/embedded-debug/firmware.elf`
- `build/embedded-debug/firmware.bin`
- `build/embedded-debug/firmware.map`
- `build/embedded-debug/compile_commands.json`

## Flash

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\flash.ps1 -Preset embedded-debug -Backend pyocd
```

By default this uses:

- pyOCD target: `boards/stm32f407g-discovery/board.json`
- Firmware: `build/embedded-debug/firmware.elf`

OpenOCD fallback:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\flash.ps1 -Preset embedded-debug -Backend openocd
```

Pre-check probes:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\probe-check.ps1
```

## Emulator Run and Debug (No Hardware)

Run a headless smoke test:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\run-emulator.ps1 -Preset emulator-debug -Board qemu-stm32vldiscovery -DurationSeconds 3
```

Start a QEMU GDB server for live debugging:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\debug-qemu.ps1 -Preset emulator-debug -Board qemu-stm32vldiscovery -Port 3333
```

## Debug

Use Windsurf `Run and Debug` with:

- `Debug Firmware (LLDB + pyOCD)` (recommended)
- `Debug Firmware (LLDB + QEMU)` (hardwareless)
- `Debug Firmware (LLDB + OpenOCD)` launch config

Both flows start a GDB server task, then LLDB connects on port `3333`.

## CI Checks

Local CI-style validation:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\ci-check.ps1
```

Hosted CI:

- `.github/workflows/software-ci.yml` runs the same checks on `push` and `pull_request`.

## Supported Targets

- Default board profile: `stm32f407g-discovery`
- MCU target: `STM32F407VG`
- Emulator board profile: `qemu-stm32vldiscovery`
- Build presets: `embedded-debug`, `embedded-release`

To add a real board:

1. Copy `boards/stm32f407g-discovery` to `boards/<your-board>`.
2. Replace linker script and `board.json`/`board.cmake` values.
3. Update OpenOCD config if required by your probe/interface.
3. Build with `-Board <your-board>` in `scripts/configure.ps1`.
