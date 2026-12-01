-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PhaseMayAct
The four phases of a login session, and the question a service asks before it acts for one:
may a session in this phase act? You write the answer as a `match` with one row per phase.
-/
namespace PhaseMayAct

/-- The phase a login session is in. Each constructor is one situation; there is no other value. -/
inductive Phase where
  | signedOut
  | active
  | expired
  | revoked

/-- `true` when a session in phase `p` may act for its user. -/
def Phase.mayAct (p : Phase) : Bool :=
  -- >>> GAP g1 (warm-up): match on p, one row per phase, no wildcard; true only for an active session
  match p with
  | Phase.signedOut => false
  | Phase.active => true
  | Phase.expired => false
  | Phase.revoked => false
  -- <<< GAP g1

end PhaseMayAct
