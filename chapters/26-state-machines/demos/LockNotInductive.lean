-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LockNotInductive
A lock service for a job scheduler, as counts: requests waiting, the lock at the server, grants on
the network, clients holding the lock, release messages on the network. A teammate tries to prove
"at most one holder" by induction on `Reachable`. Which case fails, and what does a state that
breaks it look like?
-/
namespace LockNotInductive

/-- The lock service as counts. `waiting` counts the requests the server has not answered;
`free` the copies of the lock at the server; `grants` the grants on the network; `holders` the
clients inside; `releases` the release messages on the network. Which client is which is left out. -/
structure Lock where
  waiting : Nat
  free : Nat
  grants : Nat
  holders : Nat
  releases : Nat
  deriving Repr, DecidableEq

/-- No request yet, and the lock at the server. -/
def start : Lock := { waiting := 0, free := 1, grants := 0, holders := 0, releases := 0 }

/-- What can happen next. -/
inductive Act where
  | ask
  | grant
  | enter
  | leave
  | arrive
  deriving Repr, DecidableEq

/-- One step: in state `s`, the event `a` can happen and leads to the third state. A client may ask
at any time, so the number of requests has no bound. -/
inductive Step : Lock → Act → Lock → Prop where
  | ask (s : Lock) : Step s Act.ask { s with waiting := s.waiting + 1 }
  | grant (s : Lock) (hf : 0 < s.free) (hw : 0 < s.waiting) :
      Step s Act.grant
        { s with waiting := s.waiting - 1, free := s.free - 1, grants := s.grants + 1 }
  | enter (s : Lock) (h : 0 < s.grants) :
      Step s Act.enter { s with grants := s.grants - 1, holders := s.holders + 1 }
  | leave (s : Lock) (h : 0 < s.holders) :
      Step s Act.leave { s with holders := s.holders - 1, releases := s.releases + 1 }
  | arrive (s : Lock) (h : 0 < s.releases) :
      Step s Act.arrive { s with releases := s.releases - 1, free := s.free + 1 }

/-- The states some run can reach from `start`. -/
inductive Reachable : Lock → Prop where
  | start : Reachable start
  | step (s t : Lock) (a : Act) (hs : Reachable s) (ha : Step s a t) : Reachable t

/-- The safety property: at most one client holds the lock. -/
def AtMostOneHolder (s : Lock) : Prop := s.holders ≤ 1

theorem at_most_one_holder (t : Lock) (h : Reachable t) : AtMostOneHolder t := by
  induction h with
  | start => unfold AtMostOneHolder; decide
  | step s u a hs ha ih =>
    unfold AtMostOneHolder at ih ⊢ -- @at k1
    cases ha with
    | ask => exact ih -- @at k2
    | grant hf hw => exact ih -- @at k3
    | enter hg =>
      show s.holders + 1 ≤ 1 -- @at k4
      omega -- @at k5
    | leave hl =>
      show s.holders - 1 ≤ 1 -- @at k6
      omega
    | arrive hr => exact ih -- @at k7

end LockNotInductive
