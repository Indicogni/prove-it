-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LeaseInvariant
The lease handoff of the lock service, and a claim about it that induction can prove. "At most one
leader" holds in every state a run reaches, yet its induction step fails. What stronger claim goes
through, and what does the state the first proof got stuck on look like?
-/
namespace LeaseInvariant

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

/-- The safety property: at most one node acts as leader. -/
def AtMostOneLeader (s : Lease) : Prop := s.leaders ≤ 1

/-- Every copy of the lease, wherever it is: at the server, in flight, or held by a leader. -/
def copies (s : Lease) : Nat := s.server + s.inFlight + s.leaders

/-- The stronger claim: at most one copy of the lease exists anywhere. -/
def AtMostOneCopy (s : Lease) : Prop := copies s ≤ 1

/-- A state with no copy at the server, one grant in flight and one leader. Does it satisfy
`AtMostOneLeader`? Can a run reach it? -/
def cti : Lease := { server := 0, inFlight := 1, leaders := 1 }

/-- The start holds one copy. -/
theorem copies_start : AtMostOneCopy start := by
  unfold AtMostOneCopy copies -- @at c0
  decide

/-- From any state with at most one copy, every step leads to a state with at most one copy. The
state `s` need not be reachable. -/
theorem copies_step (s t : Lease) (a : Act) (h : AtMostOneCopy s) (ha : Step s a t) :
    AtMostOneCopy t := by
  unfold AtMostOneCopy copies at h ⊢ -- @at c1
  cases ha with
  | grant hg =>
    show (s.server - 1) + (s.inFlight + 1) + s.leaders ≤ 1 -- @at c2
    omega
  | deliver hd =>
    show s.server + (s.inFlight - 1) + (s.leaders + 1) ≤ 1 -- @at c3
    omega -- @at c4
  | release hl =>
    show (s.server + 1) + s.inFlight + (s.leaders - 1) ≤ 1 -- @at c5
    omega
  | drop hd =>
    show s.server + (s.inFlight - 1) + s.leaders ≤ 1 -- @at c6
    omega

/-- Every reachable state holds at most one copy. -/
theorem copies_reachable (t : Lease) (h : Reachable t) : AtMostOneCopy t := by
  induction h with
  | start => exact copies_start -- @at r1
  | step s u a hs ha ih => exact copies_step s u a ih ha -- @at r2

/-- The safety property, for every reachable state. -/
theorem at_most_one_leader (t : Lease) (h : Reachable t) : AtMostOneLeader t := by
  have hc := copies_reachable t h -- @at l1
  unfold AtMostOneCopy copies at hc -- @at l2
  unfold AtMostOneLeader -- @at l3
  omega

/-- The state `cti` satisfies the claim. -/
theorem cti_inside : AtMostOneLeader cti := by
  unfold AtMostOneLeader
  decide

/-- One event takes `cti` out of the claim. -/
theorem cti_steps_out : ∃ t, Step cti Act.deliver t ∧ ¬ AtMostOneLeader t := by
  refine ⟨_, Step.deliver cti (by decide), ?_⟩ -- @at o1
  unfold AtMostOneLeader -- @at o2
  decide

/-- `cti` holds two copies of the lease. -/
theorem cti_outside : ¬ AtMostOneCopy cti := by
  unfold AtMostOneCopy copies
  decide

-- How many copies does `cti` hold, and how many does `start` hold?
#eval copies cti -- @at e1
#eval copies start -- @at e2

end LeaseInvariant
