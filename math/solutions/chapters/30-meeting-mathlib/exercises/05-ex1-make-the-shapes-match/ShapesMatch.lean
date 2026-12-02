-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ShapesMatch
Warm-up for lesson 30-05. Three goals, each one step away from a Mathlib lemma whose statement
says nearly what the goal says. The difference is in what the printer hides or in how the goal
is written: a `≥`, a `Finset`, Mathlib's definition of a prime. Make the shapes match, then use
the lemma. Each theorem is applied once at the end, to show that its hypotheses can hold.
-/
namespace ShapesMatch

/-- If `b` is at most `a`, the difference `a - b` is at least zero, written with `≥`. -/
theorem diff_ge (a b : ℝ) (h : b ≤ a) : a - b ≥ 0 := by
  -- >>> GAP g1 (warm-up): show the difference is at least zero, using `rw`.
  rw [ge_iff_le, sub_nonneg]
  exact h
  -- <<< GAP g1

/-- A natural number below `5` is a member of the finite set `Finset.range 5`. -/
theorem in_range (x : ℕ) (h : x < 5) : x ∈ Finset.range 5 := by
  -- >>> GAP g2 (warm-up): show that `x` is a member of the finite set.
  exact Finset.mem_range.mpr h
  -- <<< GAP g2

/-- A number that divides a prime `p` is `1` or `p` itself. -/
theorem prime_divisor (p m : ℕ) (hp : p.Prime) (hm : m ∣ p) : m = 1 ∨ m = p := by
  -- >>> GAP g3 (warm-up): show that the divisor `m` is `1` or `p`.
  exact (Nat.prime_def.mp hp).2 m hm
  -- <<< GAP g3

/-- `diff_ge` applied to `0 ≤ 1`. -/
theorem diff_ge_witness : (1 : ℝ) - 0 ≥ 0 :=
  diff_ge 1 0 zero_le_one

/-- `in_range` applied to `0 < 5`. -/
theorem in_range_witness : 0 ∈ Finset.range 5 :=
  in_range 0 (by decide)

/-- `prime_divisor` applied to the prime `2` and its divisor `1`. -/
theorem prime_divisor_witness : 1 = 1 ∨ 1 = 2 :=
  prime_divisor 2 1 Nat.prime_two (one_dvd 2)

end ShapesMatch
