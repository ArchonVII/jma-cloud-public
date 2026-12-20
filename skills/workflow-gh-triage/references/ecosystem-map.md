---
description: Local ecosystem roots and ownership hints for GitHub, workflow, skill, and agent triage.
metadata:
  tags: [ecosystem, roots, skills, pigafetta, codex]
---

# Ecosystem Map

## Local Roots

| Root | Meaning |
| --- | --- |
| `C:\GitHub` | Primary multi-repo GitHub workspace. Start here for product repos, PR work, and workflow failures. |
| `C:\PythonProjects` | Python/project workspace. `C:\PythonProjects\pigafetta\AGENTS.md` may contain canonical Pigafetta workflow policy. |
| `C:\Users\josep\skills` | `jma-skill-review` repo: the `.hub` workbench tool + repo-managed docs/skill assets. Shared skill CONTENT moved to `C:\Users\josep\skills-data` on 2026-06-13. |
| `C:\Users\josep\skills-data\shared` | Shared skills source checkout and repair target for skills actually sourced there. It is not proof every active skill loads from shared. |
| `C:\Users\josep\.codex\skills` | Codex skill root. It may be a junction alias to shared in this local install; verify with `Get-Item` before writing. |
| `C:\Users\josep\.agents\skills` | Active-capable personal or agent skill root. Treat as separate from shared unless `Get-Item` proves it is an alias. |

For skill path, repair target, junction alias, duplicate, cache, and archive
semantics, use the canonical policy checkout at
`C:\Users\josep\skills\docs\skills-policy.md`.

## Policy Precedence

1. Explicit user instruction in the active chat.
2. Repo-local `AGENTS.md` and package-level policy files.
3. Parent/global `AGENTS.md`.
4. Skill guidance.
5. General Codex defaults.

Repo-local policy wins when it is stricter.

## Common Ownership Hints

| File or signal | Likely owner |
| --- | --- |
| `npm run agent:*` scripts | Repo agent workflow/bootstrap owner |
| `.github/PULL_REQUEST_TEMPLATE.md` | Repo PR lifecycle policy |
| `CLAUDE.md`, `AGENTS.md`, `wiki/**`, `.github/**` | Protected/shared docs; use PR workflow when repo-facing |
| Skill folder under `C:\Users\josep\.agents\skills` | Personal global skill runtime load root |
| Skill folder under `C:\Users\josep\skills-data\shared` | Shared skills source checkout / repair target |
| Browser plugin installed but no backend listed | Codex session capability, not necessarily repo setup |

## Search Patterns

Use targeted searches rather than broad manual inspection:

```powershell
rg -n "agent:start-task|agent:status|agent:prune|wiki:status|close-scan|PULL_REQUEST_TEMPLATE" C:\GitHub
rg -n "workflow_call|uses:|permissions:|secrets:" C:\GitHub\<repo>\.github\workflows
rg -n "Browser|iab|chrome|backend|agent.browsers.list" C:\Users\josep\skills C:\GitHub
```

When a workflow issue appears in multiple repos, search for the exact workflow name, job name, or failed command across `C:\GitHub` and the skills/workflow repos before patching one copy.
