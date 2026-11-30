-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# VacuousTruth
Lesson 05-05's worked examples. `false_implies_one_eq_two` proves an implication whose premise
can never hold, so its conclusion is never needed. `edit_of_role` is the honest theorem from
05-02, restated, and `edit_of_role_witness` applies it at one concrete case in which all of
its hypotheses hold. The file leaves out the vacuous theorems themselves; they are in
`demos/Vacuous.lean`, and the failed witness hunts are in `demos/WitnessFails.lean`.
-/
namespace VacuousTruth

/-- An implication with an impossible premise. `False` has no proofs, so the function this proof
builds can never be called, and the conclusion `1 = 2` is never produced. -/
theorem false_implies_one_eq_two : False → 1 = 2 := by
  intro h -- @at s1 -- @safe
  exact False.elim h -- @at s2 -- @safe

/-- 05-02's share-policy theorem: owners can edit, editors can edit, and this user is an owner
or an editor, so this user can edit. -/
theorem edit_of_role (owner editor canEdit : Prop) (ownerRule : owner → canEdit)
    (editorRule : editor → canEdit) (h : owner ∨ editor) : canEdit := by
  rcases h with hOwner | hEditor -- @at s3 -- @safe
  · exact ownerRule hOwner -- @at s4 -- @safe
  · exact editorRule hEditor -- @at s5 -- @safe

/-- A witness for `edit_of_role`: the theorem itself, applied at `owner := True`,
`editor := False` and `canEdit := True`. Lean substitutes the values into every hypothesis, and
each `decide` proves one of them at those values (`ownerRule`, `editorRule`, `h`, in order), so
the hypotheses can all hold at once. -/
theorem edit_of_role_witness : True :=
  edit_of_role True False True (by decide) (by decide) (by decide)

end VacuousTruth
