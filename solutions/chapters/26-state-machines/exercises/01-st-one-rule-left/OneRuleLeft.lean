-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OneRuleLeft
Read-the-state item for lesson 26-01. A teammate's two proofs each start with `cases ha` on a step
of the lease handoff. Read the state after each `cases` line (anchors `c1` and `c2`), answer in
`ANSWERS.toml`, then prove `release_returns_copy`.
-/
namespace OneRuleLeft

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

/-- The state with one leader. -/
def oneLeader : Lease := { server := 0, inFlight := 0, leaders := 1 }

/-- The event is fixed: a release. -/
theorem release_frees_leader (s t : Lease) (ha : Step s Act.release t) :
    t.leaders + 1 = s.leaders := by
  cases ha -- @at c1
  all_goals simp only
  all_goals omega

/-- The event is not fixed, and the state is the one where the grant was lost. -/
theorem lost_is_stuck (a : Act) (t : Lease)
    (ha : Step { server := 0, inFlight := 0, leaders := 0 } a t) : False := by
  cases ha -- @at c2
  all_goals (simp only at *; omega)

/-- A release puts the copy of the lease back at the server. -/
theorem release_returns_copy (s t : Lease) (ha : Step s Act.release t) :
    t.server = s.server + 1 := by
  -- >>> GAP g1 (read-state): ask which rule built `ha`, then say what the new state is.
  cases ha with
  | release hl =>
    show s.server + 1 = s.server + 1
    rfl
  -- <<< GAP g1

/-- Witness: `release_returns_copy` applied to a real release, from `oneLeader` back to `start`. -/
theorem release_returns_copy_witness : start.server = oneLeader.server + 1 :=
  release_returns_copy oneLeader start (Step.release oneLeader (by decide))

end OneRuleLeft
