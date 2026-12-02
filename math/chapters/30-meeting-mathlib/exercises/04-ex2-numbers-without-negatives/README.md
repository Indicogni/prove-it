---
id: 30-04-ex2
tier: core
minutes: 8
lesson: 30-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Numbers without negatives

`sub_nonneg` says `0 ≤ a - b ↔ b ≤ a`, and its card starts `[AddGroup α]`: it is stated for types where every number has a negative. The integers are one. The natural numbers are not, and on `ℕ` subtraction stops at `0` when the second number is larger. So the integer lemma does not apply to `ℕ`, and you find the natural-number lemmas that do.

1. `int_gap`: from `h : 0 ≤ a - b`, prove `b ≤ a` over `ℤ` with one `exact` line that uses `sub_nonneg`. Which direction of the iff do you need here: `.mp` (left to right) or `.mpr` (right to left)?
2. `nat_gap_back`: over `ℕ`, prove `b + (a - b) = a` from `h : b ≤ a`. First try the group lemma `add_sub_cancel` (its card is pinned in `math/chapters/30-meeting-mathlib/demos/NatSubHasNoGroup.lean`: `a + (b - a) = b`, for types with `[AddCommGroup G]`) and read the message: which square-bracket argument has no answer? Then find the natural-number lemma on the next rungs of the ladder (lesson 30-03): guess it, since core Lean's natural-number lemmas start `Nat.` and the name describes the conclusion (add, subtract, cancel); or ask Loogle for the shape, `?b + (?a - ?b) = ?a`, and pick a result about `ℕ`. Read its card before you apply it: does it take `h`?
3. `nat_gap_nonneg`: over `ℕ`, prove `0 ≤ a - b`, with no hypothesis. Why does this one need none? A natural-number lemma that says "every natural number is at least zero" closes it: `zero` and `le`, in the order of the conclusion.

Each proof is one `exact` line. The search tactics (`exact?`, `apply?`, `rw?`, `show_term`, `hint`), `simp` in all its forms, `omega`, `decide` and `grind` are turned off here: you find each name with the convention of lesson 30-02 or with Loogle, and confirm it with `#check` in a scratch file of your own under `math/my-proofs/` (run `./prove my-proofs init --math` once to create it). The exercise file must stay as supplied outside its GAPs.

The two last theorems are supplied. Each applies one of yours where its hypothesis holds; they pass once your proofs do.

The file is `math/chapters/30-meeting-mathlib/exercises/04-ex2-numbers-without-negatives/NumbersWithoutNegatives.lean`.

Done when: `./prove check 30-04-ex2` prints "goal met: pass".
