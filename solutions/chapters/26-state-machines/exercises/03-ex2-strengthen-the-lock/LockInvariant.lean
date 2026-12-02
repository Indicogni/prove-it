-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LockInvariant
Core exercise for lesson 26-03. A lock service for a job scheduler hands out one lock by messages:
clients ask, the server grants, the grant travels, the client enters, leaves, and sends a release
message back. The safety property is "at most one client holds the lock". It is not inductive on its
own. Which invariant is?
-/
namespace LockInvariant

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

/-- Your invariant: a property of one state, written with the fields of `Lock`, numbers, `+`,
`≤`, `=` and the connectives. -/
-- >>> GAP s1 (core): write the invariant.
def LockInv (s : Lock) : Prop :=
  s.free + s.grants + s.holders + s.releases ≤ 1
-- <<< GAP s1

/-- The start satisfies your invariant. -/
-- >>> GAP g1 (core): open LockInv, then compute.
theorem inv_start : LockInv start := by
  unfold LockInv
  decide
-- <<< GAP g1

/-- Every step from any state that satisfies your invariant, reachable or not, lands in a state
that satisfies it. -/
-- >>> GAP g2 (core): one case per rule.
theorem inv_step (s t : Lock) (a : Act) (h : LockInv s) (ha : Step s a t) : LockInv t := by
  unfold LockInv at h ⊢
  cases ha with
  | ask =>
    show s.free + s.grants + s.holders + s.releases ≤ 1
    omega
  | grant hf hw =>
    show (s.free - 1) + (s.grants + 1) + s.holders + s.releases ≤ 1
    omega
  | enter hg =>
    show s.free + (s.grants - 1) + (s.holders + 1) + s.releases ≤ 1
    omega
  | leave hl =>
    show s.free + s.grants + (s.holders - 1) + (s.releases + 1) ≤ 1
    omega
  | arrive hr =>
    show (s.free + 1) + s.grants + s.holders + (s.releases - 1) ≤ 1
    omega
-- <<< GAP g2

/-- Your invariant is strong enough for safety. -/
-- >>> GAP g3 (core): open both definitions, then arithmetic.
theorem inv_safe (s : Lock) (h : LockInv s) : AtMostOneHolder s := by
  unfold LockInv at h
  unfold AtMostOneHolder
  omega
-- <<< GAP g3

/-- Safety for every reachable state. Its proof is supplied: it uses only the three theorems above,
so it works for any `LockInv` that satisfies them. -/
theorem lock_safe (t : Lock) (h : Reachable t) : AtMostOneHolder t := by
  have hInv : LockInv t := by
    induction h with
    | start => exact inv_start
    | step s u a hs ha ih => exact inv_step s u a ih ha
  exact inv_safe t hInv

/-- Witness: `inv_step` applied to the start and a request, so its hypotheses can hold together. -/
theorem inv_step_witness : LockInv { start with waiting := 1 } :=
  inv_step start { start with waiting := 1 } Act.ask inv_start (Step.ask start)

/-- Witness: `inv_safe` applied to the start. -/
theorem inv_safe_witness : AtMostOneHolder start :=
  inv_safe start inv_start

end LockInvariant
