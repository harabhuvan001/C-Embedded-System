# Daily Workflow

## 1. Configure

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\configure.ps1 -Preset embedded-debug
```

## 2. Build

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build.ps1 -Preset embedded-debug
```

## 3. Hardwareless Emulator Validation

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build.ps1 -Preset emulator-debug -Board qemu-stm32vldiscovery
powershell -ExecutionPolicy Bypass -File .\scripts\run-emulator.ps1 -Preset emulator-debug -Board qemu-stm32vldiscovery -DurationSeconds 3
```

## 4. Hardware Flash (when board is connected)

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\probe-check.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\flash.ps1 -Preset embedded-debug -Backend pyocd
```

## 5. Debug

In Windsurf, run either:

- `Debug Firmware (LLDB + QEMU)` for hardwareless debugging.
- `Debug Firmware (LLDB + pyOCD)` for real hardware debugging.

## 6. CI-style Check

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\ci-check.ps1
```

## Notes

- Keep generated artifacts inside `build/`.
- Keep board-specific settings in `boards/<board>/`.
- Commit only source/config/docs (no binaries).
