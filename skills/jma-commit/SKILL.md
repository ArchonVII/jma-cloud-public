---
name: jma-commit
description: "Use when committing an authorized change with selective staging while preserving unrelated work."
risk: moderate
---
# Selective Commit

Commit only the authorized change. Repository commit conventions and the
existing open/close delivery contract govern the surrounding workflow.

1. Check the actual branch, status, and associated PR state. A merged/closed
   lane is retired. For new repository edits, use open to establish the proper
   branch/worktree instead of committing on the default branch.
2. Inspect the task's complete diff, including the index. Preserve unrelated
   staged and unstaged work; do not commit another writer's staged files. If the
   index contains unrelated changes, use an isolated worktree or stop the
   commit without unstaging their work.
3. Stage explicit paths, or selected hunks when a file mixes scopes. Never use
   blanket staging. Review the staged diff for scope and accidental secrets.
4. Follow repository message conventions; otherwise use a concise conventional
   commit subject and explain the behavioral reason when needed. Credit only
   actual contributors using verified identities and repository policy; never
   label every coding agent as Claude or invent an email.
5. Commit, inspect the result and remaining status, and continue the already
   authorized workflow. Unrelated dirty files are not a reason to commit them.

For command syntax, read [commit commands](references/commands.md). A commit
does not by itself authorize pushing, creating a PR, or merging.