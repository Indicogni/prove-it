-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TypoPattern
One constructor name is misspelled in each `match` below: `revokd` for `revoked`. Is a misspelled
name in a pattern an error? Compare the first two definitions: in one the misspelled row comes last.
The third writes the misspelled name with its type's name in front: what changes?
-/
namespace TypoPattern

/-- The phase a login session is in. -/
inductive Phase where
  | signedOut
  | active
  | expired
  | revoked

/--
error: Redundant alternative: Any expression matching
  Phase.expired
will match one of the preceding alternatives
-/
#guard_msgs in
def canAct (p : Phase) : Bool :=
  match p with
  | Phase.active => true
  | revokd => false
  | Phase.expired => false

/--
warning: Variable name `revokd` is not explicitly referenced.

Hint: The binding can be removed (if unused) or named `_` (if used implicitly). Alternatively, prefix the name with `_` to silence this warning:
  [apply] _revokd

Note: This linter can be disabled with `set_option linter.unusedVariables false`
-/
#guard_msgs in
def canActLast (p : Phase) : Bool :=
  match p with
  | Phase.active => true
  | Phase.expired => false
  | revokd => false

/-- info: false -/
#guard_msgs in
#eval canActLast Phase.signedOut

/-! The same typo, written with the type's name in front. A pattern variable must be a single
name, so a dotted name that is not a constructor cannot be a variable. -/

/--
error: Invalid pattern variable: Variable name must be atomic, but `Phase.revokd` has multiple components
-/
#guard_msgs in
def canActQualified (p : Phase) : Bool :=
  match p with
  | Phase.active => true
  | Phase.revokd => false
  | _ => false

end TypoPattern
