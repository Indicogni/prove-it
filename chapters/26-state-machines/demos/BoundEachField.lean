-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BoundEachField
The lease handoff of lesson 26-01, and a claim that bounds every count on its own: at most one
copy at the server, at most one grant in flight, at most one leader. Does every rule keep all three
bounds?
-/
namespace BoundEachField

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


/-- At most one copy at the server, at most one in flight, at most one leader. -/
def EachAtMostOne (s : Lease) : Prop := s.server ≤ 1 ∧ s.inFlight ≤ 1 ∧ s.leaders ≤ 1

theorem each_at_most_one (t : Lease) (h : Reachable t) : EachAtMostOne t := by
  induction h with
  | start => unfold EachAtMostOne; decide
  | step s u a hs ha ih =>
    unfold EachAtMostOne at ih ⊢
    cases ha with
    | grant hg =>
      show s.server - 1 ≤ 1 ∧ s.inFlight + 1 ≤ 1 ∧ s.leaders ≤ 1 -- @at b1
      refine ⟨?_, ?_, ?_⟩
      · omega
      · omega -- @at b2
      · omega
    | deliver hd =>
      show s.server ≤ 1 ∧ s.inFlight - 1 ≤ 1 ∧ s.leaders + 1 ≤ 1 -- @at b3
      refine ⟨?_, ?_, ?_⟩
      · omega
      · omega
      · omega -- @at b4
    | release hl =>
      show s.server + 1 ≤ 1 ∧ s.inFlight ≤ 1 ∧ s.leaders - 1 ≤ 1 -- @at b5
      refine ⟨?_, ?_, ?_⟩
      · omega -- @at b6
      · omega
      · omega
    | drop hd =>
      show s.server ≤ 1 ∧ s.inFlight - 1 ≤ 1 ∧ s.leaders ≤ 1 -- @at b7
      refine ⟨?_, ?_, ?_⟩
      · omega
      · omega
      · omega

end BoundEachField
