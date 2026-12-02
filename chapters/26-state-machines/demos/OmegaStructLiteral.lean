-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OmegaStructLiteral
After `cases` on a delivery, the goal names the new state as a structure literal and asks for
its `leaders`. With no leader before the step, one leader after it is at most one. Does `omega`
see that, and what changes after a `show`?
-/
namespace OmegaStructLiteral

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

/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  b ≥ 2
  a ≥ 1
where
 a := ↑s.inFlight
 b := ↑{ server := s.server, inFlight := s.inFlight - 1, leaders := s.leaders + 1 }.leaders
-/
#guard_msgs in
theorem no_leader_then_one (s t : Lease) (h : s.leaders = 0) (ha : Step s Act.deliver t) :
    t.leaders ≤ 1 := by
  cases ha
  omega

/-- The same goal, restated with `show` before `omega`. -/
theorem no_leader_then_one' (s t : Lease) (h : s.leaders = 0) (ha : Step s Act.deliver t) :
    t.leaders ≤ 1 := by
  cases ha
  show s.leaders + 1 ≤ 1
  omega


end OmegaStructLiteral
