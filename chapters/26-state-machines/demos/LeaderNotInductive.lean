-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LeaderNotInductive
The lease handoff of lesson 26-01, and the first proof anyone tries of "at most one leader":
induction on `Reachable`, one case per rule, `omega` for the arithmetic. Which case fails, and is
the state it fails on one that a run can reach?
-/
namespace LeaderNotInductive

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

/-- At most one node acts as leader. -/
def AtMostOneLeader (s : Lease) : Prop := s.leaders ≤ 1

theorem at_most_one_leader (t : Lease) (h : Reachable t) : AtMostOneLeader t := by
  induction h with -- @at i1
  | start => unfold AtMostOneLeader; decide -- @at i2
  | step s u a hs ha ih =>
    unfold AtMostOneLeader at ih ⊢ -- @at i3
    cases ha with -- @at i4
    | grant hg => exact ih -- @at i5
    | deliver hd =>
      show s.leaders + 1 ≤ 1 -- @at i6
      omega -- @at i7
    | release hl =>
      show s.leaders - 1 ≤ 1 -- @at i8
      omega -- @at i9
    | drop hd => exact ih -- @at i10

end LeaderNotInductive
