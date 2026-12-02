-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Zify
import Mathlib.Tactic.Qify
import Mathlib.Tactic.Lift
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NthRewrite

/-!
# PythagCast
Warm-up for lesson 31-02. A worked proof, `pythag_real`, carries a Pythagorean triple of natural
numbers into the real numbers with one cast tactic. Adapt it: carry the same fact into the
integers, carry it back from the reals, carry a strict comparison back, and carry a subtraction
across. Each theorem is applied once at the end, to show that its hypothesis can hold.
-/
namespace PythagCast

/-- A model to adapt: a Pythagorean triple of natural numbers is still one in `ℝ`. -/
theorem pythag_real (a b c : ℕ) (h : a ^ 2 + b ^ 2 = c ^ 2) :
    (a : ℝ) ^ 2 + (b : ℝ) ^ 2 = (c : ℝ) ^ 2 := by
  exact_mod_cast h

/-- The same triple, cast into `ℤ`. -/
theorem pythag_int (a b c : ℕ) (h : a ^ 2 + b ^ 2 = c ^ 2) :
    (a : ℤ) ^ 2 + (b : ℤ) ^ 2 = (c : ℤ) ^ 2 := by
  -- >>> GAP g1 (warm-up): the model, with the target type changed.
  exact_mod_cast h
  -- <<< GAP g1

/-- The way back: a triple stated among the casts into `ℝ` is a triple of natural numbers. -/
theorem pythag_nat (a b c : ℕ) (h : (a : ℝ) ^ 2 + (b : ℝ) ^ 2 = (c : ℝ) ^ 2) :
    a ^ 2 + b ^ 2 = c ^ 2 := by
  -- >>> GAP g2 (warm-up): the fact is about `ℝ`, the goal about `ℕ`.
  exact_mod_cast h
  -- <<< GAP g2

/-- A sum computed in `ℕ` and cast into `ℝ` is `x`, so `a` is `x` minus `b`, among the reals. -/
theorem sub_of_cast_add (a b : ℕ) (x : ℝ) (h : ((a + b : ℕ) : ℝ) = x) : (a : ℝ) = x - b := by
  -- >>> GAP g3 (warm-up): `h` holds one cast around a sum; the goal solves for `a`.
  push_cast at h
  rw [← h]
  simp
  -- <<< GAP g3

/-- A difference of natural numbers that does not stop at 0 survives the cast into `ℝ`. -/
theorem cast_sub_of_le (a b : ℕ) (h : b ≤ a) : ((a - b : ℕ) : ℝ) = (a : ℝ) - b := by
  -- >>> GAP g4 (warm-up): a subtraction under the cast; `h` is not the goal in another type.
  push_cast [h]
  rfl
  -- <<< GAP g4

/-- `pythag_int` applied to the triple 3, 4, 5. -/
theorem pythag_int_witness : ((3 : ℕ) : ℤ) ^ 2 + ((4 : ℕ) : ℤ) ^ 2 = ((5 : ℕ) : ℤ) ^ 2 :=
  pythag_int 3 4 5 (by decide)

/-- `pythag_nat` applied to 3, 4, 5, whose real hypothesis comes from the model. -/
theorem pythag_nat_witness : 3 ^ 2 + 4 ^ 2 = 5 ^ 2 :=
  pythag_nat 3 4 5 (pythag_real 3 4 5 (by decide))

/-- `sub_of_cast_add` applied to 2 and 3, whose sum is 5. -/
theorem sub_of_cast_add_witness : ((2 : ℕ) : ℝ) = 5 - ((3 : ℕ) : ℝ) :=
  sub_of_cast_add 2 3 5 (by norm_num)

/-- `cast_sub_of_le` applied to 5 and 3. -/
theorem cast_sub_of_le_witness : ((5 - 3 : ℕ) : ℝ) = ((5 : ℕ) : ℝ) - ((3 : ℕ) : ℝ) :=
  cast_sub_of_le 5 3 (by decide)

end PythagCast
