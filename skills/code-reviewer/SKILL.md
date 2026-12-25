---
name: code-reviewer
description: "Use when a code or behavioral diff is ready for review, reviewing a PR or implementation against requirements, or checking for bugs, regressions, scope gaps, and weak tests."
metadata:
  category: review
  triggers: review changes, PR review, specification compliance, regression risk
---

# Review Against the Contract

Review the actual change and the behavior it must deliver. Load this skill
automatically when a behavioral implementation is ready for review; no owner
slash command is required. Repository review requirements remain authoritative.

## Establish the evidence

1. Pin the comparison point and current head. Resolve the PR's real base or
   user-specified revision; inspect the complete relevant diff, including dirty
   changes if the requested review covers them. State scope rather than silently
   reviewing only committed work.
2. Read the originating requirement: user request, issue, PR body, accepted
   specification, and relevant decisions. If none exists, report the missing
   evidence rather than invent a spec or automatically block a useful bug review.
3. Read applicable repository standards and affected surrounding code/tests.
   Trace meaningful call paths and mechanisms; a diff alone is not enough to
   establish behavior. Broaden only when the finding requires it.

## Make two explicit passes

- **Standards and correctness:** documented-rule violations, concrete bugs,
  security risks, regressions, and missing or misleading verification. Examine
  maintainability where it creates actual change risk; label heuristic concerns
  as judgments, not invented repository rules.
- **Spec:** missing or partial requirements, incorrect behavior, unrequested
  scope, and discrepancies between the implementation and accepted decisions.

One pass cannot mask failure in the other. Separate reviewers are useful when
authorized and proportionate; the two passes still work without delegation.
Do not impose additional agents or tools as a prerequisite for ordinary review.

For questionable tests, load `test-driven-development`'s anti-pattern reference;
verify the test exercises the claimed guarantee and can reject a meaningful
failure. For a diagnostic investigation, load `systematic-debugging`. Use
`domain-modeling` when a finding rests on unclear business terminology.

To measure whether a Python logic or data module's tests would notice a bug,
on the owner's PC run `mutation-spot-check <repo> <module> <test-file>...`: it
plants small bugs in a scratch copy and reports how many those pytest files
catch. It is a measurement, never a gate. Report the number, and a survivor
only where it shows a real gap. Not for drawing or layout code, and never ask
for one test per survivor.

## Validate and report

Establish which guarantee breaks, the mechanism, and other occurrences relevant
to that mechanism before recommending a fix. Use focused local checks only to
reproduce or resolve a specific finding. Reuse valid evidence for the current
diff; required CI owns the final full-suite run.

Lead with findings, grouped by the two passes and ordered by severity within
each. Each finding follows the order in
`C:\Users\josep\skills\docs\all-agent-rules.md`, "Findings", and adds the
concrete trigger and the governing requirement as part of its evidence. Distinguish proven defects,
reasonable risks, and unknowns. Avoid speculative cleanup and style findings
already handled by tooling.

If no actionable findings remain, say so and state the review scope, checks
actually run, and material residual gaps. A clean review does not establish
unrun tests or authorize merge. Return to `close` for delivery when appropriate,
without asking the owner to invoke it or repeating a review of the unchanged diff.
