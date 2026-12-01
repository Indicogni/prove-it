<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 09: model answer

**The flaw.** `gcdSub` is defined by well-founded recursion: its recursive calls are on
`b - a` and `a - b`, which are not pieces of the arguments, so Lean accepts it through the
measure `a + b` and a proof that the measure shrinks. Lean builds such a definition from the
measure and its proof and marks it **irreducible**: it does not unfold it while it checks a proof,
even on closed inputs such as `21` and `14` (lesson 09-03, misconception M93). The term
`rfl` asks Lean to see that `gcdSub 21 14` and `7` are the same by computation, and that
computation is exactly what Lean will not do here. So `./prove check 09-review` reports a type
mismatch at `rfl`: `rfl` proves "something equals itself", and Lean cannot make
`gcdSub 21 14 = 7` look like that. The check fails the same way on every run; this is not CI
flakiness, and the toolchain bump is not the cause.

The `#guard` line passes because `#guard` runs compiled code, the way a test does. That shows the
function returns 7 today; it is a test, not a proof, and it does not make the theorem's proof
work.

**The fix.** Follow the computation one call at a time with the equation Lean generates for
`gcdSub`: `rw [gcdSub]` replaces the call by the right-hand side of the definition, and `show`
names the call that the `if` reduces to (lesson 09-03, `demos/WfIrreducible.lean`).

```lean
  by
    rw [gcdSub]
    show gcdSub 7 14 = 7
    rw [gcdSub]
    show gcdSub 7 7 = 7
    rw [gcdSub]
    show gcdSub 0 7 = 7
    rw [gcdSub]
    rfl
```

The `show` lines matter. A bare `rw [gcdSub, gcdSub, gcdSub, gcdSub]` keeps rewriting inside the
branches that the `if` never takes, and leaves a goal too large to read. `decide` fails as well,
for the same reason as `rfl`: it cannot reduce `gcdSub 21 14`.

**The review comment (three sentences).**

> `rfl` cannot prove `gcdSub 21 14 = 7`, because `gcdSub` is defined by well-founded recursion
> (the measure `a + b`), and Lean does not unfold such a definition while it checks a proof, so
> the build fails with a type mismatch at `rfl` on every run: it is not CI flakiness. The
> `#guard` passes because it runs compiled code: it tests the function, it does not prove the
> theorem. Unfold one call at a time with `rw [gcdSub]` and name each next call with `show`,
> or, if the scheduler's proofs must compute, write the gcd by structural recursion (a fuel
> argument), which `rfl` and `decide` can run.

**Why the PR description did not help.** "Both sides are closed numbers, so Lean only has to
compute" is true for structurally recursive functions and false for this one; "flaky since the
toolchain bump" explains away a red build without reading it. Only the check describes the proof
the teammate wrote.
