-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AmGmCore
A worked example of the your-theorem capstone, mathematics thread, as it stood at milestone 5
(lesson 12-06), before Mathlib: the inequality of arithmetic and geometric means for two natural
numbers, squared so that it needs no square root and no division. Its main proof is still `sorry`
on purpose: this is the file the audit of milestone 5 read. `math/capstones/your-theorem/worked/AmGm.lean`
is where the thread ends. `capstones/your-theorem/worked/math.md` tells the story.
-/
namespace AmGmCore

/-! ## Milestone 1: tests -/

theorem test_equal : 4 * 5 * 5 = (5 + 5) * (5 + 5) := by decide
theorem test_apart : 4 * 1 * 9 < (1 + 9) * (1 + 9) := by decide
theorem test_zero : 4 * 0 * 7 ≤ (0 + 7) * (0 + 7) := by decide

#guard (List.range 40).all fun a => (List.range 40).all fun b => 4 * a * b ≤ (a + b) * (a + b)

/-! ## Milestone 2: the claim, in Lean -/

/-- For all natural numbers `a` and `b`, `4ab ≤ (a + b)²`. -/
theorem am_gm_sq (a b : Nat) : 4 * a * b ≤ (a + b) * (a + b) := sorry

/-! ## Milestone 3: the quantifiers of "the bound is reached" -/

/-- For every `a` there is a `b` with equality: `b = a`. -/
theorem am_gm_sq_attained (a : Nat) : ∃ b, 4 * a * b = (a + b) * (a + b) :=
  ⟨a, by simp only [Nat.add_mul, Nat.mul_add, Nat.mul_assoc]; omega⟩

/-- The swapped order is false: no single `b` gives equality for every `a`. -/
theorem am_gm_sq_attained_swapped_false : ¬ ∃ b, ∀ a, 4 * a * b = (a + b) * (a + b) := by
  intro ⟨b, h⟩
  have h0 := h 0
  have h1 := h 1
  cases b with
  | zero => simp at h1
  | succ k => simp [Nat.add_mul, Nat.mul_add] at h0

/-! ## Milestone 5: a wrong version the statement rejects -/

/-- The strict version is false at `a = b = 0`, so `≤` is the right relation. -/
theorem am_gm_sq_strict_false : ¬ ∀ a b : Nat, 4 * a * b < (a + b) * (a + b) :=
  fun h => absurd (h 0 0) (by decide)

end AmGmCore
