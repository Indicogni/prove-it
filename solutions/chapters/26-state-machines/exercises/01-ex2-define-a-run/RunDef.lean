-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RunDef
Core for lesson 26-01. A run of the lease handoff is a list of events that happen one after
another, each allowed by `Step`. You write `Run` as a definition, and prove the locked theorems
about it: runs it must accept and runs it must refuse. The file says nothing about runs of the
real lock service.
-/
namespace RunDef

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

/-- `n` rounds of the handoff: grant, deliver, release, `n` times. -/
def cycle : Nat → List Act
  | 0 => []
  | n + 1 => Act.grant :: Act.deliver :: Act.release :: cycle n

-- >>> GAP s1 (core): from s, the events of acts in order, each allowed by Step, end in t.
def Run (s : Lease) (acts : List Act) (t : Lease) : Prop :=
  match acts with
  | [] => s = t
  | a :: rest => ∃ u, Step s a u ∧ Run u rest t
-- <<< GAP s1

/-- A grant, then its delivery: one node leads. -/
theorem holds_two :
    Run start [Act.grant, Act.deliver] { server := 0, inFlight := 0, leaders := 1 } := by
  -- >>> GAP g1 (core): name each state in between and the rule that reaches it.
  unfold Run
  exists { server := 0, inFlight := 1, leaders := 0 }
  constructor
  · exact Step.grant start (by decide)
  · unfold Run
    exists { server := 0, inFlight := 0, leaders := 1 }
    constructor
    · exact Step.deliver _ (by decide)
    · unfold Run
      rfl
  -- <<< GAP g1

/-- No events: the run ends where it started, not somewhere else. -/
theorem kills_stay : ¬ Run start [] { server := 0, inFlight := 0, leaders := 1 } := by
  -- >>> GAP g2 (core): an empty run cannot move the lease.
  unfold Run
  decide
  -- <<< GAP g2

/-- For every `n`, `n` full rounds of the handoff bring the lease back to the server. -/
theorem holds_cycle (n : Nat) : Run start (cycle n) start := by
  -- >>> GAP g3 (core): one round more is three steps more.
  induction n with
  | zero => rfl
  | succ k ih =>
    exact ⟨_, Step.grant start (by decide), _, Step.deliver _ (by decide),
      _, Step.release _ (by decide), ih⟩
  -- <<< GAP g3

/-- For every end state, a delivery cannot come first: nothing is in flight at `start`. -/
theorem kills_wrong_event (u : Lease) : ¬ Run start [Act.deliver] u := by
  -- >>> GAP g4 (core): the one step would need a grant in flight.
  intro h
  obtain ⟨v, hv, _⟩ := h
  cases hv with
  | deliver hd => simp [start] at hd
  -- <<< GAP g4

/-- For every end state, a grant cannot be followed by a release: nobody leads yet. -/
theorem kills_bad_second (u : Lease) : ¬ Run start [Act.grant, Act.release] u := by
  -- >>> GAP g5 (core): the second step would need a leader.
  intro h
  obtain ⟨v, hv, w, hw, _⟩ := h
  cases hv
  cases hw with
  | release hl => simp [start] at hl
  -- <<< GAP g5

/-- One grant does not bring the lease back to the server: the run must end where its last step
ends. -/
theorem kills_wrong_end : ¬ Run start [Act.grant] start := by
  -- >>> GAP g6 (core): after the grant the copy is in flight, not at the server.
  intro h
  obtain ⟨v, hv, hr⟩ := h
  cases hv
  unfold Run at hr
  simp [start] at hr
  -- <<< GAP g6

end RunDef
