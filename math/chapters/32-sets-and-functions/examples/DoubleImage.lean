-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# DoubleImage
Lesson 32-03, the lab. The goal says `x * 2` lies in the image of `s` under doubling. The library
fact `Set.mem_image_of_mem` gives `(fun n => 2 * n) x` in that image: the same number, written the
other way round. Which first moves close the gap, and what does each one leave?
-/
namespace DoubleImage

/-- Doubling any element of `s` lands in the image of `s` under doubling, whichever side the 2 is
written on. -/
theorem double_mem (s : Set ℕ) (x : ℕ) (hx : x ∈ s) : x * 2 ∈ (fun n => 2 * n) '' s := by
  convert Set.mem_image_of_mem (fun n => 2 * n) hx using 1 -- @at c1
  exact Nat.mul_comm x 2 -- @at c2

end DoubleImage
