-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
import Mathlib.Tactic.Ring
import Mathlib.Algebra.Ring.Parity
/-!
# DoublingMap
Lesson 32-03, the doubling map on the integers, `fun n : ℤ => 2 * n`. Is it injective? Is it
surjective? Which integers does it hit? Each answer is a theorem about every integer at once.
-/
namespace DoublingMap

/-- Different integers have different doubles. -/
theorem double_injective : Function.Injective (fun n : ℤ => 2 * n) := by
  intro a b h -- @at m1 -- @safe
  simp only at h -- @at m2
  omega

/-- Some integer is not a double. -/
theorem double_not_surjective : ¬ Function.Surjective (fun n : ℤ => 2 * n) := by
  intro h -- @safe
  obtain ⟨n, hn⟩ := h 1 -- @at m3
  simp only at hn -- @at m4
  omega

/-- The doubles are exactly the even integers. -/
theorem double_image : (fun n : ℤ => 2 * n) '' Set.univ = {m | Even m} := by
  ext m -- @safe
  constructor -- @safe
  · rintro ⟨n, -, rfl⟩ -- @at m5 -- @safe
    exact ⟨n, by ring⟩
  · rintro ⟨r, rfl⟩ -- @at m6 -- @safe
    exact ⟨r, Set.mem_univ r, by ring⟩

end DoublingMap
