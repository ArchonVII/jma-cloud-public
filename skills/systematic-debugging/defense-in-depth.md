# Validation at meaningful boundaries

Add another check only when it protects a distinct invariant or trust boundary.
Repeated validation throughout one trusted call chain can obscure ownership,
duplicate behavior, and create maintenance work without catching another failure.

For each proposed check, identify:
- The invalid state and how this boundary could actually receive it.
- Which existing check or type guarantee does not protect this path.
- The contract for rejecting, recovering, or reporting that state.
- A focused scenario demonstrating that this check catches the distinct failure.

For example, an API validates an external directory argument; a destructive
filesystem operation may independently enforce containment because it can be
called through other paths. Internal helpers need not repeat the same empty
string check unless their own public contract requires it.

For filesystem containment, use a path-aware relative/ancestor comparison.
A string prefix test accepts sibling names such as `temp-other` under `temp`;
resolve links where relevant to the operation's threat model.

Debug logging provides evidence, not validation. Remove temporary logging after
investigation, and retain only justified diagnostics without secrets. Avoid
claims that extra layers make every future occurrence impossible.