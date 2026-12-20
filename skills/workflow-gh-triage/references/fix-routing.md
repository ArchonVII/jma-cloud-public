---
description: Detailed routing rules for workflow, GitHub, gh CLI, agent, and environment failures.
metadata:
  tags: [github, workflow, triage, routing, ci]
---

# Fix Routing

## Core Rule

Fix the highest reusable owner of the failure, not the first folder where the symptom appears.

Use evidence to choose one of these targets:

| Target | Use when | Typical evidence |
| --- | --- | --- |
| Current repo | Failure is caused by repo code, workflow YAML, package scripts, paths, permissions, or local docs | Failing workflow file lives in repo; logs reference repo paths; package scripts fail locally |
| Global skill | Agents repeatedly miss context, choose wrong workflow, or need a reusable diagnosis path | Failure is in agent behavior, not repo behavior; fix should be callable in future chats |
| Hook/launcher | Wrong commands run before/after agent work, claims, checks, or close flow | `.githooks`, `.husky`, launcher scripts, `agent:*`, or close scripts are the owner |
| Local environment | `gh`, git, node/npm, browser backend, auth, credential, path, token, or shell setup is broken | Command fails outside the repo too; auth status fails; backend list is empty |
| GitHub hosted state | Branch protection, required checks, repo secrets, Actions permissions, environments, or runner availability is wrong | Local files are correct; `gh api` or repo settings show missing remote config |

## Minimum Evidence Before Editing

- Active path and `git rev-parse --show-toplevel`.
- Branch, upstream, dirty status, and worktree list.
- Remote owner/repo and current PR when available.
- Relevant `AGENTS.md`/`CLAUDE.md` policy files.
- Workflow file(s), package scripts, and failing `gh run view --log-failed` output for CI issues.
- Whether the same workflow/pattern appears in sibling repos or shared templates.

## Routing Patterns

### Failing GitHub Actions

1. Identify the exact run, job, step, and failing command with
   `gh run view <id> --log-failed` before rerunning, reopening, updating the
   branch, pushing speculative changes, or editing PR state.
2. Map the failing command to a local file: workflow YAML, action, package script, test, lint config, or repo code.
3. Reproduce locally when practical.
4. If workflow YAML says it is generated or copied from a template, find the source before patching the copy.
5. If the failure is remote-only, inspect GitHub settings/secrets/permissions instead of editing repo code.

If the log is too large for one tool response, keep the investigation bounded:
read failed-step logs first, then search for `##[error]`, `Error:`, `FAILED`,
`Required fixes`, stack traces, or the final nonzero command. Read enough
surrounding lines to understand the failure and record what overflow was not
read. Do not substitute rerun/reopen cycles for reading the diagnostic.

### Broken PR Lifecycle

1. Inspect PR state, checks, review decision, mergeability, `mergeStateStatus`,
   `statusCheckRollup`, and the full body template/helper output.
2. Compare local branch and PR branch.
3. Check repo-specific close/ready scripts before rerunning expensive tests.
4. If the problem is repeated process confusion, update lifecycle skill/docs after confirming the owning location.

Common places agents guess when they must not:

- assuming a red check is stale without reading its current failure;
- treating `BEHIND`, `UNKNOWN`, or path-filtered check state as the root cause
  before reading the failed job;
- rerunning or close/reopening a PR to refresh checks before inspecting the
  gate summary;
- editing PR or issue bodies from memory instead of reading the full committed
  template/helper output and the contract report;
- pushing a likely fix before identifying the failing command or required
  remediation.

Guessing is only useful for low-risk discovery when no diagnostic is available:
choosing a read-only query, locating the owning repo/run, or adding temporary
diagnostic output to create evidence. It is not a remediation strategy.

### `gh` CLI Or Auth Failures

1. Run `gh auth status` and `gh --version`.
2. Verify whether the command fails in multiple repos.
3. Prefer fixing auth/config/environment over patching repo workflow files.
4. If API permissions are missing, identify the token scope or GitHub App capability needed.

### Browser Backend Confusion

1. Distinguish plugin availability from a live browser backend.
2. Run the Browser preflight when a browser smoke test is required.
3. If no backend is connected, report it as session capability state and use repo tests, `curl`, Playwright, or manual URL fallback.
4. Do not call it a repo setup failure unless local evidence proves the repo broke browser provisioning.

### Agent/Skill Behavior Problems

Use a global skill or agent instruction when:

- The same issue can occur from many repo folders.
- The agent needs to gather context automatically.
- The fix is about how future agents reason, not a product behavior change.

Keep global skills concise and route detailed behavior into references or scripts.
