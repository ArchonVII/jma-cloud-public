---
name: test-driven-development
description: "Use when implementing or fixing behavior that needs regression protection, or selecting a meaningful test boundary in an existing test harness."
metadata:
  category: testing
  triggers: behavior change, regression test, test boundary
---

# Test Behavior Incrementally

Use tests to catch a real failure and preserve the intended behavior. Load this
method automatically when implementing behavior that needs regression protection.
Follow repository testing requirements and the owner's focused-local/required-CI
policy. A typo, formatting change, or disposable experiment does not need a new
test just to satisfy a ceremony.

## Choose the behavior and boundary

Read the requirement, affected code, and existing tests. Identify the observable
behavior, plausible failure, and smallest useful test that exercises the real
path. Prefer an existing public interface and harness. For interaction bugs,
exercise the necessary callers or sequence; a helper test alone may miss them.

Set a test up through the entry points the product's callers use. A state that
can only be written in by hand is one nothing produces: report it, don't test
it.

Before writing a test tool, name the risk it catches and show why an existing
tool can't catch it.

Choose ordinary testing details autonomously within the authorized work. Ask
only when a material behavior or risk decision is unresolved; do not require
owner approval of every test boundary. Load `systematic-debugging` for an unknown
bug cause, or `domain-modeling` when business meaning changes expected behavior.

## Choose the kind of test

Pick by what could be wrong. A unit test is the default only when none of the
first three fits.

- **A flow a person uses** (a screen, a command, an import through to its
  output): an end-to-end test in the repo's existing browser or app harness.
  Unit tests of the pieces can all pass while the flow is broken.
- **A rule that must hold for every input** (a round trip, a total that must
  equal its parts, an operation that is safe to repeat, fast code that must
  equal slow correct code): a property test with the property library the
  repo already uses, such as Hypothesis or fast-check. When the repo has none,
  write the plain test and say in your report that a property test would fit;
  adding the library is not yours to decide.
- **Code that replaces other code and must behave the same:** a differential
  test that runs the old and the new on the same inputs and lists the
  differences that are meant, written before the old code is deleted.
- **Otherwise** a focused unit test.

## Work one meaningful slice at a time

1. **Order:** for new behavior, make it work in the product first, then add the
   test. For a bug fix that needs a test, write the test before the fix, unless
   your brief sets another order.
2. **Test:** write or adapt a focused test for the intended behavior. Derive the
   expected result independently from the contract, a worked example, or trusted
   fixture. Confirm the test can fail for the intended reason, not broken setup:
   a bug's test fails before the fix; for a test of behavior that already works,
   use the probe described below when its value is uncertain.
3. **Fix:** for a bug, implement enough to satisfy that behavior. In both cases
   run the focused test and relevant nearby checks when the change could affect
   them.
4. **Simplify:** simplify the touched code where warranted, keeping the behavior
   protected. Avoid speculative abstractions and unrelated cleanup.
5. Repeat for the next meaningful behavior; do not write a bulk suite against
   imagined implementation details before learning from the first slice.

Existing implementation is not disposable merely because a test was written
later. Preserve working and unrelated code. When needed, demonstrate the test's
sensitivity with an isolated, reversible failure probe, restoring the original
state before continuing. Never delete someone else's work or reset a branch to
reenact test-first history. Report the actual order and evidence honestly.

## Keep tests worth maintaining

Read [testing anti-patterns](testing-anti-patterns.md) when designing assertions,
mocks, test helpers, or changing/removing existing coverage. Test contracts and
failure modes rather than every function or implementation step. Existing useful
coverage may already protect the change; add a test only for a meaningful gap.

If a suitable automated test is unavailable, use the most direct reproducible
check available and state what it does and does not establish. Do not fabricate
coverage or force a shallow test that cannot catch the failure. A material
verification gap remains explicit in the PR.

## Finish

Record the failure and passing evidence relevant to the change. Load
`code-reviewer` when the behavioral diff is ready and `verification-before-completion`
before a completion claim. Use required CI for the final full suite; repeated
local full-suite runs are not part of this skill.
