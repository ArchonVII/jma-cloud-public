---
name: jma-commit-push-pr
description: "Use when an authorized change needs selective committing, pushing, and draft PR creation or update."
risk: critical
---
# Publish the Change

This is a publication helper inside open/close, not a separate delivery policy.
Load `open` if the lane is not established; load `close` for review readiness
and any authorized shipping. Resume their current step instead of restarting.

1. Inspect the actual branch, complete task diff, and existing PR. Use
   `jma-commit` for selective staging and commits; preserve unrelated work.
2. Follow repository checks and any installed pre-push guard for this operation.
   Reuse valid verification; this helper neither skips required checks nor
   adds a full-suite run.
3. Push the task branch. If its PR is merged or closed, start a fresh lane
   instead of reusing it.
4. Read the current repository PR template or helper output in full. Describe
   the actual behavior, scope, verification, and meaningful risks. Link every
   relevant issue and the existing living plan; close only issues completed by
   this PR. An unfinished plan remains active while implementation continues.
5. Update the existing open PR, or create a draft at a meaningful checkpoint.
   Use the repository's explicit ready-on-create path only when applicable.
   Do not infer successful tests or merge authorization from PR creation.

For GitHub syntax, read [publication commands](references/commands.md). If CI
needs investigation, load `jma-git-pr-lifecycle`. Continue through `close`
when the original request includes review readiness or shipping; a helper's
narrow endpoint must not truncate the user's authorized task.