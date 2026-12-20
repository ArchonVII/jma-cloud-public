# GitHub check inspection

Use the installed CLI contract and actual repository identifiers.

```text
gh pr view <number> --json isDraft,headRefOid,baseRefName,mergeable,mergeStateStatus,statusCheckRollup,reviewDecision,reviewRequests,latestReviews
gh pr checks <number> --json name,state,bucket,link
gh run view <run-id> --json name,conclusion,status,url
gh run view <run-id> --log-failed
gh api repos/<owner>/<repo>/check-runs/<check-run-id>/annotations
```

Review threads require the GitHub API as well; the PR summary alone does not
prove there are no unresolved threads. Inspect repository-required contexts
and provider completion signals, not just the exit status of a watch command.

For large logs, narrow to the failing step, error markers, and nearby context.
A skipped downstream job may be caused by an upstream gate; fix the upstream
failure instead of repeatedly triggering the dependent job.

After close's applicable promotion conditions are satisfied:

```text
gh pr ready <number>
```

Use the repository's own guard/helper first when it defines one. No generic
npm command or fixed test runner is implied by these examples.