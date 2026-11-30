-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NotEditorProof
AI item 05-ai1. The statement is the share policy's contrapositive, as you wrote it in 05-03:
a user who cannot edit is not an editor. The first theorem is the assistant's, copied unchanged
from `output/Proof.lean.txt` and locked: judge it before you change anything. The second theorem
has the same statement and is yours to prove, without the classical axiom.
-/
namespace NotEditorProof

/-- The assistant's theorem and proof, as delivered. It sits outside the GAP regions, so you
cannot edit it; `./prove axioms` reports what it depends on. -/
theorem not_editor_of_not_edit (editor canEdit : Prop) (editRule : editor → canEdit)
    (hNoEdit : ¬canEdit) : ¬editor := by
  apply Classical.byContradiction
  intro h
  apply h
  intro hEditor
  exact hNoEdit (editRule hEditor)

-- >>> GAP g1 (ai): the same statement, proved without the classical axiom.
theorem not_editor_of_not_edit_constructive (editor canEdit : Prop) (editRule : editor → canEdit)
    (hNoEdit : ¬canEdit) : ¬editor := by
  intro hEditor
  exact hNoEdit (editRule hEditor)
-- <<< GAP g1

/-- Witness: `not_editor_of_not_edit_constructive` at `editor := False`, `canEdit := False`;
one `decide` per hypothesis, so the hypotheses can hold together. -/
theorem needless_classical_witness : ¬False :=
  not_editor_of_not_edit_constructive False False (by decide) (by decide)

/-- Kill M1: the statement with `canEdit` in place of `¬canEdit` is false. At `editor := True`,
`canEdit := True` both of its hypotheses hold and its conclusion `¬editor` fails. -/
theorem kills_m1 : ¬ ((True → True) → True → ¬True) := by
  decide

/-- Kill M2: the statement without `editRule` is false. At `editor := True`, `canEdit := False`
its one hypothesis `¬canEdit` holds and its conclusion `¬editor` fails. -/
theorem kills_m2 : ¬ (¬False → ¬True) := by
  decide

end NotEditorProof
