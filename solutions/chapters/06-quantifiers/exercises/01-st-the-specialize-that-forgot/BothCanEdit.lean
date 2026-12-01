-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BothCanEdit
Read-the-state item 06-01-st. Every user can edit, so `alice` and `bob` can both edit.
`demos/SpecializeForgets.lean` starts this proof with `specialize` and gets stuck; here you prove
the same statement without that step.
-/
namespace BothCanEdit

theorem both_can_edit (User : Type) (canEdit : User → Prop) (h : ∀ u, canEdit u)
    (alice bob : User) : canEdit alice ∧ canEdit bob := by
  -- >>> GAP g1 (read-state): split the goal, then use h once for each user.
  constructor
  · exact h alice
  · exact h bob
  -- <<< GAP g1

/-- Witness: `both_can_edit` itself with users as numbers, `canEdit` "is at least 0", which every
number is, `alice := 0` and `bob := 1`. -/
theorem both_can_edit_witness : 0 ≤ 0 ∧ 0 ≤ 1 :=
  both_can_edit Nat (fun u => 0 ≤ u) Nat.zero_le 0 1

end BothCanEdit
