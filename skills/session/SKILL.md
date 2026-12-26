---
name: session
description: "Use when starting or resuming a work session, asking for a session briefing, or pausing or ending a session."
metadata:
  category: workflow
  triggers: session, resume, briefing, pause, wrap up
---

# Session

A thin resume and routing step. The user's request supplies the topic; ask for
one only when there is no actionable topic. Reuse context already read this
session rather than repeat inventory.

## Start or resume

Read the repository's `AGENTS.md`, any other instruction file that applies (an
`AGENTS.md` or `CLAUDE.md` of a folder above it or of the folder being worked
in), and the work's plan file in `docs/lanes/`. Check the
owner inbox once as required by the owner's workflow, and inspect relevant Git
state, worktrees, and open PRs before changing files. Keep unrelated work intact.
Old transcripts and bookmarks are evidence, not competing active plans.

Give a brief state update only when it helps: current task, what is already
done, relevant uncommitted work, and the next action or blocker. Omit empty
checklist fields and a second topic-confirmation question.

For repository changes, load `open` automatically and continue from its first
unfinished step. For a read-only answer, do the requested investigation directly.
Use `manager` when the request itself is a project briefing or status assessment.

## Pause or finish

- When authorized work is complete, load `close` automatically for its authorized
  review or shipping scope. Never make the owner remember to ask for the skill.
- When the owner requests a pause or says "bookmark this", finish running
  operations to a safe checkpoint and update the work's plan file in
  `docs/lanes/` as the owner's handoff rules say
  (`C:\Users\josep\skills\docs\orchestrator-rules.md`, "Durable handoffs and
  plans"). Do not create a separate memory-note workflow.
- For a read-only conversation, report the result; no delivery ceremony is needed.

When a step is finished, and before a session ends, bring the work's plan
file in `docs/lanes/` current; not after each brief, review or answer
(`shared-agents.md` rule 22).
Finish running operations and collect their results before writing `HANDOFF.md`.
Session never duplicates open's setup, close's delivery, or the project's plan.
