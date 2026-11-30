-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NotEditor
Lesson 05-03's worked file and the model for its Proof Theater. The share policy says editors can
edit (`editRule`); this user cannot edit (`hNoEdit`); so the user is not an editor. `¬editor`
unfolds to `editor → False`, so the proof starts with `intro` and ends by producing `False`. The
file also shows the two ways to get anything from a proof of `False` (`nomatch`, `False.elim`) and
`contradiction` closing a goal when a clash already sits in the context, including the case where
a rule had to be applied first to put it there. The atoms are bare propositions, not predicates on
a request; nothing here is about code.
-/
namespace NotEditor

/-- Not an editor, in tactics: assume the user is one, then reach `False`. -/
theorem not_editor_of_not_edit (editor canEdit : Prop) (editRule : editor → canEdit)
    (hNoEdit : ¬canEdit) : ¬editor := by
  intro hEditor -- @at s1 -- @safe
  apply hNoEdit -- @at s2 -- @choice
  exact editRule hEditor -- @at s3 -- @safe

/-- The same proof as a term: a function from proofs of `editor` to proofs of `False`. -/
theorem not_editor_term (editor canEdit : Prop) (editRule : editor → canEdit)
    (hNoEdit : ¬canEdit) : ¬editor :=
  fun hEditor => hNoEdit (editRule hEditor)

/-- `False` has no constructors, so a match on a proof of it needs no arms. -/
theorem anything_of_false (q : Prop) (h : False) : q :=
  nomatch h

/-- The library's name for the same step. -/
theorem anything_of_false' (q : Prop) (h : False) : q :=
  False.elim h

/-- `hp` and `hnp` already clash in the context, so `contradiction` closes any goal. -/
theorem clash_closes (p q : Prop) (hp : p) (hnp : ¬p) : q := by
  contradiction -- @at s4 -- @safe

/-- The fix for `demos/ContradictionFails.lean`: apply the rule first, so that `¬canEdit` sits in
the context beside `hEdit`; then `contradiction` finds the clash. -/
theorem suspended_cannot_edit (suspended canEdit : Prop) (hSuspended : suspended)
    (suspendRule : suspended → ¬canEdit) (hEdit : canEdit) : False := by
  have hNo : ¬canEdit := suspendRule hSuspended -- @at s5 -- @safe
  contradiction -- @at s6 -- @safe

end NotEditor
