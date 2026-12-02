-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Algebra.Group.Nat.Even
import Mathlib.Tactic.Ring
/-!
# MultiplesInside
Warm-up for lesson 32-01. A worked inclusion of sets of natural numbers is supplied as a model;
adapt it to a second inclusion, then prove one membership by giving its witness. Natural numbers
only; nothing here counts or lists the elements of a set.
-/
namespace MultiplesInside

/-- A model to adapt: every multiple of four is a multiple of two. -/
theorem four_sub_two : {n : ℕ | 4 ∣ n} ⊆ {n | 2 ∣ n} := by
  intro n hn
  exact Nat.dvd_trans ⟨2, rfl⟩ hn

/-- Every multiple of six is a multiple of two. -/
theorem six_sub_two : {n : ℕ | 6 ∣ n} ⊆ {n | 2 ∣ n} := by
  -- >>> GAP g1 (warm-up): adapt the model; change the divisor fact it chains through.
  intro n hn
  exact Nat.dvd_trans ⟨3, rfl⟩ hn
  -- <<< GAP g1

/-- 14 is in the set of even numbers. -/
theorem fourteen_mem : (14 : ℕ) ∈ {n : ℕ | Even n} := by
  -- >>> GAP g2 (warm-up): membership is the predicate; give its witness.
  exact ⟨7, rfl⟩
  -- <<< GAP g2

end MultiplesInside
