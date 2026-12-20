# Publish with GitHub CLI

Use the known repository, branch, and PR. Read templates before composing a body.

```text
git push -u origin HEAD
gh pr list --head <branch> --state all --json number,state,url
gh pr create --draft --title "<title>" --body-file <temporary-body-file>
gh pr edit <number> --title "<title>" --body-file <temporary-body-file>
```

Keep a temporary UTF-8 body file outside the worktree. Preserve real newlines;
do not interpolate body text into a shell command. If publication fails, read
the actual diagnostic and inspect remote state before retrying: a failed
response can follow a successful remote mutation.