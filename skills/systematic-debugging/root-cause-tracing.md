# Trace the failing value or state

Use this when the visible error is far from the initiating action.

1. Start at the observed failure and identify its actual inputs and state.
2. Trace the callers or events that supplied them. Compare with a working path,
   including initialization order, retries, and asynchronous transitions.
3. Find the first point where behavior diverges from the intended contract.
   Test a prediction that distinguishes that mechanism from alternatives.
4. Fix the responsible boundary and rerun the original interaction. Add another
   guard only for a distinct failure path; see [boundary validation](defense-in-depth.md).

Example: a filesystem operation receives an empty working directory because a
test reads a fixture before setup. Trace fixture creation and access order,
rather than assuming the filesystem library caused the failure. A getter that
rejects premature access may protect that fixture's contract.

Use a debugger or narrow temporary instrumentation when static tracing is
insufficient. Capture only relevant redacted inputs, timing, and call stacks;
never dump the full environment. Run the focused reproduction with the
repository's actual harness, not a generic full-suite command.

If the original trigger cannot be established, label the hypothesis and evidence
gap. An authorized containment fix may still be useful, but is not proof of a
root-cause fix. Remove temporary probes after collecting their results.