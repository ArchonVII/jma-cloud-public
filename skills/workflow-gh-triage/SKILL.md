---
name: workflow-gh-triage
description: Use when a GitHub, GitHub Actions, gh CLI, PR, issue, branch, worktree, claim, agent workflow, hook, release, browser-backend, or ArchonVII-ecosystem workflow problem needs diagnosis and routing to the correct repo, template, skill, environment, or workflow fix.
---

# Workflow GH Triage

## Overview

Use this skill to turn vague "GitHub/workflow is broken" reports into an evidence-backed diagnosis, then route the fix to the right layer: repo code, repo workflow, shared workflow template, global skill, agent hook, CLI auth/environment, or Codex session capability.

Do not depend on the user to paste all context. Gather it.

## First Moves

1. Run the context collector from the current folder or from the path/URL the user mentioned:

   ```powershell
   powershell -ExecutionPolicy Bypass -File "C:\Users\josep\skills-data\shared\workflow-gh-triage\scripts\collect-context.ps1" -Path "."
   ```

2. If the user gave a GitHub issue, PR, workflow run, or repo URL, query it with `gh` directly. Use `--repo owner/repo` when outside that repo.
3. Read repo-local `AGENTS.md`, `CLAUDE.md`, `.github/PULL_REQUEST_TEMPLATE.md`,
   `.github/ISSUE_TEMPLATE*`, workflow files, package scripts, and documented
   agent commands before applying global assumptions.
4. If the current directory is not the likely owner, search likely ecosystem roots before asking for pasted context:
   - `C:\GitHub`
   - `C:\PythonProjects`
   - `C:\Users\josep\skills`
   - `C:\Users\josep\.codex\skills` runtime load root / possible junction alias
   - `C:\Users\josep\.agents\skills` runtime load root / active-capable root

## Routing Decision

Classify the failure before editing:

| Symptom | Likely fix target |
| --- | --- |
| One repo's CI, tests, paths, permissions, package scripts, or workflow YAML fails | That repo, on an issue branch/worktree |
| Same workflow/policy failure repeats across repos | Shared hook or each affected repo, on its own branch |
| `gh` auth, API rate, missing CLI, token, or extension issue | Local environment or GitHub auth, not repo code |
| Agent chooses wrong workflow, misses policy, or needs repeatable context gathering | Global skill or agent instructions |
| Claim, branch, worktree, PR lifecycle, or release flow is unclear | Repo workflow docs/scripts or lifecycle skills |
| Browser/IAB/Chrome backend is missing | Codex session capability or browser setup, not repo onboarding |

See `references/fix-routing.md` for detailed routing and `references/ecosystem-map.md` for local roots and ownership hints.

## Investigation Rules

- Establish the active repo, branch, worktree, remote, PR, issue, failing workflow run, and relevant local scripts before proposing a fix.
- Prefer structured command output when the command supports it: `gh ... --json`, `git status --short --branch`, `git worktree list --porcelain`, package JSON parsing, and `rg`.
  Known exception: `gh issue create` has no `--json`; capture its stdout URL
  and read it back with `gh issue view <url> --json number,url,title`.
- Diagnostic-first rule: when a concrete error, failed check, exception, PR
  contract failure, review comment, or tool failure exists, read the full
  available diagnostic before changing code/config/PR state or manipulating
  triggers. Do not rerun, reopen, close/reopen, update-branch, push a speculative
  fix, or edit a PR body until you have read the failing message/log/summary and
  can state the required fix.
- If logs overflow or are too large, use bounded reading instead of guessing:
  fetch failed-step logs first (`gh run view <run-id> --log-failed`), narrow to
  the failed job/step, search for error markers, read the tail around the final
  failure, and explicitly report any unread overflow. Oversized output changes
  how you read; it does not justify trigger churn.
- Guess only for reversible information gathering: choosing between equivalent
  read-only commands, probing for which repo/run owns the failure, or adding
  diagnostic instrumentation when no actionable diagnostic exists. Once an
  error is available, root-cause reading comes before remediation.
- Treat `main` checkouts and dirty worktrees as evidence to route into a proper lane, not as places to patch casually.
- Separate "workflow policy is missing/wrong" from "this repo violated policy". The fix may belong in docs, hooks, templates, skills, or launcher scripts.
- When another existing skill is more specific, use it after this diagnosis. Common follow-ons: `github`, `github:gh-fix-ci`, `jma-git-pr-lifecycle`, `browser-backend-check`, `systematic-debugging`, `skill-creator`.

## Expected Output

Return a compact triage report:

1. **Problem class**: repo CI, shared workflow, gh/auth, skill/agent behavior, browser backend, branch/worktree, release/claim, or unknown.
2. **Evidence**: commands/files/URLs that support the classification.
3. **Fix target**: exact repo/path/skill/environment layer.
4. **Next action**: branch/worktree plan, config edit, skill update, auth command, or escalation.
5. **Verification**: exact command(s) or UI/browser check needed after the fix.

Ask the user for missing information only after local context gathering and GitHub queries cannot identify the target safely.

## Resources

- `scripts/collect-context.ps1` - read-only local/GitHub context collector.
- `references/fix-routing.md` - detailed classification and fix-target rules.
- `references/ecosystem-map.md` - local roots, skill locations, and ecosystem assumptions.
