---
name: shmirre
description: Start, stop, or check a local Windows background keep-awake helper that sends the inert F15 virtual key once per minute. Use when the user explicitly asks to keep their Windows session active, run Shmirre, stop Shmirre, or inspect whether Shmirre is running.
---

# Shmirre

Manage the bundled `scripts/shmirre.ps1` helper. It runs as a hidden PowerShell process and emits the rarely used F15 virtual key every 60 seconds.

## Actions

Run commands from this skill directory:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File scripts/shmirre.ps1 start
pwsh -NoProfile -ExecutionPolicy Bypass -File scripts/shmirre.ps1 status
pwsh -NoProfile -ExecutionPolicy Bypass -File scripts/shmirre.ps1 stop
```

If `pwsh` is unavailable, use `powershell.exe` with the same arguments.

## Operating rules

- Start the helper only when the user explicitly requests it.
- Use `status` before `start`; the script also prevents duplicate workers.
- Report the process ID after a successful start.
- Use `stop` when the user asks to stop or disable Shmirre.
- Do not configure startup persistence, a scheduled task, or a Windows service unless the user explicitly requests it.
- Explain that F15 is normally inert but can theoretically be bound by specialized software.
