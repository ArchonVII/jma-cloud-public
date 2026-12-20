---
name: verify-assumptions
description: "Use when a change depends on uncertain domain values, units, thresholds, configuration defaults, or evidence that may have been guessed."
---
# Verify Consequential Assumptions

Trace values and assumptions that can change the result. Familiar numbers and
placement in a constants file do not establish correctness.

1. Resolve the actual task/PR base and full relevant diff, plus staged/unstaged
   work when in scope. For an explicit file review, use those files. Inspect
   referenced definitions and consumers even outside the changed files when
   needed to establish meaning.
2. Include configuration, constant definitions, docs/specs, and fixtures when
   they supply behavior or expected results. Ordinary synthetic test data and
   obvious counters need no external citation; a fixture asserting a domain
   truth needs a trustworthy basis.
3. Trace consequential values to the contract, authoritative source, measured
   evidence, or an explicit engineering choice. Check units, valid ranges,
   conversions, and what happens at boundaries. A named constant is an
   organization mechanism, not provenance.
4. Investigate discoverable facts before asking the owner. Resolve routine
   engineering defaults within the authorized scope, recording meaningful
   rationale where maintained. Use `domain-modeling` when business meaning
   changes the expected value.
5. Report unsupported material assumptions with their consequence and evidence.
   Ask only for owner choices or facts unavailable from accessible sources,
   following the owner's question workflow. Do not turn every numeric literal
   into an approval gate.

Correct authorized findings in the owning definition and affected consumers;
use the existing review/testing/delivery methods. Distinguish verified facts,
chosen defaults, and unresolved assumptions rather than labeling all of them
as either safe or requiring owner confirmation.