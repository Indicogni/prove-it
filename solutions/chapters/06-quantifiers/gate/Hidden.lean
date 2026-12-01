-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Alternations.Hidden
open Alternations

/-- Claim 1 at every `n`: its witness depends on `n`, so every number divides some number. -/
-- @lesson 06-05
theorem multiple_of_each : ∀ n : Nat, ∃ m : Nat, n ∣ m := by
  intro n
  obtain ⟨m, hm, _⟩ := partner_for_each n
  exact ⟨m, hm⟩

/-- Claim 2 used at values: open its box and apply the inner `∀` at `3` and at `8`. -/
-- @lesson 06-03
theorem leaves_three_and_eight : ∃ m : Nat, 3 + m = 3 ∧ 8 + m = 8 := by
  obtain ⟨m, hm⟩ := adds_nothing
  exact ⟨m, hm 3, hm 8⟩

/-- The refutation of claim 3 also refutes the stronger claim that asks `m` to stay below 100. -/
-- @lesson 06-06
theorem no_bounded_below_and_above_five : ¬ ∀ n : Nat, ∃ m : Nat, m < n ∧ 5 < m ∧ m < 100 := by
  intro h
  apply below_and_above_five_neg
  intro n
  obtain ⟨m, hmn, h5, _⟩ := h n
  exact ⟨m, hmn, h5⟩

/-- The refutation of claim 4 also refutes the stronger claim that adds `0 < m`. -/
-- @lesson 06-06
theorem no_positive_partner_for_all : ¬ ∃ m : Nat, ∀ n : Nat, n ∣ m ∧ m ∣ n ∧ 0 < m := by
  rintro ⟨m, hm⟩
  apply one_partner_for_all_neg
  exact ⟨m, fun n => ⟨(hm n).1, (hm n).2.1⟩⟩

end Alternations.Hidden
