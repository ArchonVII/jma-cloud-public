---
name: close
description: "Use when an authorized change is ready for delivery, a PR needs review readiness, the user asks to ship or merge, or a work lane needs finishing."
metadata:
  triggers: finish work, ready for review, close, ship, land, merge
  category: delivery
  risk: critical
---

# Close

Complete one lane through its repository's delivery workflow. Load this skill
when the task reaches delivery; the owner need not request a slash command.
For cross-lane release sequencing, use `release-commander` when applicable.

## Determine the authorized endpoint

- **Review:** finish the change, verification, docs, commit/push, and PR readiness.
  This is the endpoint when implementation is authorized but merging is not.
- **Ship:** continue through required review/checks, merge, local activation, and
  cleanup when the owner has authorized shipping or merging this work. Reuse
  authorization already given; no phrase-specific reconfirmation is needed.

Announce the endpoint briefly. Automatic skill selection does not expand merge,
deployment, destructive-action, or cross-repository authority. A request to pause
uses the owner's handoff-readiness and existing lane-document rules; it does not
authorize shipping.

## 1. Reconcile the lane

Reuse open's delivery contract and inspect current Git/PR state. Verify the
repository, branch, worktree, change scope, and actual PR head. Preserve unrelated
work. A branch whose PR is merged or closed is retired; use a fresh lane for
follow-up changes. If setup is missing, load `open` and recover only the missing
steps in the existing valid lane.

Follow repo-defined maintenance exceptions only within their exact scope.
Use the project's existing issue and its plan file in `docs/lanes/`. An issue is required only
when the owner's or repository's policy requires it.

## 2. Finish implementation and review

Finish the acceptance criteria, and the docs the repo's `AGENTS.md` says change
with the code, in the same change. Record decisions in the repo's decision log.
Keep the work's plan file in `docs/lanes/` current: close completed work, narrow
remaining scope honestly, and move lasting facts to the files that own them (the
repo's `AGENTS.md`, its reference docs, its decision log) before deleting a
finished plan file. Independent later phases
may remain; required corrections to this outcome may not be silently deferred.

The review of a code or behavioral change is the one the machine-wide rules
name: on the owner's PC the other model's (`shared-agents.md` rule 9), in a cloud
session GitHub's Codex review. `code-reviewer` is your own check of the actual
diff against the originating requirement, on standards and spec; it comes before
that review and does not replace it. Skills,
prompts, policies, and workflow configuration can change behavior even when
written as Markdown. Only purely editorial changes use focused semantic/link
checks without a behavioral review. Reuse a current review of the same diff; inspect subsequent changes
for what invalidates it. Handle findings as `orchestrator-rules.md`, "Questions
and owner attention", says for a blocking and a non-blocking one, and use
`systematic-debugging` when a failure needs diagnosis. Do not reinstall
unavailable specialist skills.

## 3. Verify proportionally

Load `verification-before-completion` and check what supports each completion
claim. Run focused local checks needed to implement the change, diagnose a
finding, or verify a changed behavior. Required GitHub CI is the sole required
full-suite run for the final PR head. Do not repeat it locally for delivery or
review ceremony, or rerun checks solely because bookkeeping changed.

Preserve repository-required gates and inspect their actual commands. If a repo
exposes a close scan or delivery guard, follow its contract and bind evidence to
the correct revision; do not invent one for repos that lack it. Never bypass
protections. Report tests not run and evidence gaps accurately.

## 4. Commit, publish, and reconcile checks

Use `jma-commit` for selective staging. Read the full committed PR template or
the repo helper's output before writing the body. Describe the resulting
behavior, verification, meaningful risks, issue/plan links, and required sections.
Use a body file or structured tool argument; do not build shell text from prose.

Run applicable repo guards and push. Inspect mergeability before waiting for
checks. Resolve conflicts first; then inspect required checks by name for the
pushed SHA. Missing required checks are not a pass. Read the concrete failing
job or provider diagnostic before retrying or changing PR state. Repeat checks
only when the change or finding warrants it.

Before a merge-readiness claim, inspect required review decisions, requested
reviewers, change requests, unresolved blocking threads, and required provider
checks according to repository policy. Wait for the review
section 2 names as its rule says. Handle existing advisory comments, but do not
invent a waiting timer or completion sentinel for any other comment-only review.

Mark the PR ready when its applicable readiness requirements are satisfied.
In review mode, stop here and state any remaining required review or CI state;
ready for review is not the same claim as ready to merge.

## 5. Ship and activate, when authorized

Merge only through the repo's authorized merge procedure with required gates
satisfied. Never use admin bypass or a direct default-branch push as a substitute.
After merge, fast-forward the local default checkout without overwriting user
changes or rewriting local commits. If unrelated dirty files prevent this, leave
them intact and report the exact blocker; do not stash another writer's work.

Run the repo-owned activation/build or focused smoke check when the result must
be live locally. Verify that the active runtime actually contains the delivered
change. A remote merge alone does not establish local activation. For visual
work, provide the relevant screenshot and verified preview when applicable.

## 6. Settle and report

Finish this lane's own tools, writers, and background operations before recording
the final checkpoint. Use the repo-owned cleanup tool; preserve other writers'
work and shared services. Verify paths and operate outside a worktree before
removing it. If another process pins it, report cleanup as pending instead of
killing unrelated processes or forcing removal.

Report the concrete outcome and clickable PR/file links, verification and
remaining gaps, merge state, local activation when applicable, and pending
cleanup. Keep questions separate and follow the owner's question workflow.
Do not make the owner call another skill to finish already-authorized work.
