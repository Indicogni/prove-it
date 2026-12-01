-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HalfInjective
Three statements about `half`, which divides by 2 and rounds down. Each one builds. Which of them
says "half never sends two different even numbers to the same value"? Which would also hold for a
function that sends every number to 0?
-/
namespace HalfInjective

/-- Divide by 2, rounding down. -/
def half (n : Nat) : Nat := n / 2

#eval half 2 -- @at halfTwo

#eval half 3 -- @at halfThree

theorem half_injOn_evens (a b : Nat) (ha : 2 ∣ a) (hb : 2 ∣ b) (h : half a = half b) :
    a = b := by
  unfold half at h
  omega

theorem half_congr (a b : Nat) (h : a = b) : half a = half b := by
  rw [h]

theorem every_function_congr (f : Nat → Nat) (a b : Nat) (h : a = b) : f a = f b := by
  rw [h]

theorem half_not_injective : ¬ ∀ a b : Nat, half a = half b → a = b := by
  intro h
  have h23 := h 2 3 (by decide)
  contradiction

end HalfInjective
