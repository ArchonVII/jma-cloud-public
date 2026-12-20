---
name: verification-before-completion
description: "Use when about to report a change as complete, fixed, tested, ready, shipped, or active locally, including after another agent or tool reports success."
metadata:
  category: verification
  triggers: complete, fixed, passing, ready, shipped, active locally
---

# Evidence Before Completion Claims

Match each claim to evidence that actually establishes it. Load this check
automatically before reporting a result; it is not another full test run.

1. Identify the claim and relevant revision, input, environment, or runtime.
2. Inspect the evidence: command result and exit status, required CI for that
   head, before/after behavior, actual diff, or active runtime state.
3. Decide whether intervening changes invalidate that evidence. Reuse current,
   relevant evidence already obtained. Run a focused check only when needed
   to establish the claim or investigate a specific uncertainty.
4. State exactly what passed, failed, remains unknown, or was not run. A narrow
   check supports a narrow claim; don't extrapolate it into a full-suite pass.
   A skipped test was not run: give the number skipped and why.
5. Say where the check ran, and check where the work will be used: the
   installed app over the version already there, the online folder the reader
   opens, the running game with a real craft. A fresh install, a local mirror
   or a unit test stands in for none of those. If the check did not run there,
   say so in the same sentence as the claim.

Examples:

- **Bug fixed:** the original failure scenario now succeeds; a changed file or
  agent's assertion alone is insufficient.
- **Regression protected:** the test reaches and rejects the failure it claims
  to catch; a green test that misses the path does not establish protection.
- **Requirements met:** compare implementation with acceptance criteria and
  accepted decisions; a passing build is not specification compliance.
- **PR ready to merge:** required checks and reviews satisfy the repository's
  rules for the actual head; missing checks are not success.
- **Locally active:** inspect the installed/runtime version and perform a
  relevant smoke check; a pushed branch or remote merge alone is insufficient.

Required GitHub CI is the sole required full-suite run for the final PR head.
Do not rerun a local suite because the conversation advanced, a handoff is due,
or bookkeeping changed. Never imply that planned checks ran. Other agents'
reports are inputs to inspect, not substitutes for the evidence behind the claim.
