<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 30: model answer

**The flaw.** The statement casts too late. The teammate wrote the left side as
`(((m - n) ^ 2 : ℕ) : ℝ)`: the subtraction and the square are computed in `ℕ`, and only the result
is read as a real number. Subtraction in `ℕ` stops at zero, so for `m < n` the margin `m - n` is
`0` and the theorem says only `0 ≤ m ^ 2 + n ^ 2`. The theorem is true, and its proof is correct,
which is why the build was green; but it is weaker than the PR's claim. The notes need the real
margin `(m : ℝ) - n`, which is negative when `m < n`, and the theorem says nothing about it. The
course check shows the difference: at 2 and 5, the lemma proves a statement whose left side is
the cast of the natural number `(2 - 5) ^ 2`, written `↑((2 - 5) ^ 2)`, while the notes need
`(↑2 - ↑5) ^ 2`. Lean refuses with a type mismatch, the hidden difference of lesson 30-05: same
symbols, the cast in another place.

**The fix.** State the margin in `ℝ` and prove it there:

```lean
theorem margin_sq_le (m n : ℕ) : ((m : ℝ) - n) ^ 2 ≤ (m : ℝ) ^ 2 + (n : ℝ) ^ 2 := by
  rw [sub_sq, sub_add_eq_add_sub]
  exact sub_le_self _ (two_mul_counts_nonneg m n)
```

`sub_sq` multiplies out the square, `sub_add_eq_add_sub` moves `- 2 * ↑m * ↑n` to the end, and
`sub_le_self` says that taking away something nonnegative does not increase a number; the
nonnegative thing is `2 * ↑m * ↑n`, which the supplied `two_mul_counts_nonneg` covers (its proof,
above the region, uses `mul_nonneg`, `zero_le_two` and `Nat.cast_nonneg`). Other proofs pass too; the course check below the
region, now unchanged, elaborates. The teammate's route, proving in `ℕ` and crossing at the end,
cannot reach this statement, because the natural-number margin is the wrong number: that is the
lesson of the exercise.

**The review comment (three sentences).**

> The build is green because `margin_sq_le` is true, but it casts `(m - n) ^ 2` after
> subtracting in `ℕ`, where `2 - 5 = 0`, so for `m < n` it says nothing about the real margin the
> notes use. The course check at 2 and 5 shows it: Lean refuses the lemma for `(↑2 - ↑5) ^ 2`
> with a type mismatch whose two types differ only in where the cast arrow sits. Before calling a
> statement finished, use it once the way its readers will, at numbers where the hypotheses
> or the order matter, and read where every cast sits.

**Why the PR description did not help.** "No `sorry`, no warnings, standard axioms only" and
"nothing to witness" are all true, and none of them checks that the statement says what the notes
need. "It holds for every pair of counts, whichever of the two is larger" is also true, for the
wrong reason: when `m < n` it holds because its left side is `0`.
