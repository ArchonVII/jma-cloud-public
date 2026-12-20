---
name: jma-prompt
description: "Use when crafting a high-leverage prompt packet for Fable, Claude, Codex, Gemini, or another implementer/design model after the goal is important enough that a casual prompt would waste the model's margin."
metadata:
  category: technique
  triggers:
    - jma-prompt
    - fable-prompt
    - premium-model-prompt
    - prompt-packet
    - scout-then-design
    - lock-mechanical-open-semantic
    - evidence-not-conclusions
    - implementer-handoff
    - codex-handoff
---

# JMA Prompt

Create a focused, high-level prompt packet that spends each model's strength on
the work where it has an edge. The point is not to make a longer prompt. The
point is to decide what to lock, what to leave open, what evidence to include,
and how the response will be judged afterward.

Use this upstream of execution. This skill decides what belongs in the packet
and which model is the right recipient.

## When to Use

- You are about to use a premium model such as Fable for planning, critique, or
  a difficult design question.
- You are handing a non-trivial implementation to another agent and want one
  prompt to carry the contract cleanly.
- The problem needs curated repo context, not a repo crawl.
- You want the model to challenge your framing instead of transcribing it.
- The output must be auditable later: prompt, rationale, response, evaluation.

**Not for:** trivial edits, quick Q&A, direct coding you will do yourself, or
cases where the goal is still too vague. Settle what the slice is first.

## Core Principles

| Principle | Rule |
| --- | --- |
| Spend the margin | Route expensive models to the conceptual leap, critique, or design decision. Send schemas, wiring, migrations, tests, and routine implementation to cheaper executor models. |
| Narrow the search, not the context | Name the exact files and constraints. Do not starve the model of invariants that can invalidate its answer. |
| Feed evidence, not conclusions | Give measurements, anchors, mandates, and prior attempts. Withhold your verdict when independent judgment is the value. |
| Lock the mechanical, open the semantic | Lock paths, IDs, gates, non-goals, and constraints. Open architecture, model choice, mechanics, and trade-offs. |
| Make it evaluable | Preserve the prompt, provenance, model output, reviewer notes, and scoring plan. |

If you are locking the design itself, stop. You are transcribing, not prompting.

## Process

### 1. Reframe the ambition into a provable slice

Name what the prompt must prove. Prefer "find the load-bearing model for X" or
"design the smallest interface that expresses Y" over "implement the feature."

The slice should be falsifiable: after the response, you can say whether the
model found the lever, improved the framing, or produced an implementable design.

### 2. Choose the model route

Decide what the model is being paid to do.

| Route | Use when | Output |
| --- | --- | --- |
| Scout | The highest-leverage problem is not yet certain. | Reasoning memo: independent diagnosis, keep/reduce/rebuild read, proposed design question. |
| Design | The lever is known but the model/mechanics are not. | Design doc: generative model, load-bearing idea, minimal interface, acceptance criteria. |
| Implement | The design is settled and the value is disciplined execution. | Draft PR or patch with verification record. |
| Review | You need adversarial validation of a proposed plan or result. | Findings, risks, refutations, and recommended next action. |

For Fable-style use, default to **Scout -> Design -> cheaper implementation**.
Do not spend Fable on exhaustive schemas, migration plumbing, or test listing
unless those are genuinely the hard design problem.

### 3. Build the record scaffold

Create or identify a durable place to keep the experiment record when the prompt
is important enough to learn from:

- `packet.md` - the exact prompt sent.
- `process-record.md` - why the prompt has this shape.
- `responses/NNN-<model>.md` - model output pasted verbatim, never edited in
  place. Number responses so iterations stack; do not invent a new path per run.
- `evaluation.md` - how the result will be judged.

For normal implementer handoffs, a gitignored scratch packet is fine. For
strategic model-routing experiments, keep the record in reviewed docs so future
agents can inspect what worked. When the record lives in a reviewed or
wiki-backed docs area, follow that area's own conventions (frontmatter,
index/dossier linking, lint gates), and treat the packet and responses as
candidate artifacts - do not promote them into canonical/decision docs until a
review accepts them.

### 4. Establish ground truth

Read the actual code, tests, ADRs, schemas, and repo instructions needed for the
prompt. Write anchors as short factual corrections:

- `X` is shaped like `Y`; reuse it only for `Z`.
- This subsystem has no dependency on `A`; keep it that way.
- This existing layer is evidence of a prior attempt, not automatically a
  foundation to preserve.
- This placeholder is intentionally still a placeholder.

These anchors prevent the recipient from solving an imaginary repo.

### 5. Write the lock/open split

Make the split explicit for this prompt.

| LOCK | OPEN |
| --- | --- |
| repo path, branch/worktree, exact files | architecture or generative model |
| requirement/decision IDs and acceptance meaning | internal mechanics and factoring |
| invariants, dependencies, off-limits systems | trade-offs among viable designs |
| non-goals and deferred work | critique of the current attempt |
| exact verification or evaluation gates | better problem framing |

Calibrate by recipient. A creative design model gets more open semantic space.
A deterministic executor gets more locked implementation boundaries.

### 6. Avoid anchoring when independence is the point

If the prompt asks for strategic judgment, do not include your answer as a
"challenge this" table. Give the evidence and constraints, then require the
model to produce its own read.

Good:

- measured baseline numbers
- code/file anchors
- accepted ADR mandates
- hard invariants
- known open questions

Risky:

- your keep/rebuild verdict
- your proposed schema
- your preferred decomposition
- a "starter design" the model will merely polish

### 7. Require a first artifact that earns the design

For implementation prompts, require design-comparison-first: the first artifact
must compare at least two viable designs and try to refute the prompt sketch
before coding.

For Fable-style design prompts, require scout-first when the lever is uncertain:
the first artifact is a reasoning memo, not code, schemas, or a final design.

### 8. Close the loop

After the model responds:

- Paste the output verbatim into the record slot.
- Stamp date, model/version, and packet revision.
- Add reviewer notes separately.
- Prototype or implement only after the design is accepted.
- Evaluate against the named tests, measurements, and baseline.
- Record whether the model's margin paid off.

## Packet Template

```markdown
# JMA PROMPT PACKET - <topic>

Recipient: <model/agent and why this is the right route>
Repo: <absolute path>
Branch/worktree: <exact branch and worktree, if execution is involved>
Record: <path to packet/process/response/evaluation files, if durable>

## Mission
<What this prompt must prove or decide.>

## Route
<Scout | Design | Implement | Review>
<Why this route spends the recipient's margin well.>

## Locked
- Paths/files:
- Invariants:
- Requirement/decision IDs:
- Dependencies/off-limits areas:
- Non-goals/deferred work:
- Verification or evaluation gates:

## Open
- <Design/model/mechanics the recipient owns>
- <Trade-offs the recipient should decide>
- <Current assumptions it may refute>

## Evidence, Not Conclusions
- <Measured baseline, code anchor, ADR mandate, or test fact>
- <Prior attempt described as evidence, not as required foundation>
- <Open dependency and exact check that would resolve it>

## Required First Artifact
<Scout memo | design comparison | review findings | implementation plan>

## Deliverable
<Reasoning memo, design doc, draft PR, patch, or review report.>
<State exactly what not to do: no code, no schemas, do not merge, etc.>
```

## Fable Two-Pass Shape

Use this when the premium model's value is independent judgment and conceptual
leap.

1. **Pass 1 - Scout:** reasoning only. Ask for the highest-leverage problem,
   keep/reduce/rebuild read, one or two load-bearing ideas, work not worth
   spending premium tokens on, and the exact Pass 2 problem statement.
2. **Pass 2 - Design:** finalize from Pass 1. Ask for the generative model, the
   load-bearing idea in depth, minimal interface, acceptance criteria,
   invariants, and open dependencies.
3. **Application phase:** route implementation, schemas, migration, wiring, and
   exhaustive tests to Opus/Sonnet/Codex or normal repo agents.

## Implementer Handoff Shape

Use this when the design is mostly settled and another agent should build.

- Lock file placement, IDs, dependencies, non-goals, and verification commands.
- Leave internal factoring and edge-case mechanics open where judgment matters.
- Require design-comparison-first before code.
- Require a draft PR or patch with commands and results.
- Review claims against the code, not the summary.

## Common Mistakes

| Mistake | Fix |
| --- | --- |
| Asking a premium model to do at-parity implementation | Ask for the design lever, then route implementation elsewhere. |
| Narrow prompt by hiding critical constraints | Narrow files and task; include all invariants. |
| Feeding your verdict as context | Provide evidence and require an independent read. |
| Locking the architecture | Lock the mechanical; open the semantic. |
| No baseline or eval plan | Define how the response will be judged before sending it. |
| Editing model output in the record | Paste verbatim; put assessment in reviewer notes. |
| Vague gates like "run tests" | Name exact commands or exact measurements. |

## Related Skills

- `design-review` - check a design's reuse, size and scope before briefs go out.
- `verification-before-completion` - verify returned work before claiming done.
