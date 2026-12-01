<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 07: model answer

**The flaw.** The teammate's mathematics is right and their last step is not. After the supplied
`show` line the goal is `0 * e.eval = 0`, and `rw [Nat.mul_comm]` turns it into
`e.eval * 0 = 0`, as `./prove check 07-review` prints under "unsolved goals". That goal is true
by computation: `*` on `Nat` recurses on its second argument, and a zero there ends the
recursion (lesson 07-01). But the `rfl` that `rw` tries after rewriting is a cheap one: it
does not run the definition of `+` or `*` on an unknown number, and `e.eval` is one, since `e` is
a variable. It computes with numerals, so a goal such as `2 * 3 = 6` would close, but not
`e.eval * 0 = 0` (lesson 07-02, `demos/RwStopsShort.lean` and its deeper fold
`demos/RwCheapRfl.lean`, which pins `b * 0 = 0` staying open). So `rw`
stops, and Lean reports the goal as unsolved at the `by` of the theorem. Nothing depends on the
environment; the build cache has nothing to do with it.

**The fix.** Finish the computation with the tactic `rfl`, which unfolds ordinary definitions such as `*` (default transparency), unlike the reducible-only `rfl` inside `rw`:

```lean
  rw [Nat.mul_comm]
  rfl
```

A rewrite repair works too, with the rule whose left side is in the goal: `rw [Nat.mul_comm, Nat.mul_zero]`, or `rw [Nat.zero_mul]` on its own (both cards are in `demos/PrintEquality.lean`).

`omega` alone also closes `0 * e.eval = 0`: a product with the fixed number `0` is inside its
territory (lesson 07-05).

**The review comment (three sentences).**

> After `rw [Nat.mul_comm]` the goal is `e.eval * 0 = 0`, and the build fails because that goal
> is still open, not because of the cache. It is true by computation, but the `rfl` that `rw`
> tries after rewriting does not run `*` on an unknown number, so it leaves it open. Add the
> tactic `rfl` on the next line, and when a rewrite should leave a goal that holds by
> computation, read the goal after the `rw` line before assuming `rw` closed it.

**Why the PR description did not help.** "`rw` always tries `rfl`" is true, and "that `rfl` sees
the zero" is the belief the check refutes. The description explains a red build away instead of
reading it.
