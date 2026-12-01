-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MissingCase
A `match` on `Phase` that lists three of its four constructors. Does Lean accept the definition,
warn about it, or refuse it? If it refuses, what does the message name, and what is left of `label`?
-/
namespace MissingCase

/-- The phase a login session is in. -/
inductive Phase where
  | signedOut
  | active
  | expired
  | revoked

/--
error: Missing cases:
Phase.revoked
-/
#guard_msgs in
def label (p : Phase) : String :=
  match p with
  | Phase.signedOut => "signed out"
  | Phase.active => "active"
  | Phase.expired => "expired"

/-! Lean keeps the name `label`, with a placeholder in place of the refused body, so that the rest
of the file can still be checked. Which axiom does the placeholder bring? -/

/-- info: 'MissingCase.label' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms label

end MissingCase
