-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# HintOnTheHook
Lesson 30-03: `hint` on two goals. It does not look for one lemma; it tries a list of tactics.
What does it report for each tactic it tried, and how do you tell the one that finished the goal
from the ones that only changed it?
-/
namespace HintOnTheHook

/--
info: Try these:
  [apply] 🎉️ exact two_mul_le_add_sq a b
  [apply] field_simp
  Remaining subgoals:
  ⊢ 2 * a * b ≤ a ^ 2 + b ^ 2
  [apply] norm_num
  Remaining subgoals:
  ⊢ 2 * a * b ≤ a ^ 2 + b ^ 2
  [apply] noncomm_ring
  Remaining subgoals:
  ⊢ 2 • (a * b) ≤ a * a + b * b
  [apply] ring_nf
  Remaining subgoals:
  ⊢ a * b * 2 ≤ a ^ 2 + b ^ 2
  [apply] abel_nf
  Remaining subgoals:
  ⊢ 2 * a * b ≤ a ^ 2 + b ^ 2
  [apply] add_group
  Remaining subgoals:
  ⊢ a * b * 2 ≤ a ^ 2 + b ^ 2
  [apply] group
  Remaining subgoals:
  ⊢ a * b * 2 ≤ a ^ 2 + b ^ 2
  [apply] field_simp
  Remaining subgoals:
  ⊢ 2 * a * b ≤ a ^ 2 + b ^ 2
-/
#guard_msgs (whitespace := lax) in
example (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  hint

/--
info: Try these:
  [apply] 🎉️ trivial
  [apply] norm_num
  Remaining subgoals:
  ⊢ q ∧ p
-/
#guard_msgs (whitespace := lax) in
example (p q : Prop) (hp : p) (hq : q) : q ∧ p := by
  hint

end HintOnTheHook
