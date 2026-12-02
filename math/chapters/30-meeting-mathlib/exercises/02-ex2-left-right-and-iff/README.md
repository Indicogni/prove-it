---
id: 30-02-ex2
tier: core
minutes: 8
lesson: 30-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Left, right, and iff

Four facts about real numbers. Each is one `exact` line built from Mathlib names, and each tests a part of the naming convention that a guess alone cannot settle. Guess, then `#check` in a scratch file of your own under `math/my-proofs/` (run `./prove my-proofs init --math` once to create it; the exercise file must stay as supplied outside its GAPs), then write the line.

1. `add_both_sides` (GAP `g1`): from `h : a ≤ b`, prove `c + a + d ≤ c + b + d`. Lean reads `c + a + d` as `(c + a) + d`. Build it from the inside: first put `c` on the left of `a` and `b`, then put `d` on the right of the result, by passing the inner application to the outer lemma, as the lesson's `triple_pos` passes `mul_pos ha hb` to `mul_pos`. Mathlib has `add_le_add_left` and `add_le_add_right`; their cards say which side each one adds on. Use both.
2. `diff_nonpos` (GAP `g2`): from `h : a ≤ b`, prove `a - b ≤ 0`. Lesson 30-02 printed the card for "a difference is at least zero"; this goal says "a difference is at most zero", with the word for `≤ 0` from the lesson's section on comparisons with zero. Spell the name, `#check` it, and read whether it is an iff. Take the direction you need out of it with `.mp` or `.mpr`.
3. `both_below` (GAP `g3`): from `h : max a b ≤ c`, prove `a ≤ c ∧ b ≤ c`. Here the name ends in `_iff`. Which direction of the iff starts from `h`?
4. `squeeze_eq` (GAP `g4`): two inequalities, each the other way round, give an equation. The name is about a property of the order `≤`, not about `eq`: lesson 30-02's table of words gives it.

Each proof must be a single tactic. The search tactics (`exact?`, `apply?`, `rw?`, `show_term`, `hint`), `simp` in all its forms, `omega`, `decide` and `grind` are turned off. In `add_both_sides`, both `add_le_add_left` and `add_le_add_right` must appear: that is the skill this item practises.

The last four theorems in the file are supplied. Each applies one of yours to small numbers whose hypotheses hold; they pass once your proofs do.

The file is `math/chapters/30-meeting-mathlib/exercises/02-ex2-left-right-and-iff/LeftRightIff.lean`.

Done when: `./prove check 30-02-ex2` prints "goal met: pass".
