-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace NatClaims.Hidden
open NatClaims

/-- The refutation of claim 1 also refutes the stronger claim that asks `m` to stay below 100. -/
-- @lesson 06-06
theorem no_bounded_divides_below : ¬ ∀ n : Nat, ∃ m : Nat, n ∣ m ∧ m < n ∧ m < 100 := by
  intro h
  apply divides_below_neg
  intro n
  obtain ⟨m, hd, hm, _⟩ := h n
  exact ⟨m, hd, hm⟩

/-- Claim 2 at every `n`: its witness depends on `n`, so every number has a number at most it. -/
-- @lesson 06-05
theorem at_most_each : ∀ n : Nat, ∃ m : Nat, m ≤ n := by
  intro n
  obtain ⟨m, hm, _⟩ := level_for_each n
  exact ⟨m, hm⟩

/-- Claim 3 used at values: open its box and apply the inner `∀` at `9` and at `4`. -/
-- @lesson 06-03
theorem leaves_nine_and_four : ∃ m : Nat, 9 - m = 9 ∧ 4 - m = 4 := by
  obtain ⟨m, hm⟩ := subtracts_nothing
  exact ⟨m, hm 9, hm 4⟩

/-- The refutation of claim 4 also refutes the stronger claim that adds `m < 50`. -/
-- @lesson 06-06
theorem no_small_level_for_all : ¬ ∃ m : Nat, ∀ n : Nat, m ≤ n ∧ n ≤ m ∧ m < 50 := by
  rintro ⟨m, hm⟩
  apply one_level_for_all_neg
  exact ⟨m, fun n => ⟨(hm n).1, (hm n).2.1⟩⟩

end NatClaims.Hidden
