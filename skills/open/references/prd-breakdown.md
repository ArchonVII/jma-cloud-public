# PRD Breakdown

The `open` skill routes here when the user provides a PRD. Read it in full
before breaking one down; nothing else in `SKILL.md` repeats it.

Use this for an actual multi-PR decomposition. For work fitting one coherent
PR, keep its steps in the existing plan/PR as `SKILL.md` section 3 says. Create
issues only under the owner's or repository's issue policy, not one per step.

When the user provides a PRD (as an issue number or document):

### 4.1 Fetch the PRD

```bash
gh issue view <NUMBER> --json number,title,body,comments
```

Or read the local document.

### 4.2 Break into Vertical Slices

Split the PRD into **tracer bullet** issues -- thin vertical slices that cut
through all integration layers end-to-end.

Each slice should be:

- **Complete**: cuts through schema, API, UI, and tests
- **Demoable**: verifiable on its own
- **Independent**: minimal dependencies on other slices

Record the **blocking edges** for every slice. A slice with no blockers is on
the initial frontier; after work begins, any open slice whose blockers are all
complete is on the current frontier and may be taken independently.

**Wide refactor exception:** do not force one mechanical change with a broad
blast radius into vertical slices when each slice would leave the protected or
required branch broken.
Use expand-contract instead:

1. **Expand** by adding the new form beside the old while preserving compatibility.
2. **Migrate** consumers in independently green batches sized by package,
   directory, deployment unit, or another natural boundary.
3. **Contract** by removing the old form only after every migration batch and
   the required compatibility window are complete.

Make every migration batch depend on the expansion, and make contraction
depend on every migration batch. If batches cannot be independently green,
keep them off the protected branch in an explicitly isolated integration or
stacked-branch strategy. Add a final integrate-and-verify issue, and merge only
the green integration result through the repository's normal review gates.

### 4.3 Present for Review

```
## Proposed Issues from PRD #<N>

1. **<Title>** [AFK, Size M]
   Blocked by: none
   Covers: user story 1, 3

2. **<Title>** [HITL, Size L]
   Blocked by: #1
   Covers: user story 2
```

Explain the grouping and blocking dependencies. Ask about granularity only
when it is a material owner choice; use existing authorization for routine
decomposition. Ask as `C:\Users\josep\skills\docs\orchestrator-rules.md`,
"Questions and owner attention", says.

### 4.4 Create Issues

Before drafting any issue body, inspect `.github/ISSUE_TEMPLATE*` or the repo's
issue helper. Use the full matching template when one exists; do not substitute
the generic body below for a repo template and do not rely on remembered section
names. If multiple templates exist, choose the one that matches the slice type
and preserve its required sections.

Create in dependency order:

```bash
gh issue create --title "<title>" --body "$(cat <<'EOF'
## Parent PRD
#<prd-number>

## What to Build
<end-to-end behaviour description>

## Acceptance Criteria
- [ ] Criterion 1
- [ ] Criterion 2

## Blocked By
<#issue-number or "None">

## Effort Estimate
<S/M/L/XL>
EOF
)"
```

`gh issue create` prints the issue URL and does not support `--json`. If you
need a machine-readable issue number, capture the URL and read it back:

```bash
issue_url="$(gh issue create --title "<title>" --body-file - <<'EOF'
<populated issue template>
EOF
)"
gh issue view "$issue_url" --json number,url,title
```

