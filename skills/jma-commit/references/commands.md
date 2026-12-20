# Selective commit commands

Adapt placeholders to observed repository state and the current shell.

```text
git status --short
git diff
git diff --cached
git add -- <owned-path> <another-owned-path>
git diff --cached --check
git diff --cached
git commit -m "<type>(<scope>): <reason for the change>"
git status --short
```

Use `git add -p -- <path>` for mixed hunks when the tool supports interaction.
For multiline messages, write a UTF-8 temporary file and use `git commit -F`.
Do not construct shell code from prose. Resolve default-branch and PR identity
through the repository's existing workflow.