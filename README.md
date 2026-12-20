# jma-cloud-public

A generated, read-only copy of agent rules and skills, published so that Claude
cloud sessions can download them when a machine is built.

Do not edit anything here: every file is overwritten from its source.

| File | What it is | Source |
| --- | --- | --- |
| `claude-cloud.md` | The machine-wide rules a cloud session loads as `~/.claude/CLAUDE.md` | `ArchonVII/jma-skill-review`: `docs/orchestrator-rules.md`, `docs/all-agent-rules.md`, `docs/global/claude-only.md`, `docs/global/cloud-notes.md` |
| `skills/` | The shared skills a cloud session loads from `~/.claude/skills/` | `ArchonVII/jma-skills-data`: `shared/` |
| `skills.txt` | The names of the skills published here | |
| `skills.tar.gz` | `skills/` as one file, for download | |
| `THIRD-PARTY-NOTICES.md` | Notices for adapted third-party material | `ArchonVII/jma-skills-data`: `docs/third-party-notices.md` |

Paths that start `C:\` in these files belong to the owner's PC and do not
exist on a cloud machine.
