-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# ConvertTooDeep
Lesson 32-03, read the error. The goal says `x * 2` lies in the image of `s` under doubling. The
library fact `Set.mem_image_of_mem` gives `(fun n => 2 * n) x` in that image: the same number,
written the other way round. A teammate closes the gap with `convert`, then proves the difference
with `Nat.mul_comm`. Which goals did `convert` leave, and why does the last line fail?
-/
namespace ConvertTooDeep

theorem double_mem (s : Set ℕ) (x : ℕ) (hx : x ∈ s) : x * 2 ∈ (fun n => 2 * n) '' s := by
  convert Set.mem_image_of_mem (fun n => 2 * n) hx -- @at d1
  exact Nat.mul_comm x 2

end ConvertTooDeep
