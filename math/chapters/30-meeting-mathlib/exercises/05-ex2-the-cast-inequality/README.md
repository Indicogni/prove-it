---
id: 30-05-ex2
tier: core
minutes: 8
lesson: 30-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The cast inequality, moved

Two statements about natural numbers read as other numbers. In each, a cast sits where the lemma you need does not expect it. Move it, then use the lemma.

1. `two_mul_le_cast_sum` (GAP `g1`): the two-squares inequality, but the right side is computed in `ℕ` and then cast to `ℝ` as one number: `2 * (m : ℝ) * n ≤ ((m ^ 2 + n ^ 2 : ℕ) : ℝ)`. First try `exact two_mul_le_add_sq (m : ℝ) n` alone and read the type mismatch: where is the cast arrow `↑` in each line? Then put `simp?` on a line before it. `simp?` prints a `simp only [...]` line that moves the casts; replace `simp?` by that line, because `simp?` itself is turned off in the final answer.
2. `cast_of_difference` (GAP `g2`): from `h : b ≤ a`, prove that the natural-number difference `a - b`, cast to `ℤ`, is the integer difference `(a : ℤ) - b`. Subtraction in `ℕ` stops at zero, so this holds only because of `h`. Find the cast lemma for a difference on the lesson's cards and read which hypothesis it takes. `omega` would close this goal without showing where `h` is needed, so it is turned off.

The search tactics (`exact?`, `apply?`, `rw?`, `show_term`, `hint`, `simp?`), bare `simp`, `simp_all`, `simpa`, `omega`, `decide` and `grind` are turned off; `simp only [...]` and `rw [...]` are allowed. The last theorem in the file is supplied: it applies `cast_of_difference` to numbers whose hypothesis holds.

The file is `math/chapters/30-meeting-mathlib/exercises/05-ex2-the-cast-inequality/CastInequality.lean`.

Done when: `./prove check 30-05-ex2` prints "goal met: pass".
