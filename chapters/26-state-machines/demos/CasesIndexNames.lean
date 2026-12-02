-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CasesIndexNames
`cases` on a proof of `Step s Act.deliver t` keeps only the rule `deliver`. That rule has two
arguments, the state and the guard. Can you name both after `| deliver`? And what does Lean say
about `Step` itself when you ask it with `#print`?
-/
namespace CasesIndexNames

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

/--
info: inductive CasesIndexNames.Step : Lease → Act → Lease → Prop
number of parameters: 1
constructors:
CasesIndexNames.Step.grant : ∀ (s : Lease),
  0 < s.server →
    Step s Act.grant { server := s.server - 1, inFlight := s.inFlight + 1, leaders := s.leaders }
CasesIndexNames.Step.deliver : ∀ (s : Lease),
  0 < s.inFlight →
    Step s Act.deliver
      { server := s.server, inFlight := s.inFlight - 1, leaders := s.leaders + 1 }
CasesIndexNames.Step.release : ∀ (s : Lease),
  0 < s.leaders →
    Step s Act.release
      { server := s.server + 1, inFlight := s.inFlight, leaders := s.leaders - 1 }
CasesIndexNames.Step.drop : ∀ (s : Lease),
  0 < s.inFlight →
    Step s Act.drop { server := s.server, inFlight := s.inFlight - 1, leaders := s.leaders }
-/
#guard_msgs (whitespace := lax) in
#print Step

/--
error: Too many variable names provided at alternative `deliver`: 2 provided, but 1 expected
-/
#guard_msgs in
theorem deliver_adds_leader (s t : Lease) (ha : Step s Act.deliver t) :
    t.leaders = s.leaders + 1 := by
  cases ha with
  | deliver s hd => rfl

/-- The alternative that Lean accepts. -/
theorem deliver_adds_leader' (s t : Lease) (ha : Step s Act.deliver t) :
    t.leaders = s.leaders + 1 := by
  cases ha with
  | deliver hd => rfl

end CasesIndexNames
