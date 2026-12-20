---
name: systematic-debugging
description: "Use when investigating a bug, unexpected behavior, failing test or check, performance regression, or repeated unsuccessful fixes."
metadata:
  category: debugging
  triggers: bug, failed test, regression, slow, repeated fix failure
---

# Diagnose Before Fixing

Build evidence for the mechanism causing the reported symptom, then change it.
Load this method automatically on unexpected failures; do not wait for the owner
to request debugging by name. Preserve unrelated work and the user's actual
reported outcome throughout the investigation.

## 1. Establish a useful failure signal

Read the exact error and relevant context. Find the smallest repeatable check
that exercises this failure: an existing test, request, CLI invocation, browser
interaction, trace replay, or isolated harness. Confirm it reaches the user's
symptom rather than a nearby failure. Record the command/input and observed
result; redact credentials and private payload fields before showing output.

Make the loop faster and more discriminating where practical. Minimize the
scenario without removing the mechanism. For intermittent failures, record
conditions and observed reproduction rates rather than pretend determinism.
For performance, establish a representative baseline and measurement first.

If reproduction is unavailable, inspect existing logs, code, deployments, and
authoritative evidence to narrow the uncertainty. State what remains unproven.
Ask for missing access or instrumentation approval only when it is necessary;
do not present an untested hypothesis as a confirmed cause or successful fix.

## 2. Find and test the mechanism

Check relevant recent changes and a working comparison. Trace inputs through
the failing call path. Use [root-cause tracing](root-cause-tracing.md) when the
visible error is far from the original invalid state.

For ambiguous causes, form a short ranked set of hypotheses with predictions.
Test one variable at a time; use a debugger, targeted instrumentation, or a
differential check that distinguishes those predictions. Avoid bulk logging or
changes that make it impossible to tell which hypothesis was right. Redact
secrets; never dump the full environment to diagnose propagation.

After two fixes that failed, stop patching: say what each attempt ruled out,
reproduce the failure in its smallest form, and name the observation that
would decide the next fix. An
architectural change requires evidence and appropriate scope/authorization,
not an arbitrary count of failed attempts.

## 3. Fix and protect the actual behavior

When the failure shows in the running product and the brief names no test for
it, the fix is proved by rerunning that scenario in the product; add a test only
for what would break without anyone seeing it (`shared-agents.md` rule 26).
Otherwise load `test-driven-development` for regression protection. Prefer a
focused test that exercises the real failing interaction and fails before the fix. If the
available boundary cannot reproduce it, use the direct reproduction and report
the automated coverage gap; a shallow helper test is not equivalent evidence.

Fix the cause and examine its relevant other occurrences. Rerun the original
scenario as well as the focused regression check, including the unminimized
input when minimization could hide an interaction. Preserve meaningful existing
coverage and use required CI for the final full suite.

## 4. Clean up and state the result

Remove this investigation's temporary instrumentation and restore any isolated
failure probes. Preserve useful evidence in the existing issue/PR or plan.
Explain the confirmed cause, changed behavior, actual checks, and remaining
uncertainty. Load `verification-before-completion` before claiming the bug is
fixed, then continue the authorized task through review and delivery.

Other optional techniques: [condition-based waiting](condition-based-waiting.md)
for timing problems and [defense in depth](defense-in-depth.md) when additional
validation is justified by the failure mechanism.
