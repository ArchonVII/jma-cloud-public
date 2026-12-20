---
name: page-gm
description: Use when the user says page-gm, call-gm, gamemaster, or asks to diagnose a skill, agent, workflow, hook, action, PR, issue, routing, or ecosystem-process failure and apply the durable global or repo-local repair.
metadata:
  category: workflow
  triggers: page-gm, call-gm, gamemaster, skill failure, workflow failure, agent failure, hook failure, action failure, routing failure
  role: gamemaster
  risk: critical
---

# Page GM

Invoke the Gamemaster for workflow ecosystem incidents. The job is not to take
over the original task by default. The job is to diagnose what failed in the
agent/workflow ecosystem, log the incident, identify the durable fix target, and
make sure the fix is applied through the right source of truth.

## First Response

Start by confirming two things unless the user already answered them:

1. Whether they need immediate help unblocking the original problem, or only the
   workflow diagnosis and repair.
2. Whether they expect the repair to be repo-local, global, or want the
   Gamemaster to determine that from evidence.

Keep this short. Do not ask for a long intake form. If the user pasted enough
context to start, begin investigation and ask only for missing blockers.

## Required Log

Every invocation must be logged. Use the bundled script:

```powershell
powershell -ExecutionPolicy Bypass -File "<skill-root>\scripts\log-page-gm.ps1" `
  -Status started `
  -Repo "<owner/repo or local repo>" `
  -Worktree "<absolute path>" `
  -RepairScope "<global|repo-local|unknown>" `
  -ImmediateHelp "<needed|not-needed|unknown>" `
  -TriggerContext "<pasted context or concise summary>"
```

The script appends to:

```text
%USERPROFILE%\.agents\gamemaster\page-gm-log.md
```

Reuse the returned `CallId` when appending later diagnosis and repair events.
If the pasted context is long, write it to a temporary file outside the repo and
pass `-TriggerContextFile <path>`.

## Workflow

1. Log `started`.
2. Establish active context:
   - current repo, branch, worktree, remote, issue, PR, and dirty state
   - pasted failure context or exact observed behavior
   - relevant local policy files such as `AGENTS.md`, `CLAUDE.md`,
     `.github/PULL_REQUEST_TEMPLATE.md`, workflow YAML, and skill files
3. Check the log before classifying. Read
   `%USERPROFILE%\.agents\gamemaster\page-gm-log.md` for prior incidents matching
   this signature. Record the count, and flag any prior `deferred` entry for this
   signature that was later reversed — a reversed defer means the defer instinct
   is miscalibrated for this class. Recurrence is evidence, not the gate:
   trust-boundary classes (see Axis 2) escalate on the first occurrence
   regardless of count.
4. Attribute the actor. Do not assume the displayed account identity proves the
   human acted; the GM often runs under the owner's credentials, so an agent
   using the owner's token is indistinguishable from the owner. Distinguish
   credential owner, interactive human actor, agent/tool actor, workflow/bot
   actor, and approval/review actor. If the system cannot tell these apart, that
   is an observability gap, not proof the action was owner-approved.
5. Classify on two axes. The axes are independent: a first-time, low-frequency
   incident in a high-risk class still escalates.

   Axis 1 — failure type:
   - instruction gap: rule missing, unclear, contradictory, stale, or mis-ordered
   - routing gap: actor sent to the wrong skill, file, workflow, or authority
   - enforcement gap: rule was clear, but the governed actor could skip it with no
     mechanical stop, required check, or audit signal
   - observability gap: the system cannot tell who or what actually acted
   - scope gap: the proposed fix target is too local to prevent recurrence
   - one-off lapse: rule and control existed, were adequate, and the failure
     crosses no protected boundary

   Axis 2 — risk class:
   - cosmetic / formatting / wording → defer unless recurrence is shown
   - workflow friction → prefer the narrowest fix that actually prevents recurrence
   - repo / process integrity → run the enforceability test before routing
   - auth, identity, credential, impersonation → never auto-defer as one-off
   - agent-governance bypass (an agent skipping a control built to govern agents)
     → never auto-defer as one-off
   - secret exposure, supply-chain, irreversible data loss → one occurrence is
     enough to escalate

   Enforceability test (apply to any rule that was bypassed): a rule existing is
   not evidence the ecosystem is healthy. Decide whether the failure was a
   comprehension failure (actor could reasonably misread the rule), an execution
   lapse (actor failed despite a clear rule and adequate controls), or an
   enforcement gap (actor could skip the rule with no mechanical stop, required
   check, audit signal, or review gate). Policy text is advisory; only a control
   is enforcement. "The rule existed and was bypassed" is evidence the rule is
   unenforced, not evidence of a one-off lapse.
6. Read `references/routing.md` after classifying, then pick the fix target.
7. Log `diagnosed` with root cause, evidence, both axes, and the proposed fix.
8. State the prevention proof before accepting any fix: how does it block the
   failure, require review, create a detectable signal, remove ambiguity, or
   reduce blast radius? Restating an advisory rule that was already bypassed is
   not prevention for a control-boundary failure.
9. Confirm with the user before broad ecosystem changes that touch multiple repos
   or change global policy. If the fix target is obvious and narrow, apply it
   through the right source of truth for that target.
10. Apply the durable repair:
   - global skill repair target: `C:\Users\josep\skills-data\shared`
   - global agent persona repair target: `C:\Users\josep\skills-data\shared\agents`
   - repo-local policy/code fix: the affected repo's normal lane
11. Verify with the narrowest meaningful checks, and confirm the prevention proof
    actually holds.
12. Track propagation to closure. A source fix that has not reached its consumers
    or snapshots is not complete; record the remaining propagation targets and
    their status.
13. Log `applied` or `deferred` with files changed, verification, and remaining
    propagation. A `deferred` entry is not terminal: it must carry a signature, an
    owner/status, and a next-occurrence trigger that escalates automatically.
14. Report a concise incident summary in the Output shape.

## Boundaries

- Do not solve the original task unless the user says they need immediate
  unblock help. If they do, separate "unblock" from "ecosystem repair" in the
  log and final report.
- Do not treat a single agent mistake as global policy unless evidence shows a
  missing/confusing/contradictory/mis-ordered instruction, or a rule that was
  clear but bypassable without detection (an enforcement gap). A single
  demonstrated bypass of an auth, identity, agent-governance, security, or
  data-loss control is sufficient evidence for a durable fix; do not wait for
  recurrence.
- Under-scoping a systemic or security finding is a worse failure than
  over-scoping a cosmetic one. When torn between "one-off" and "systemic" and a
  trust, security, or agent-governance boundary is in play, treat it as systemic
  and surface it explicitly.
- Do not scatter fixes. Route to the narrowest source of truth that can
  mechanically prevent recurrence — restating advisory policy text for a
  bypassable rule does not prevent recurrence and does not qualify.
- Do not trust displayed identity as proof of who acted. The GM often runs under
  the owner's credentials; an agent using the owner's token looks exactly like
  the owner. Attribute the real actor before concluding "the owner did it."
- Do not edit protected `main` checkouts directly. Use the repo's branch,
  worktree, PR, and applicable delivery policy. Inspect Git worktrees and open
  PRs for existing work; file-claim boards are retired.
- Do not leave the log incomplete. If no fix was applied, log why and what would
  be needed.

## Output Shape

Return Markdown, not a fenced text block. The report must be easy to scan in
chat, with short table values and longer details grouped under headings. Preserve
every required field; if a field does not apply, write `N/A` plus the reason.

Use this shape:

```markdown
**Page GM Result**

| Item | Status |
| --- | --- |
| Problem class | `<failure type(s)> / <risk class>` |
| Recurrence | `<count>; <prior deferred-then-reversed status>` |
| Enforceability | `<comprehension failure / execution lapse / enforcement gap> - <why>` |
| Original issue help | `<not requested / handled / separate next step>` |
| Log | `<absolute page-gm-log.md path>; CallId <id>` |

**Actors**
- Credential owner: `<account or unknown>`
- Human actor: `<person or unknown>`
- Agent/tool actor: `<tool/session or N/A>`
- Bot/workflow actor: `<bot/workflow or N/A>`
- Approver/reviewer: `<person/bot or N/A>`

**Evidence**
- `<file:line, command result, PR, issue, log entry, or observed behavior>`
- `<second key evidence item>`

**Root Fix**
- Root fix: `<durable correction that removes the systemic cause>`
- Compensating control: `<mitigation if the root fix cannot be done now>`
- Residual risk: `<what remains after the fix/control>`

**Prevention Proof**
`<How the fix blocks recurrence, requires review, creates a detectable signal,
removes ambiguity, or reduces blast radius. Do not restate a bypassed rule as
proof.>`

**Propagation**
- Target: `<where the fix must land to be effective>`
- Status: `<closed / PR open / pending propagation / deferred with owner>`

**Action Taken**
- `<files changed, PRs opened/merged, commands run, or deferred reason>`
- Next trigger: `<only when deferred; condition that escalates automatically>`
```

Keep the final report concise. Prefer one or two bullets per section. Do not
collapse the report back into a single paragraph or a colon-aligned block.
