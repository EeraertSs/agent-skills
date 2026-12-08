# Agent Skills

A collection of skills for Codex and Claude Code.

## Shmirre

Shmirre is a Windows skill for starting, checking, and stopping a background helper that sends an F15 keypress once a minute. It starts only when asked and has no startup configuration.

Install it globally with the Skills CLI:

```powershell
npx skills add EeraertSs/agent-skills --skill shmirre -a codex claude-code -g
```

Ask your agent to check Shmirre's status, start it, or stop it. The helper requires Windows and PowerShell. Software that binds F15 may respond to the generated keypress.
