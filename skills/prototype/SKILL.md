---
name: prototype
description: "Use when a throwaway prototype, spike, proof of concept, state-model sanity check, or set of UI variations would answer a design question before production implementation."
risk: moderate
source: "Adapted from mattpocock/skills (MIT)"
date_added: "2026-07-14"
---

# Prototype

A prototype is disposable code built to answer one named design question. It is
evidence for a decision, not production implementation and not a second source
of truth.

## Workflow

1. **Pin the question.** State one question the prototype must answer and the
   observable result that would answer it. If the question is still broad,
   narrow it first.
2. **Choose the branch:**
   - **Logic or state:** build the smallest runnable harness that exposes the
     important transitions, invariants, and failure cases.
   - **UI direction:** build the smallest comparison that answers the question;
     use distinct variants only when choosing between directions is the question.
3. **Set the disposal contract before coding.** Name the prototype clearly,
   keep it isolated from production paths, state one command that runs it, and
   define when it will be deleted or retired.
4. **Build only enough to learn.** Reuse the project's language, task runner,
   routing, and design-system primitives. Use fake data and local fixtures;
   never use production credentials or production mutations. Skip hardening,
   migrations, analytics, and abstraction unless the question specifically
   depends on them.
5. **Make comparison cheap.** For logic, expose representative scenarios and
   state transitions. When comparing UI variants, provide a query parameter or
   visible control to switch among them. Do not manufacture extra directions
   to satisfy a fixed count.
6. **Verify the learning surface.** Run the prototype. For UI work, use the
   available browser workflow for click-through and screenshots; if no browser
   backend is connected, provide the exact local URL and mark visual smoke
   testing as not run.
7. **Capture the answer.** Record the decision in its canonical issue, plan,
   ADR, or design document and link to the prototype only as evidence. Do not
   duplicate the decision inside the prototype.
8. **Dispose or retire.** Delete the prototype after the decision is captured,
   unless the user explicitly chooses to preserve it as a clearly labelled
   non-production artifact.

## Guardrails

- Do not silently evolve prototype code into production code. Start production
  implementation from the accepted decision and normal engineering workflow.
- Do not let visual polish, architecture, or test coverage outrun the question.
- Stop when the question is answered; unanswered adjacent questions become
  separate prototypes or open questions in the plan.
