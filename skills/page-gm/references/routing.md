# Page GM Routing Reference

Use this after the incident is classified. Route to the smallest source of
truth that can prevent recurrence.

For skill path, repair target, junction alias, duplicate, and archive semantics,
use the canonical policy checkout at
`C:\Users\josep\skills\docs\skills-policy.md`.

## Fix Target Map

| Failure pattern | Primary fix target |
| --- | --- |
| Agent skipped or misread an existing workflow rule | The triggering skill or agent persona |
| Skill text is missing, contradictory, or poorly ordered | Resolve the active skill path first. If the active skill is sourced from shared, patch the repair target at `C:\Users\josep\skills-data\shared\<skill>`. Otherwise patch the source checkout identified by the registry or repair map. |
| Cross-tool persona behavior is wrong | Shared persona repair target: `C:\Users\josep\skills-data\shared\agents\<agent>.md` |
| Repo-local policy is unclear or stricter than global policy | A normal PR in that repo |
| Browser/backend/tool availability confusion | Session capability docs or `browser-backend-check` skill |
| Local auth, CLI, token, or PATH problem | Local environment note; avoid repo PR unless docs are wrong |
| Cosmetic/process one-off: rule was clear, the actor simply slipped, no control was bypassable, no trust/security/data boundary involved | Log it; recommend a re-read. No global change unless the log shows recurrence. |
| A clear rule was bypassable — the governed actor could skip it with no mechanical stop, required check, or audit signal (enforcement gap) | Durable fix at the narrowest layer that *mechanically* prevents it. Restating the policy text does not qualify. Do not wait for recurrence. |
| Auth / identity / credential / impersonation / agent-governance bypass / secret exposure / supply-chain / irreversible data loss | Escalate. One demonstrated occurrence is sufficient; frequency is irrelevant. Never auto-defer as one-off. |

## Risk Class

The fix-target map answers "what kind." This answers "how bad if it recurs,"
which drives escalate-vs-defer independently of frequency.

| Risk class | Routing implication |
| --- | --- |
| Cosmetic / formatting / wording | Defer unless the log shows recurrence |
| Workflow friction | Prefer the narrowest fix that actually prevents recurrence |
| Repo / process integrity | Run the enforceability test before routing |
| Auth / identity / credential / impersonation | Never auto-defer as one-off |
| Agent-governance bypass (agent skips a control built to govern agents) | Never auto-defer as one-off |
| Secret exposure / supply-chain / irreversible data loss | One occurrence is enough to escalate |

## Proof of Prevention

Before accepting any fix, state the prevention mechanism. A fix qualifies only if
it does at least one of: blocks the failure, requires review, creates a
detectable audit signal, removes ambiguity, or reduces blast radius. If the
proposed fix only restates an advisory instruction that was already bypassed, it
does not count as prevention for a control-boundary failure.

For control-boundary incidents, separate the durable correction from the stopgap:

- **Root fix** — removes the systemic cause (e.g. agents use a distinct bot /
  machine-user / GitHub App identity instead of the owner's personal principal).
- **Compensating control** — a mitigation if the root fix cannot land now (e.g. a
  required actor-identity contract plus agent branch naming for known human-agent
  logins).
- **Residual risk** — what remains after the compensating control.
- Do not call the incident closed until the fix covers every affected path. For
  the identity case: PRs, pushes, comments, issues, raw `gh` flows, and consumer
  workflows.

## Canonical Self-Test: human-authenticated agent

A PR opened by an agent using the owner's `gh` credentials shows the owner as
author and `is_bot: false`, on an ordinary `fix/...` branch, so neither author
nor branch identifies it as agent work. Existing role policy only detects agent
work from `agent/` branches, labels, or PR-body markers, so this is invisible.

A correct diagnosis — the bar this skill must hit on the first pass, not after
the user pushes back:

- Failure type: enforcement gap + observability gap
- Risk class: auth / identity / agent-governance → escalate on first occurrence
- Narrow fix (add the login to bot-logins): **insufficient** — fails proof of
  prevention because it ignores branch identity, raw `gh pr ready`, comments,
  issues, and future workflows
- Root fix: credential separation. Compensating control: actor-identity contract

## Evidence Checklist

Gather only what is needed:

- `git status --short --branch`
- `git branch --show-current`
- `git rev-parse --show-toplevel`
- `git worktree list --porcelain`
- `gh pr list --head <branch> --state all --json number,state,url,mergedAt`
- relevant `AGENTS.md`, skill, agent persona, hook, or workflow file
- pasted transcript/error context
- issue/PR/check/run metadata when relevant

## Application Rules

- Prefer a PR in the source-of-truth repo over local ad hoc edits.
- For shared skill changes, create or reuse a narrow issue in
  `ArchonVII/jma-skill-review`, then use a fresh branch/worktree from
  `origin/main`.
- Do not infer a skill's active `SKILL.md` location from the skill name alone.
  A shared repair target is not a runtime loading rule.
- For protected repo docs, obey that repo's issue/branch/worktree/PR policy.
- For broad ecosystem updates, update the source of truth first, then record
  pending propagation through the relevant consumer PRs.
- When the user only wants logging, append a `deferred` log event and stop after
  recommendations.

## Log Completeness

Before final response, confirm the log includes:

- repo/worktree
- trigger context or pasted error
- diagnosis/root cause
- fix target
- action taken or deferred reason
- confirmation where applied, including PR URLs when created
