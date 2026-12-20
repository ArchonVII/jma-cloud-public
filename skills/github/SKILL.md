---
name: github
description: "Use the `gh` CLI for issues, pull requests, Actions runs, and GitHub API queries."
risk: safe
source: "Dimillian/Skills (MIT)"
date_added: "2026-03-25"
---

# GitHub Skill

Use the `gh` CLI to interact with GitHub. Always specify `--repo owner/repo` when not in a git directory, or use URLs directly.

## When to Use

- When the user asks about GitHub issues, pull requests, workflow runs, or CI failures.
- When you need `gh issue`, `gh pr`, `gh run`, or `gh api` from the command line.

## Pull Requests

Check CI status on a PR:
```bash
gh pr view 55 --repo owner/repo --json isDraft,headRefName,baseRefName,mergeable,mergeStateStatus,statusCheckRollup
gh pr checks 55 --repo owner/repo
```

List recent workflow runs:
```bash
gh run list --repo owner/repo --limit 10
```

View a run and see which steps failed:
```bash
gh run view <run-id> --repo owner/repo
```

View logs for failed steps only:
```bash
gh run view <run-id> --repo owner/repo --log-failed
```

### Debugging a CI Failure

Follow this sequence to investigate a failing CI run:

1. **Check PR mergeability and rollup** — identify whether GitHub can compute the PR merge ref:
   ```bash
   gh pr view 55 --repo owner/repo --json isDraft,headRefName,baseRefName,mergeable,mergeStateStatus,statusCheckRollup
   ```
   If `mergeable` is `CONFLICTING` or `mergeStateStatus` remains `DIRTY`, stop
   check polling and update/rebase the branch first. Missing checks on an
   unmergeable PR are a mergeability blocker.
2. **Check PR status** — identify which checks are failing:
   ```bash
   gh pr checks 55 --repo owner/repo
   ```
3. **List recent runs** — find the relevant run ID:
   ```bash
   gh run list --repo owner/repo --limit 10
   ```
4. **View the failed run** — see which jobs and steps failed:
   ```bash
   gh run view <run-id> --repo owner/repo
   ```
5. **Fetch failure logs** — get the detailed output for failed steps:
   ```bash
   gh run view <run-id> --repo owner/repo --log-failed
   ```

Read the diagnostic before changing state. Do not rerun checks, close/reopen a
PR, update the branch, push a speculative fix, or edit PR state until the
failed job log, PR contract report, posted repair comment, or external provider
details URL has been read. If logs are too large, narrow with failed-step logs,
error-marker search, and the final failed command; report unread overflow
instead of guessing.

## API for Advanced Queries

The `gh api` command is useful for accessing data not available through other subcommands.

Get PR with specific fields:
```bash
gh api repos/owner/repo/pulls/55 --jq '.title, .state, .user.login'
```

## JSON Output

Many read/list/view commands support `--json` for structured output. You can
use `--jq` to filter:

```bash
gh issue list --repo owner/repo --json number,title --jq '.[] | "\(.number): \(.title)"'
```

Check command help before adding `--json` to create/update commands. Known
exception: `gh issue create` does not support `--json`.

## Issue Creation

Use supported `gh issue create` flags, capture the issue URL printed to stdout,
then read the issue back if structured fields are needed:

Before creating the issue, read the full matching `.github/ISSUE_TEMPLATE*`
file or use the repo's issue helper. Do not substitute a generic body when a
repo template exists.

```bash
issue_url="$(gh issue create --repo owner/repo --title "Title" --body-file - <<'EOF'
<populated issue template>
EOF
)"
gh issue view "$issue_url" --repo owner/repo --json number,url,title
```

PowerShell:

```powershell
$body = @'
<populated issue template>
'@
$issueUrl = $body | gh issue create --repo owner/repo --title "Title" --body-file -
gh issue view $issueUrl --repo owner/repo --json number,url,title
```
