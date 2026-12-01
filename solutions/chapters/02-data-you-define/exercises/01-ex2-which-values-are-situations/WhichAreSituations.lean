-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WhichAreSituations
`Session` allows every combination of its three flags, and only some combinations describe a
situation the service was designed for. You write the test that tells them apart. You write a
function body, not a proof.
-/
namespace WhichAreSituations

/-- A login session as three independent flags. -/
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool

/-- `true` exactly for the four situations the service was designed for:

* signed out: `⟨false, false, false⟩`
* active: `⟨true, false, false⟩`
* expired: `⟨true, true, false⟩`
* revoked: `⟨true, false, true⟩`

and `false` for every other value of `Session`. -/
def isSituation (s : Session) : Bool :=
  -- >>> GAP g1 (core): true for the four situations listed above, false for every other session
  (!s.loggedIn && !s.expired && !s.revoked) || (s.loggedIn && !(s.expired && s.revoked))
  -- <<< GAP g1

end WhichAreSituations
