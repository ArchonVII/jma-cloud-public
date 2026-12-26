---
name: open
description: "Use when starting a repository change, resuming implementation, planning repo-facing work, picking an issue, or breaking a large feature into deliverable pieces."
argument-hint: "[issue, task, plan, triage, or PRD]"
metadata:
  category: workflow
  triggers: start work, implement, quick fix, plan, triage, PRD
---

# Open

Establish the repository's work and delivery contract, then continue the user's
task. Use existing authorization and answers. Scale planning to uncertainty and
consequence; a small fix does not need a new specification.

## 1. Resume the actual state

Read the repository's `AGENTS.md`, any other instruction file that applies (an
`AGENTS.md` or `CLAUDE.md` of a folder above it or of the folder being worked
in), the work's plan file in `docs/lanes/`, the repo's decision log, and the
supplied
issue/PR including material comments. Check the owner inbox once according to
the owner's workflow. Reuse a fresh result already in context.

Inspect Git status, worktrees, and open PRs. Preserve unrelated changes. An
existing branch with a merged or closed PR is retired; start follow-up work
from fresh origin/default-branch instead of reusing it. An open PR is evidence
of existing work, not authorization to overwrite it.

For a read-only answer or conversation-only plan, skip branch, worktree, and PR
setup; still use the routing table in section 3 to select and apply the relevant
method. When picking work, report actionable issues and blockers;
ask for a choice only if the user hasn't already supplied a priority.

## 2. Resolve repository delivery requirements

Read the applicable branch/worktree policy, committed PR and issue templates
(including an organization default when applicable), focused check commands,
required CI, changelog rules, the docs the repo's `AGENTS.md` says change with
the code, and cleanup command. Discover
actual capabilities instead of assuming npm, GitHub, a specific hook, or a gate.

A repo's rules live in `AGENTS.md`, which Codex and Claude both load;
`CLAUDE.md` is the one line `@AGENTS.md`, then any Claude-only lines. A new
repo gets this pair in its first commit.

Keep the requirements in the work's plan file in `docs/lanes/` or the PR body.
An issue being worked has one plan file there
(`C:\Users\josep\skills\docs\orchestrator-rules.md`, "Handoffs and
plans"). For a no-issue change, the PR body is the record unless
the repo's `AGENTS.md` names another file; create no second ledger merely for
this skill. Reuse facts recorded earlier in this session.

Use an existing issue when relevant. Create an issue only when required by the
repo or the owner's issue policy, such as deferred or multi-PR work. Group
related work into a coherent PR; an issue is not a mandatory ticket for every edit.

Establish the required branch/worktree before writing repository artifacts.
Prefer the repo's bootstrap and teardown tools. If no bootstrap exists, use Git
worktree/branch operations from fresh origin/default-branch with the repo's
naming convention. Honor an explicit repo-defined maintenance exception within
its exact scope.

## 3. Select and load the needed skills automatically

This table owns workflow routing. Read the selected skill body from the active
registry and apply it; naming a skill in the response is not using it. No slash
command or additional owner permission is needed to load a relevant skill.

| Work encountered | Load and apply |
| --- | --- |
| Domain terms or business relationships determine behavior | `domain-modeling`, including during an otherwise settled implementation |
| A cheap experiment would settle a design question | `prototype` |
| A bug, failing test, or performance regression needs diagnosis | `systematic-debugging` before choosing a fix |
| A bug fix needs a test, or behavior that already works could later break without anyone seeing it (physics, saves and loads, data formats, shared code paths) | `test-driven-development`; use the existing test harness |
| Code or behavioral changes are ready to review | `code-reviewer` for your own check; the review itself is the one `close` section 2 names |
| A result is about to be described as fixed, complete, or passing | `verification-before-completion` |
| The authorized change is ready for delivery | `close` automatically |

Load only applicable routes, when needed. Small text/format changes need no
design interview or new tests. Do not make the owner choose the workflow or
remember specialist names. For a missing skill, use the relevant method directly
and report any material limitation; do not invent a Skill API or install packages
as a prerequisite. Specialist methods live in their skills, not in this table.

Four cases have no skill and are handled here:

- **A material choice is unresolved.** Separate facts to investigate from
  choices the owner needs to make, and research the facts. Ask first the
  question whose answer determines the rest, with the alternatives, tradeoffs
  and a recommended answer, through the owner's question channel. In the
  work's plan file, distinguish accepted decisions, proposals, discovered
  facts, and still-open questions.
- **Something custom is about to be designed** (a system, pipeline, format or
  workaround, not a routine fix). First find how it is normally done: the
  official documentation for the version in use, published practice, a tool or
  library that exists. Use that where it meets the need. Otherwise the plan
  file or PR body names the sources read and the gap that needs custom work.
- **The owner is to judge several points** (findings, proposed changes,
  mockups, questions). Put them on the [review page](references/review-page.md),
  one point per row.
- **Understood multi-step work needs sequencing.** Write the plan in the
  work's plan file in `docs/lanes/`, never a second file. Preserve the repo's plan
  schema; otherwise give the steps in dependency order, each naming the
  existing code it reuses and its estimated size, then the plan's
  verification, with planned checks kept apart from results. Above
  the design threshold, the design and its `design-review` come first
  (`C:\Users\josep\skills\docs\shared-agents.md` rule 23).

## 4. Make the first meaningful checkpoint

For a normal PR lane, create a substantive checkpoint: a needed plan, or
the smallest slice that works in the running product (for work nobody runs, such
as a library or a policy, through its real caller or command). Use `jma-commit`
for selective staging. Push and open the draft PR from the actual template before
continuing the remaining implementation. Do not manufacture a document or empty
commit just to obtain a PR number. Follow a repo's explicit alternate delivery
path when applicable.

Describe the outcome, known scope, and remaining verification honestly. Link the
existing issue and the plan file when present. Keep the PR body, and the docs
the repo's `AGENTS.md` says change with the code, current as the implementation
advances. Opening is complete when the scope,
working location, delivery requirements, and first checkpoint are established;
do not repeat setup in a resumed session.

## 5. Continue through the authorized outcome

Implement in meaningful verifiable units. Keep required corrections with the
outcome they serve; do not defer them to surprise follow-up work to call this
slice done. Independent later outcomes or explicit delivery phases may remain
separate. Resolve actual blockers without expanding into unrelated cleanup.

For multi-PR decomposition, read [PRD breakdown](references/prd-breakdown.md).
When implementation and relevant docs are ready, load close automatically.
User authorization controls whether delivery ends at review or includes merge.
