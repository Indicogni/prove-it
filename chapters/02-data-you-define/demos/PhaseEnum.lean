-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PhaseEnum
The four situations of a login session, as a type with four constructors and nothing else. How
does Lean print one of its values, and what is the type of a constructor?
-/
namespace PhaseEnum

/-- The phase a login session is in. Each constructor is one situation; there is no other value. -/
inductive Phase where
  | signedOut
  | active
  | expired
  | revoked

/-- info: PhaseEnum.Phase.active : Phase -/
#guard_msgs in
#check Phase.active

/-- info: PhaseEnum.Phase.active -/
#guard_msgs in
#eval Phase.active

end PhaseEnum
