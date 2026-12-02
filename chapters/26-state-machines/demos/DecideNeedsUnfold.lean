-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideNeedsUnfold
`AtMostOneLeader cti` is a `def … : Prop` of your own, and `cti` is a concrete state. Can
`decide` settle it as written, or must the definition be opened first?
-/
namespace DecideNeedsUnfold

/-- Where the one lease is. Each field counts the copies of the lease in one place. -/
structure Lease where
  server : Nat
  inFlight : Nat
  leaders : Nat
  deriving Repr, DecidableEq

/-- The lock service starts with the lease at the server. -/
def start : Lease := { server := 1, inFlight := 0, leaders := 0 }

/-- What can happen next. -/
inductive Act where
  | grant
  | deliver
  | release
  | drop
  deriving Repr, DecidableEq

/-- One step: in state `s`, the event `a` can happen and leads to the third state. -/
inductive Step : Lease → Act → Lease → Prop where
  | grant (s : Lease) (h : 0 < s.server) :
      Step s Act.grant { s with server := s.server - 1, inFlight := s.inFlight + 1 }
  | deliver (s : Lease) (h : 0 < s.inFlight) :
      Step s Act.deliver { s with inFlight := s.inFlight - 1, leaders := s.leaders + 1 }
  | release (s : Lease) (h : 0 < s.leaders) :
      Step s Act.release { s with server := s.server + 1, leaders := s.leaders - 1 }
  | drop (s : Lease) (h : 0 < s.inFlight) :
      Step s Act.drop { s with inFlight := s.inFlight - 1 }

/-- The safety property: at most one node acts as leader. -/
def AtMostOneLeader (s : Lease) : Prop := s.leaders ≤ 1

/-- A state with one grant in flight and one leader. -/
def cti : Lease := { server := 0, inFlight := 1, leaders := 1 }

/--
error: failed to synthesize
  Decidable (AtMostOneLeader cti)

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
theorem cti_inside : AtMostOneLeader cti := by
  decide

/-- The same claim, with the definition opened first. -/
theorem cti_inside' : AtMostOneLeader cti := by
  unfold AtMostOneLeader
  decide


end DecideNeedsUnfold
