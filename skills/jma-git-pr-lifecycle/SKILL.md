---
name: jma-git-pr-lifecycle
description: "Use when a GitHub PR needs creation, CI diagnosis, fixes, or promotion to review readiness."
risk: critical
---
# Prepare the PR for Review

Use `close` as the delivery contract and `github` for GitHub operations.
This skill supplies PR/CI mechanics, not a second set of authorization,
verification, coordination, or cleanup rules. Resume valid existing setup.

## Establish the current state

Resolve repository, PR, base, branch, head SHA, and relevant local changes.
If publication is needed, use `jma-commit-push-pr`; for individual commits,
use `jma-commit`. Never commit unrelated dirty work to satisfy a clean-tree
preference. Use open to recover missing lane setup.

Inspect mergeability before polling CI. An actual merge conflict calls for
reconciling the branch while preserving other work; missing CI on that state
does not establish a CI outage. Keep an in-progress PR draft with honest
verification status. Draft creation does not require a manufactured local pass.

## Diagnose and fix CI

Read [GitHub check commands](references/checks.md) when operating checks.

- Determine required checks from the repository and inspect them for the actual
  pushed SHA. Missing required checks are not a pass.
- Read failing job logs, annotations, review findings, or provider diagnostics
  before rerunning or changing the branch. Access external-provider evidence
  through available authorized tools; report inaccessible evidence explicitly.
- Use `systematic-debugging` for an unknown cause. Make the evidence-backed fix
  within the authorized scope, run the focused check needed to verify it, and
  publish selectively. Required CI owns the final full suite.
- Reassess repeated failures instead of repeating speculative patches. Follow
  repository retry/poll limits. Stop dependent work for an actual blocker or
  missing decision, not solely because an arbitrary count was reached.
- Read existing reviews and requests; request additional reviewers only when
  authorized by the user or the repository workflow.

## Return to delivery

Keep the PR body and living plan accurate for the current head. Use close's
review/check requirements and the repository's promotion command before marking
ready. Review readiness does not imply merge permission. Continue the remaining
authorized close steps without making the owner invoke another skill.