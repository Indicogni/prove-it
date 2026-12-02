-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LeaderReachable
Warm-up for lesson 26-01: show that some run of the lease handoff reaches the state where one node
leads, by building the derivation from `start`, one rule at a time.
-/
namespace LeaderReachable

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

/-- The states some run can reach from `start`. -/
inductive Reachable : Lease → Prop where
  | start : Reachable start
  | step (s t : Lease) (a : Act) (hs : Reachable s) (ha : Step s a t) : Reachable t

/-- One node leads: no copy of the lease at the server, none in flight. -/
theorem leader_reachable : Reachable { server := 0, inFlight := 0, leaders := 1 } := by
  -- >>> GAP g1 (warm-up): which event ends at this state? Build the derivation back to `start`.
  apply Reachable.step { server := 0, inFlight := 1, leaders := 0 } _ Act.deliver
  · exact Reachable.step start _ Act.grant Reachable.start (Step.grant start (by decide))
  · exact Step.deliver _ (by decide)
  -- <<< GAP g1

end LeaderReachable
