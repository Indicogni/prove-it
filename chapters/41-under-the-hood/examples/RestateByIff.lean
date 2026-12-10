-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RestateByIff
Lesson 41-03: `rw` handed an equivalence instead of an equation. The proof never writes
`propext`. Does its footprint mention it anyway?
-/
namespace RestateByIff

/-- Any property of `a ∧ b` holds of `b ∧ a`, moved by `rw` with an `↔`. -/
theorem restate_iff (P : Prop → Prop) (a b : Prop) (h : P (a ∧ b)) : P (b ∧ a) := by
  have e : a ∧ b ↔ b ∧ a := by
    constructor
    · intro hab
      exact ⟨hab.2, hab.1⟩
    · intro hba
      exact ⟨hba.2, hba.1⟩
  rw [← e] -- @at w1
  exact h -- @at w2

/-- info: 'RestateByIff.restate_iff' depends on axioms: [propext] -/
#guard_msgs in
#print axioms restate_iff

end RestateByIff
