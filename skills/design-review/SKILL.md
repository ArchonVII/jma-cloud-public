---
name: design-review
description: "Use when a design or plan above the design threshold needs review before briefs go out, or when writing the pre-merge review prompt, to check reuse, scope, size, separation of concerns, duplication, naming, and data and state."
---
# Design Review

A second-model review of how a change is shaped, not whether it works (the
correctness review is `shared-agents.md` rule 9). It runs on a design before
any brief (rule 23) and as the second section of the one pre-merge review.

## Who runs it

The other model reviews:

- **Claude orchestrator:** `mcp__codex__review` with `prompt` and
  `workingDirectory` only. The prompt names the design file or the branch,
  then carries the checklist below word for word (`shared-agents.md` rule 9).
- **Codex orchestrator:** from the repo root, run
  `claude -p --agent design-reviewer --model claude-opus-5-5 --effort medium --settings '{"claudeMdExcludes":["C:/Users/josep/.claude/CLAUDE.md"]}' "<prompt>"`,
  for the design and for the one pre-merge review alike. The `--settings`
  part keeps the owner's global instructions out: `--agent` ignores the
  agent's `omitClaudeMd` (owner, 2026-10-29: workers skip them). The prompt names the
  design file or the branch, and the base commit; a pre-merge prompt carries
  rule 9's correctness section first.

The reviewer reads the repo's `AGENTS.md`, the design or diff, and the existing
code each finding cites. It edits nothing.

## Checklist

For each item, a finding or "none":

1. **Reuse.** Does the change build something an existing module, script,
   tool or library already does? Name the existing one (file -> function).
   Check the repo's tool index (such as `TOOLS.md`) and grep for the job, not
   only the name.
2. **Size.** Does the estimated or actual diff fit the outcome? Name the parts
   that need not exist for the outcome to hold.
3. **YAGNI.** Options, layers, parameters or generality nothing in the
   outcome uses; a rule, branch or test for a state nothing in the product
   produces.
4. **Separation of concerns.** Does each changed unit do one job, and does the
   change put a job in a module the repo assigns elsewhere? Use the boundaries
   the repo declares (its `AGENTS.md`, plan or architecture doc); don't invent
   new ones. The design's own module list is what is under review, not the
   standard. Name the declared layer each new unit belongs to; a unit holding
   two, such as input, state and rendering in one class, is a finding. So is
   code later work will build on that sits outside those boundaries under a
   label such as prototype. A repo that declares no boundaries is a
   pre-existing finding.
5. **Duplication.** Logic, constants or rules written in more than one place,
   new or already present beside the change.
6. **Scope.** Refactoring, renames or cleanup the outcome doesn't need, and
   anything outside the brief's CHANGE list.
7. **Names and comments.** A name that says something other than what the
   code does; a comment that restates the code or tells how it came to be
   (`all-agent-rules.md`, "Working"), or is missing where the code can't
   explain itself.
8. **Data and state.** Items 1-7 keep a change small; this one asks whether
   it is shaped right. Is outside data (a file, the network, CLI arguments,
   config, another process) parsed and checked once where it enters, so the
   code inside can trust what it holds? Can a type or structure hold a state
   the rules forbid? Is a rule buried in I/O or framework code where a pure
   function would carry it? Does an operation that can be retried or
   interrupted end in the same state when run again? Does any mutable state
   have more than one writer? Does a new requirement arrive as a flag or
   special case beside a structure that could be reshaped to hold it? Name
   the entry point, type, operation or writer, and propose the smallest
   reshaping that removes the problem, not a rewrite.
9. **Test tooling.** Does product code carry a mode, flag, rule or shape that
   exists only so a test, capture or agent-made harness works? The harness
   drives the product through the entry points its callers use. A seam the
   product needs anyway, such as an injected clock or a typed action, is not
   one. Name the product code and the harness it serves.

## Findings

Each finding follows the order in
`C:\Users\josep\skills\docs\all-agent-rules.md`, "Findings". It adds the
item number at the start, the existing code it duplicates or conflicts with
as part of its evidence, and the smallest change that fixes it before
whether it blocks. Mark pre-existing issues. A finding is
blocking only when it breaks a written repo requirement or one of the
owner's standing rules (quote it, such as "one tool per job"); every other
finding is non-blocking. Findings go to the
orchestrator, who handles a blocking and a non-blocking finding as
`C:\Users\josep\skills\docs\orchestrator-rules.md`, "Questions and owner
attention", says for each, and lists in the PR body which it took, which it
left and which it declined.
