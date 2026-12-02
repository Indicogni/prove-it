-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ForgotTheServer
The lease handoff of lesson 26-01, and a stronger claim than "at most one leader": count the
copies in flight and at the leaders together. Does every rule keep that count at one or less?
-/
namespace ForgotTheServer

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


/-- Copies of the lease on the network and at the leaders: at most one. -/
def NetworkAndLeaders (s : Lease) : Prop := s.inFlight + s.leaders ≤ 1

theorem network_and_leaders (t : Lease) (h : Reachable t) : NetworkAndLeaders t := by
  induction h with
  | start => unfold NetworkAndLeaders; decide
  | step s u a hs ha ih =>
    unfold NetworkAndLeaders at ih ⊢
    cases ha with
    | grant hg =>
      show (s.inFlight + 1) + s.leaders ≤ 1 -- @at f1
      omega -- @at f2
    | deliver hd =>
      show (s.inFlight - 1) + (s.leaders + 1) ≤ 1 -- @at f3
      omega
    | release hl =>
      show s.inFlight + (s.leaders - 1) ≤ 1 -- @at f4
      omega
    | drop hd =>
      show (s.inFlight - 1) + s.leaders ≤ 1 -- @at f5
      omega

end ForgotTheServer
