-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CtiUnreachable
Warm-up for lesson 26-03. The induction for "at most one leader" got stuck on a state with one
leader and one grant in flight. Is that state a bug in the protocol, or a state no run reaches?
-/
namespace CtiUnreachable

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

/-- Every copy of the lease, wherever it is: at the server, in flight, or held by a leader. -/
def copies (s : Lease) : Nat := s.server + s.inFlight + s.leaders

/-- At most one copy of the lease exists anywhere. -/
def AtMostOneCopy (s : Lease) : Prop := copies s ≤ 1

/-- The state the first induction got stuck on: no copy at the server, one grant in flight, one
leader. -/
def cti : Lease := { server := 0, inFlight := 1, leaders := 1 }

/-- Supplied, as in the lesson: every step from a state with at most one copy keeps at most one. -/
theorem copies_step (s t : Lease) (a : Act) (h : AtMostOneCopy s) (ha : Step s a t) :
    AtMostOneCopy t := by
  unfold AtMostOneCopy copies at h ⊢
  cases ha with
  | grant hg =>
    show (s.server - 1) + (s.inFlight + 1) + s.leaders ≤ 1
    omega
  | deliver hd =>
    show s.server + (s.inFlight - 1) + (s.leaders + 1) ≤ 1
    omega
  | release hl =>
    show (s.server + 1) + s.inFlight + (s.leaders - 1) ≤ 1
    omega
  | drop hd =>
    show s.server + (s.inFlight - 1) + s.leaders ≤ 1
    omega

/-- Supplied, as in the lesson: every reachable state holds at most one copy. -/
theorem copies_reachable (t : Lease) (h : Reachable t) : AtMostOneCopy t := by
  induction h with
  | start =>
    unfold AtMostOneCopy copies
    decide
  | step s u a hs ha ih => exact copies_step s u a ih ha

/-- No run reaches `cti`. -/
theorem cti_unreachable : ¬ Reachable cti := by
  -- >>> GAP g1 (warm-up): assume a run reaches cti, then count its copies.
  intro h
  have hc := copies_reachable cti h
  unfold AtMostOneCopy copies at hc
  exact absurd hc (by decide)
  -- <<< GAP g1

end CtiUnreachable
