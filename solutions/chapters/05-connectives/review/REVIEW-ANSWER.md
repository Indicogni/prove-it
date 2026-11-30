<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 05: model answer

**The flaw.** After `intro hDelete` the goal is `False`. The rule `suspendRule` has the type
`suspended → ¬canEdit`, and `¬canEdit` is `canEdit → False`, so its conclusion `False` sits
behind two arrows. `apply suspendRule` matches that conclusion with the goal and leaves one new
goal for each premise: `suspended` and `canEdit`. Lean tags both new goals `a`; the unsolved one is `canEdit`. The teammate's
`exact hSuspended` closes the first goal only, and Lean reports the second as unsolved. The
witness was fine; the proof was not finished.

**The fix.** Close both goals, one bullet each:

```lean
  intro hDelete
  apply suspendRule
  · exact hSuspended
  · exact deleteRule hDelete
```

**The review comment (three sentences).**

> `apply suspendRule` on the goal `False` leaves two goals, not one, because the rule's
> conclusion `False` sits behind two arrows (`suspended →` and the `canEdit →` hidden inside
> `¬canEdit`), and `apply` asks for every premise it skips. Your `exact hSuspended` closes the
> first, so the build fails with `canEdit` still open; `deleteRule hDelete` closes it. Count the
> goals after every `apply` on a hypothesis (or write the whole term,
> `exact suspendRule hSuspended (deleteRule hDelete)`), and the trap cannot hide.

**Why the PR description did not help.** "Three lines, no axioms" describes the proof the
teammate meant to write, and "the toolchain bump" explains away a red build without reading it.
Only the check describes the proof they wrote.
