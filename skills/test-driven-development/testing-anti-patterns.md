# Tests that can disagree with broken code

Apply these checks when writing assertions, mocks, helpers, or changing coverage.
They stand alone; specialist test-building or test-review skills may extend them
when available, but installing another skill is never a prerequisite.

- **Independent expected result:** derive it from a requirement, worked example,
  or trusted fixture. Recomputing it with the implementation's own formula can
  make both sides wrong together.
- **Correct boundary:** exercise the public contract and the actual failure
  pattern. A single-call helper test does not cover a multi-caller lifecycle bug.
- **Meaningful assertion:** check the changed behavior, not merely no exception,
  a mock existing, or a snapshot regenerated from whatever the code now emits.
- **Controlled collaborators:** fake external boundaries where useful, but keep
  the behavior under test real. Understand the real collaborator's contract,
  error modes, and timing before replacing it.
- **Refactor tolerance:** tests should survive implementation changes that
  preserve behavior. Private-method calls and internal call-order assertions
  require a real contract reason.
- **Reachable path:** verify setup reaches the branch or interaction claimed.
  A green test that skips the assertion or swallows its failure proves nothing.

When a test's value is uncertain, introduce a minimal isolated failure that
violates its claimed guarantee, verify the test notices, and restore it. Use
such probes to resolve uncertainty, not as a mandatory action for every test.

Before removing or replacing coverage, identify the guarantee it protects.
Retain necessary protection at the appropriate level. Removal is reasonable
when the guarantee is obsolete, duplicated by adequate retained coverage, or
the assertion is vacuous; explain which case applies instead of preserving
test count as a goal. A simpler test is not equivalent if it drops the real
interaction, error path, or contract the old one exercised.
