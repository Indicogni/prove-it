-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# VacuousWitness
Read this statement aloud before you read the proof. Is there a number above 10 that is below 5?
Lean accepts the proof. Which number does it use, and why does that number work?
-/
namespace VacuousWitness

theorem above_ten_below_five : ∃ n : Nat, n > 10 → n < 5 := ⟨7, by decide⟩

/-- The same words with `∧` in place of `→`. -/
theorem not_above_ten_and_below_five : ¬ ∃ n : Nat, n > 10 ∧ n < 5 := by
  rintro ⟨n, hBig, hSmall⟩
  exact absurd (Nat.lt_trans hBig hSmall) (by decide)

end VacuousWitness
