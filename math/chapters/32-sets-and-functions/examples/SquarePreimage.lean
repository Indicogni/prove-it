-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
import Mathlib.Tactic.Linarith
/-!
# SquarePreimage
Lesson 32-03, commit a. The squaring map on the integers sends `x` to `x * x`. Which integers does
it send into the set `{4}`? And which natural numbers does doubling send into `{3}`? Both answers
are proved for every input; nothing here computes a list of them.
-/
namespace SquarePreimage

/-- An integer lies in the preimage of `{4}` under squaring exactly when it is one of two
numbers. -/
theorem mem_square_preimage_four (a : ℤ) :
    a ∈ (fun x : ℤ => x * x) ⁻¹' {4} ↔ a = 2 ∨ a = -2 := by
  constructor -- @at p0 -- @safe
  · intro h -- @at p1 -- @safe
    change a * a = 4 at h -- @at p2 -- @safe
    have h' : (a - 2) * (a + 2) = 0 := by linarith -- @at p4 -- @safe
    rcases mul_eq_zero.mp h' with h2 | h2 -- @at p5 -- @safe
    · left -- @at p6 -- @choice
      linarith -- @at p7 -- @safe
    · right -- @at p8 -- @choice
      linarith -- @at p9 -- @safe
  · rintro (rfl | rfl) -- @at p10 -- @safe
    · rfl -- @at p11 -- @safe
    · rfl -- @at p12 -- @safe

/-- No natural number lies in the preimage of `{3}` under doubling. -/
theorem not_mem_double_preimage_three (a : ℕ) : a ∉ (fun n : ℕ => 2 * n) ⁻¹' {3} := by
  intro h -- @safe
  change 2 * a = 3 at h -- @at p3
  omega

end SquarePreimage
