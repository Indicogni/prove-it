-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ExactlyOneCopy
The lease handoff of lesson 26-01, and a claim about every copy of the lease: the server, the
network and the leaders hold exactly one copy between them. Does every rule keep the count at one?
-/
namespace ExactlyOneCopy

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


/-- Every copy of the lease, wherever it is. -/
def copies (s : Lease) : Nat := s.server + s.inFlight + s.leaders

/-- Exactly one copy of the lease exists. -/
def ExactlyOne (s : Lease) : Prop := copies s = 1

theorem exactly_one (t : Lease) (h : Reachable t) : ExactlyOne t := by
  induction h with
  | start => unfold ExactlyOne copies; decide
  | step s u a hs ha ih =>
    unfold ExactlyOne copies at ih ⊢
    cases ha with
    | grant hg =>
      show (s.server - 1) + (s.inFlight + 1) + s.leaders = 1 -- @at x1
      omega
    | deliver hd =>
      show s.server + (s.inFlight - 1) + (s.leaders + 1) = 1 -- @at x2
      omega
    | release hl =>
      show (s.server + 1) + s.inFlight + (s.leaders - 1) = 1 -- @at x3
      omega
    | drop hd =>
      show s.server + (s.inFlight - 1) + s.leaders = 1 -- @at x4
      omega -- @at x5

end ExactlyOneCopy
