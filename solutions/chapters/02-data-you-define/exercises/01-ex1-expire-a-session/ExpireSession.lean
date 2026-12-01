-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ExpireSession
A session runs out of time. You write the function that builds the expired session from the one
you are given. You write a function body, not a proof.
-/
namespace ExpireSession

/-- A login session as three independent flags. -/
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool

/-- Signed in, still in time, not cancelled. -/
def current : Session := { loggedIn := true, expired := false, revoked := false }

/-- The session `s` after its time runs out: the `expired` flag is set, and the other two flags
keep the values they have in `s`. -/
def expire (s : Session) : Session :=
  -- >>> GAP g1 (warm-up): s with expired set to true and the other two fields kept
  { s with expired := true }
  -- <<< GAP g1

end ExpireSession
