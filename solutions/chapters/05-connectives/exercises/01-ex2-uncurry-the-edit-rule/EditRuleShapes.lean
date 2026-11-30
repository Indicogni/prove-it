-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EditRuleShapes
Core 05-01-ex2 (code variant). The share policy's edit rule in two shapes. `uncurry_rule`: a rule
written as two arrows gives the rule written with one paired condition. `signed_in_of_edit`: a
rule whose conclusion is a pair gives each half. The atoms are bare propositions; nothing here is
about the code of a real access check.
-/
namespace EditRuleShapes

theorem uncurry_rule (signedIn editor canEdit : Prop)
    (rule : signedIn → editor → canEdit) : signedIn ∧ editor → canEdit := by
  intro h
  -- >>> GAP g1 (core): take the pair apart, then feed both halves to rule.
  obtain ⟨hSigned, hEditor⟩ := h
  exact rule hSigned hEditor
  -- <<< GAP g1

-- >>> GAP g2 (core): rule hEdit is a pair; you need its first half.
theorem signed_in_of_edit (signedIn editor canEdit : Prop)
    (rule : canEdit → signedIn ∧ editor) (hEdit : canEdit) : signedIn := by
  exact (rule hEdit).1
-- <<< GAP g2

/-- Witness for `uncurry_rule`: the theorem itself at `signedIn := True`, `editor := True`,
`canEdit := True`. Lean puts the values into the hypothesis, and `decide` proves it there. -/
theorem uncurry_rule_witness : True ∧ True → True :=
  uncurry_rule True True True (by decide)

/-- Witness for `signed_in_of_edit`: the theorem at the same values; one `decide` per
hypothesis (`rule`, then `hEdit`). -/
theorem signed_in_of_edit_witness : True :=
  signed_in_of_edit True True True (by decide) (by decide)

end EditRuleShapes
