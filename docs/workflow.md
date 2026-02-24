# Daily Workflow

## 1. Configure

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\configure.ps1 -Preset embedded-debug
```

## 2. Build

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build.ps1 -Preset embedded-debug
```

## 3. Flash

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\flash.ps1 -Preset embedded-debug
```

## 4. Debug

In Windsurf, run `Debug Firmware (LLDB + OpenOCD)` from `launch.json`.

## Notes

- Keep generated artifacts inside `build/`.
- Keep board-specific settings in `boards/<board>/`.
- Commit only source/config/docs (no binaries).
