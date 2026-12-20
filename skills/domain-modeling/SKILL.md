---
name: domain-modeling
description: "Use when domain terms are ambiguous, business relationships or lifecycle rules affect behavior, code contradicts the stated business model, or a glossary or domain decision needs updating."
metadata:
  category: design
  triggers: ambiguous terms, business rules, lifecycle, glossary, domain model
---

# Domain Modeling

Make the project's business concepts precise enough to design, implement, and
test consistently. Use this automatically when terminology or relationships
change behavior, whether discovered in design, planning, coding, or review.
Reading an already-clear glossary does not require a modeling session.

## Ground the model

Read the existing vocabulary, relevant decisions, affected code, and examples.
Use the repository's declared homes. A glossary is optional; create a small
section in existing domain documentation when it provides durable value, not
an empty new file for every project.

Distinguish current behavior, intended behavior, and unresolved owner choices.
Code is evidence of what exists; it does not automatically settle what should
exist. An owner's description may reveal a bug rather than an inaccurate term.

## Resolve ambiguity with examples

1. Name overloaded terms and separate the concepts they may refer to. For
   example, a login identity, customer, and billing relationship may all be
   called an "account" while having different owners and lifecycles.
2. Trace relationships, identities, ownership, allowed transitions, and invariants.
   Ask what remains true across retries, transfers, cancellation, deletion,
   partial completion, and concurrent operations when relevant.
3. Test the proposed meaning with a concrete scenario and counterexample.
   Check the code and authoritative domain sources for discoverable facts.
4. For a material owner decision, give the alternatives, behavioral consequence,
   and recommendation. Ask first the question whose answer determines the rest,
   through the owner's question channel.
5. Apply the accepted vocabulary consistently in the specification, code names,
   tests, and explanations touched by this work. Keep necessary distinctions;
   do not rename established repository vocabulary to match an external framework.

## Capture only lasting meaning

Record settled terms in the existing domain home: a concise definition,
important relationships or exclusions, and an example only when needed.
Keep implementation details in architecture/specification docs, not definitions.

Record decisions in the project's owning decision log with the change that
enacts them, following the owner's rule. A separate ADR is useful for costly,
non-obvious tradeoffs; use the repository's format rather than imposing another
directory or numbering system. Sparing use of ADRs does not exempt decisions
from required recording. Preserve the distinction between accepted choices,
temporary constraints, and rejected proposals.

The modeling step is complete when the terms and rules needed for this change
have consistent meanings and observable examples, or an explicit owner question
blocks dependent work. Continue the already-authorized plan or implementation;
do not ask the owner to invoke the next skill.
