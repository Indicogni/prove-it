---
id: 30-05-ex3
tier: stretch
minutes: 15
lesson: 30-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two routes to the cast

One statement, the cast inequality with both sides cast from `ℕ` to `ℝ`:

`((2 * m * n : ℕ) : ℝ) ≤ ((m ^ 2 + n ^ 2 : ℕ) : ℝ)`

Prove it twice, by two routes that cross from `ℕ` to `ℝ` at different moments.

1. `cast_route` (GAP `g1`): stay in `ℕ`, then cross at the end. `two_mul_le_add_sq` applies to natural numbers too (lesson 30-04 showed that ℕ answers every one of its instance arguments), and one cast lemma turns an inequality between two natural numbers into an inequality between their casts: `Nat.cast_le`, whose card is in lesson 30-05 and in `math/chapters/30-meeting-mathlib/demos/HiddenCards.lean`. Write the proof as a term, with no `by`: the check requires it.
2. `cast_route_real` (GAP `g2`): cross first. Move every cast inward with `simp only [...]` (find the list with `simp?` while you work, then replace it), then apply `two_mul_le_add_sq` to real numbers. The check requires `simp only`, `Nat.cast_mul` and `two_mul_le_add_sq` here, and refuses `cast_route`. It also refuses the names that would carry the inequality back to `ℕ`: `Nat.cast_le`, `Nat.cast_lt`, `Nat.cast_inj`, and the order maps `Nat.mono_cast`, `Nat.strictMono_cast` and `Nat.castOrderEmbedding`. The check reads names, so it cannot tell every route apart: the exercise is to do the work in `ℝ`, and the list only refuses the usual ways back.

Then answer, in `NOTES.md` under 30-05 or on paper: which route asked Lean for the instances of `two_mul_le_add_sq` on ℕ, and which on ℝ? In route one, why did no cast need to move?

The search tactics, `simp?` in the final answer, bare `simp`, `simp_all`, `simpa`, `omega`, `decide` and `grind` are turned off. Neither theorem has hypotheses, so the item has no witness.

The file is `math/chapters/30-meeting-mathlib/exercises/05-ex3-two-routes-to-the-cast/TwoRoutes.lean`.

Done when: `./prove check 30-05-ex3` prints "goal met: pass".
