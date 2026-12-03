---
id: 30-05-ex1
tier: warm-up
minutes: 5
lesson: 30-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Make the shapes match

Three goals. Each is one or two lines away from a Mathlib lemma that says nearly what the goal says. Each time, the difference is one of the hidden differences of lesson 30-05: a `≥` where the lemma has `≤`, a finite set where you hold a `<`, and Mathlib's definition of a prime where you expect the textbook one.

1. `diff_ge` (GAP `g1`): from `h : b ≤ a`, prove `a - b ≥ 0` over the real numbers. Use `rw`: the check requires it in this proof. `exact sub_nonneg.mpr h` would also close the goal, because `exact` sees through `≥`. The point of this item is the fix for `rw`, which does not: you will meet goals where the pattern sits inside a larger expression and only a rewrite reaches it. Read the error `rw [sub_nonneg]` gives here on its own before you fix it.
2. `in_range` (GAP `g2`): from `h : x < 5`, prove `x ∈ Finset.range 5`. `exact h` is refused; the card of `Finset.mem_range` says which direction of which iff you need.
3. `prime_divisor` (GAP `g3`): from `hp : p.Prime` and `hm : m ∣ p`, prove `m = 1 ∨ m = p`. Mathlib's `Nat.Prime p` is not written as "2 ≤ p, and every divisor is 1 or p". A bridge lemma connects the two, such as `Nat.prime_def`, whose card is in `demos/HiddenDifferences.lean`; any lemma that goes from `Nat.Prime p` to a statement about the divisors of `p` counts. The one-step shortcut `Nat.Prime.eq_one_or_self_of_dvd` is turned off, so that you read a bridge's card and take the part you need out of it.

The search tactics (`exact?`, `apply?`, `rw?`, `show_term`, `hint`), `simp` in all its forms (`simpa` too), `omega`, `decide` and `grind` are turned off. The last three theorems in the file are supplied. Each applies one of yours to numbers whose hypotheses hold; they pass once your proofs do.

The file is `math/chapters/30-meeting-mathlib/exercises/05-ex1-make-the-shapes-match/ShapesMatch.lean`.

Done when: `./prove check 30-05-ex1` prints "goal met: pass".
