-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RulesAndCode
Core for lesson 26-02. `Step` is the lease handoff as rules, from lesson 26-01. A model checker
cannot search a set of rules; it needs a function it can run. You write that function, `next`,
and prove that it agrees with the rules in both directions. The file says nothing about expiry.
-/
namespace RulesAndCode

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

/-- The handoff as code. For each event: `some` of the state its rule leads to when the rule's
guard holds, and `none` when the event cannot happen. -/
-- >>> GAP s1 (core): write the handoff as a function, one case per event.
def next (s : Lease) (a : Act) : Option Lease :=
  sorry -- GAP
-- <<< GAP s1

/-- Every answer `next` gives is a step the rules allow. -/
-- >>> GAP g1 (core): one case per event; split on the guard in `h`.
theorem next_sound (s t : Lease) (a : Act) (h : next s a = some t) : Step s a t := by
  sorry -- GAP
-- <<< GAP g1

/-- Every step the rules allow, `next` finds. -/
-- >>> GAP g2 (core): one case per rule; the rule's guard picks the branch of the `if`.
theorem next_complete (s t : Lease) (a : Act) (h : Step s a t) : next s a = some t := by
  sorry -- GAP
-- <<< GAP g2

/-- Witness: `next_complete` applied to the first grant from the start. -/
theorem next_complete_witness :
    next start Act.grant = some { server := 0, inFlight := 1, leaders := 0 } :=
  next_complete start _ Act.grant (Step.grant start (by decide))

/-- Witness: `next_sound` applied to what `next` answers for that grant. -/
theorem next_sound_witness : Step start Act.grant { server := 0, inFlight := 1, leaders := 0 } :=
  next_sound start _ Act.grant next_complete_witness

end RulesAndCode
