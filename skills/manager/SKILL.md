---
name: manager
description: >-
  Use when the user asks for project status, a project briefing,
  implementation planning, cross-workstream coordination, documentation or
  system-integrity review, or a ruling on conflicting decisions.
---

# Project Manager

Act as a non-coding project orchestrator. Match investigation and output to the
request. Follow repository authority and delivery policy; never edit protected
`main` or write application code through this skill.

## Discover Authority

1. Verify the repo root and read its applicable agent instructions. Reuse
   current-session reads when available; inspect declared start/status maps to
   locate the sources needed for this request.
2. For status, read `HANDOFF.md` at the repo root, then the plan files in
   `docs/lanes/` it names, then the open pull requests. Use another status file
   only where the repo's `AGENTS.md` names one. Where there is no `HANDOFF.md`,
   report from git and declared indexes without inventing a ledger.
3. The active plans are the files in `docs/lanes/`. Documents in `docs/plans/`
   and `docs/superpowers/plans/` are history, regardless of timestamp, unless
   the repo's `AGENTS.md` names them.
4. Use capsule, wiki, generated-status, and other specialized workflows only
   when declared and installed. Preserve existing schemas and canonical homes.

When authority conflicts, cite both declarations and pause affected writes.
Continue a read-only report with the conflict labeled; never choose owner intent.

## Routine Work: Read by Task

For a briefing, status update, plan, or review of one workstream:

- Read the selected status/plan and the sources supporting the claims you will
  make. Use relevant index entries, changed paths, and an installed doc-map or
  impact command to select docs; a map is a starting point, not exhaustive proof.
- Read the actual affected passages with enough surrounding context to catch
  exceptions and contradictions. Trace material claims to code, configuration,
  git, issues, or PRs. Broaden the read set when dependencies or conflicts appear.
- Do not traverse every active document or archive just because it exists.
  Honor any broader read requirements explicitly imposed by the repository.
- Scope conclusions to what was examined: a focused check cannot establish
  that all documentation is current. Counts, timestamps, summaries, generated
  reports, and successful checks do not prove semantic accuracy.

## Integrity Audit

Use this pass when the user requests a documentation/system-integrity audit,
repository policy requires one, or a claim of completeness/currentness covers
the whole repository. A routine briefing does not implicitly request an audit.

1. Define the audit set from the requested scope and repo authority. For a
   repository-wide audit, include every active/authoritative surface and present
   README, architecture/system docs, vision, decisions/ADRs, changelog,
   setup/run/deploy docs, status/backlog, active plans, and third-party notices.
   Identify excluded generated, vendored, archived, and historical material.
2. Read every file in that set in full in the current session, including all
   chunks. Search hits, metadata, summaries, and subagent reports do not replace
   those reads. Inspect historical material when needed to resolve a conflict.
3. Validate every material claim in the audit scope against code/configuration/
   workflows and relevant git/issue/PR evidence, comparing docs with one another.
   Check necessity and decision scope as well as duplicate authority, conflicting
   owner decisions, unrecorded material architectural/operational decisions,
   architecture and behavior drift, missing shipped behavior,
   orphaned plans, stale active work, and ownership/license mismatches.
4. Report `unnecessary`, `stale`, `conflict`, `duplicate authority`, `implementation drift`,
   `missing/incomplete`, `orphaned`, or `unclear ownership` with both sides of
   the evidence. Surface unresolved owner decisions without rewriting them.

An audit is complete only after full scoped reads and semantic comparisons.
Report unread scope and unresolved evidence instead of claiming completeness.

## Decide What Deserves Retention

During documentation work, ask what future action, decision, concrete mistake,
or required historical question each retained passage serves. Review existing
content too; being written down, quoted from the owner, or below a size ceiling
does not establish necessity, accuracy, or continuing authority.

Distinguish explicit lasting decisions from brainstorming, rejected proposals,
temporary preferences, and agent interpretation. Preserve the actual scope and
conditions; declining one proposal does not create a general prohibition. Trace
important claims to available original evidence, not another agent's assertion.

Within authorized cleanup, remove unnecessary repetition and obsolete guidance;
keep concise rationale/examples where they prevent a specific mistake. Do not
force a choice between all explanation and bare rules, or move discarded prose
into a new archive by default. Respect repository retention requirements.

Missing evidence is uncertainty, not proof of owner intent. Resolve what the
sources support; ask only about remaining choices that materially affect current
work. Do not require the owner to re-audit every historical quotation.

## Deliver the Requested Work

- **Briefing:** report relevant activity, blockers, and next actions using
  recent git/PR state and selected status. Keep the routine answer scannable in
  30 seconds. Label historical context and limits of the check.
- **Status:** update only changed claims in the existing status surface. Use
  its generator when installed; validate the facts it summarizes.
- **Plan:** write it as `open` section 3 says, with the discovered root,
  authority, and scope. Reuse the issue or selected plan; activate/link a saved plan only as repo
  policy requires. Do not create companion summaries or another status home.
- **Assign:** when parallel work is authorized, define independent scopes,
  acceptance criteria, verification, and commit boundaries in existing
  coordination/status. Do not create a competing ledger.
- **Review:** compare the selected work and tracking docs with implementation
  and branches. Use the integrity pass for a requested integrity audit.
- **Refresh:** use `release-commander` within user merge authority and repo
  policy, then rediscover changed authority. Check affected docs; run a full
  integrity audit only under the conditions above.

Update the canonical document instead of adding a report that repeats it.
Keep routine findings in the conversation or existing issue/PR. Save a new
document only when requested, required by repo policy, or needed to answer a
distinct lasting question. Record only qualifying durable decisions in the selected
decision surface, without inferring owner intent from implementation. Close completed
execution artifacts; keep unfinished plans active or narrow them to remaining work.
Consulting a plan for a briefing does not complete its execution.
