-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# SquareOmega
Lesson 00-02: the claim that `x * x` is never below zero, for every integer `x`, negative
ones included, and a proof attempt with one step, `omega`. Does Lean accept it? If it stops,
does that make the claim false? Read-only: the tactics here are taught in later chapters.
-/
namespace SquareOmega

/-- The claim, for every `x`: the square of `x` is at least zero. -/
theorem square_nonneg (x : Int) : 0 ≤ x * x := by
  omega -- @at s1

/-- The same claim, with different steps: take `x` at least zero and `x` at most zero in turn. -/
theorem square_nonneg' (x : Int) : 0 ≤ x * x := by
  rcases Int.le_total 0 x with h | h
  · exact Int.mul_nonneg h h
  · exact Int.mul_nonneg_of_nonpos_of_nonpos h h

end SquareOmega
