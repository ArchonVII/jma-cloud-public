---
name: release-commander
description: "Use when coordinating several PRs, release ordering, a repository refresh, or cleanup across work lanes."
metadata:
  triggers: release sequencing, multiple PRs, merge batch, repository refresh
  category: delivery
  risk: critical
---
# Coordinate Delivery Across Lanes

Own ordering and reconciliation across lanes. For one PR, use `close` directly.
Close owns each lane's review, checks, authorized merge, activation, and cleanup;
do not maintain a second copy of that procedure here.

## Establish scope and authority

Resolve the requested repository/PRs, relevant instructions, worktrees, current
heads, dirty state, and dependencies. Inspect open PRs and Git worktrees to find
existing work; file-claim boards are retired.

Separate the user's authorized outcome from the observed repository state.
A request to inspect, refresh local state, or prepare a clean starting point
does not by itself authorize merging every open PR. Reuse explicit shipping
authorization already given for the identified scope. Do not infer a new
repository or broaden the batch because a similarly numbered PR exists there.

## Sequence and execute

1. Identify prerequisite PRs, shared files or migrations, and deployment order.
   Keep this in the existing release/parent plan or PR, not a new coordination
   ledger. A routine independent batch needs only a short ordered list.
2. For each authorized lane, load `close` and apply its current requirements
   to that PR's actual head. Use an installed repo-specific release skill only
   when its release operation is needed.
3. Continue independent authorized lanes when another is blocked. Stop the
   dependent portion when ordering or shared unsafe state makes partial delivery
   incorrect. Explain the concrete blocker without treating every blocked lane
   as a reason to halt the entire batch.
4. After merges, reconcile the affected default checkouts and local activation
   through close. Inspect recent landings and the docs/status surfaces affected
   by them; do not perform a repository-wide documentation audit by default.
5. Retire only this work's clean completed lanes through the repository's cleanup
   tools. Preserve other writers' changes, branches, services, and worktrees.

For a read-only refresh request, report state and next actions without mutations
outside that request. Report each lane's result and relevant verification,
activation, or cleanup gap. Do not label the whole batch complete while an
authorized required outcome remains unfinished.