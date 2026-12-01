-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ForallBasics
Warm-up 06-01-ex1. A worked proof (`use_at_two`) uses a hypothesis about every number at one
number. The faded proofs do the same at another number (`use_at_three`), and prove a `∀` by
naming an arbitrary number (`any_value`). `P` and `Q` stand for any properties of numbers.
-/
namespace ForallBasics

/-- Worked proof: `h` speaks about every number, and `h2` says that 2 has `P`. Read it before the
next theorem. -/
theorem use_at_two (P Q : Nat → Prop) (h : ∀ n, P n → Q n) (h2 : P 2) : Q 2 := by
  have hTwo := h 2
  exact hTwo h2

/-- The same move at 3. -/
theorem use_at_three (P Q : Nat → Prop) (h : ∀ n, P n → Q n) (h3 : P 3) : Q 3 := by
  -- >>> GAP g1 (warm-up): use h at 3, then hand it h3.
  exact h 3 h3
  -- <<< GAP g1

/-- Every number that has `P` has `P`. -/
theorem any_value (P : Nat → Prop) : ∀ n, P n → P n := by
  -- >>> GAP g2 (warm-up): name an arbitrary n and its hypothesis, then close the goal.
  intro n hn
  exact hn
  -- <<< GAP g2

/-- Witness for `use_at_two`: the theorem itself with `P` and `Q` both the property "is at least
0", which every number has. -/
theorem use_at_two_witness : 0 ≤ 2 :=
  use_at_two (fun n => 0 ≤ n) (fun n => 0 ≤ n) (fun _ h => h) (Nat.zero_le 2)

/-- Witness for `use_at_three`: the same values at 3. -/
theorem use_at_three_witness : 0 ≤ 3 :=
  use_at_three (fun n => 0 ≤ n) (fun n => 0 ≤ n) (fun _ h => h) (Nat.zero_le 3)

end ForallBasics
