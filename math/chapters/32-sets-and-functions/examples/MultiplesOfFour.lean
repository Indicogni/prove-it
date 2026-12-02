-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# MultiplesOfFour
Lesson 32-01, math lens: the multiples of four inside the multiples of two, once with `∣` and once
with remainders. What is the goal after `intro n hn`, and which fact about `n` does `hn` hold?
-/
namespace MultiplesOfFour

/-- Every multiple of four is a multiple of two. -/
theorem four_sub_two : {n : ℕ | 4 ∣ n} ⊆ {n | 2 ∣ n} := by
  intro n hn -- @at m1 -- @safe
  exact Nat.dvd_trans ⟨2, rfl⟩ hn -- @at m2

/-- The same inclusion, written with remainders. -/
theorem rem_four_sub_rem_two : {n : ℕ | n % 4 = 0} ⊆ {n | n % 2 = 0} := by
  intro n hn -- @at r1 -- @safe
  have h : n % 4 = 0 := hn -- @at r2
  change n % 2 = 0 -- @at r3
  omega -- @at r4

end MultiplesOfFour
