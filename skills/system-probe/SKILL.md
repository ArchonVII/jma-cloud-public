---
name: system-probe
description: "Use when the current step depends on an unknown or stale local machine fact, such as a command launch path, shell behavior, tool version, runtime alias, host capability, or active port."
metadata:
  category: environment
  triggers: resolve don't assume, launch subprocess, suspended process, which exe, .ps1 vs .cmd shim, npm prefix, profile path, machine context, system facts, what ports, repo location, gpu, is admin, long paths
  role: preflight
  risk: low
---

# System Probe

Resolve the local-machine fact needed for the current step. Reuse an observed
launch recipe or other still-valid result from this session. Probe again when
the environment changed, evidence is stale for the decision, or a failure makes
the earlier result doubtful. Dynamic ports or repository state may need a fresh
check sooner than a known executable path.

## When to run

Before you would otherwise assume any of:

- how a command actually launches (`.exe` direct vs `.ps1` → `pwsh -File` vs `.cmd` → `cmd /c`) — the difference that breaks a suspended/explicit subprocess launch
- a tool version, npm prefix/global root, or where a binary resolves on PATH
- pwsh vs Windows PowerShell 5.1, execution policy, profile path
- OS/CPU/GPU/RAM/disk for compute or visual work
- admin/dev-mode/long-path/symlink ability before an install or symlink op
- where a repo/worktree lives, or whether it's dirty
- active dev ports, or which local helper script already does the thing

Use the narrowest relevant mode. A CLI call does not itself require another
probe when its launch facts are already known.

## Usage

```powershell
# Fast default: cli + tools + paths + shell + capabilities
pwsh -NoProfile -File scripts/probe.ps1

# Just resolve launch recipes for specific commands (compact JSON)
pwsh -NoProfile -File scripts/probe.ps1 -Mode cli -Commands claude,codex,gemini -Json

# Everything, including the heavier opt-in buckets
pwsh -NoProfile -File scripts/probe.ps1 -Mode all -Json
```

## Modes

| Mode | Resolves / wraps | Default? |
| --- | --- | --- |
| `cli` | command → resolved path + kind + **launch recipe** | yes |
| `tools` | versions + npm prefix/global root | yes |
| `paths` | profile/temp/programfiles; CLI skill-root junction targets (live) | yes |
| `shell` | pwsh vs WinPS 5.1, execution policy, Bash on PATH vs Git Bash, recommended launch prefix | yes |
| `capabilities` | index of `~/.claude/scripts` helpers + how to invoke each | yes |
| `repo` | caller repo/worktree plus bounded sibling scan → branch/origin/dirty (counts only) | opt-in |
| `instructions` | AGENTS/CLAUDE/GEMINI/CODEX files from cwd upward (identify only) | opt-in |
| `network` | **wraps** `scan-ports.ps1`; pointer to `session-registry.mjs` | opt-in |
| `host` | OS/arch/CPU/GPU (nvidia-smi VRAM)/RAM/disk | opt-in |
| `permissions` | admin, dev-mode, long-paths, symlink-able, temp/cwd writable | opt-in |
| `all` | every mode | — |

Output is always JSON: indented by default, `-Compress`-style single line with `-Json`.

## Safe by construction

No environment-variable dump, no full process list, no secret/token values.
Credential-bearing tools are reported by presence only.

## Extending

Add a fact by editing `scripts/probe.ps1`. Keep each fact **resolved live or
wrapped from an authoritative tool** — never paste a static value (it will rot,
and a trusted-but-wrong fact is worse than no fact). Cite the source of any
constant in a comment.
