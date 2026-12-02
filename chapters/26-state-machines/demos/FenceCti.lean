-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FenceCti
Fencing must refuse old writes, and it must never refuse the newest lease: the fence should stay
at or below the newest token issued. Here is the direct induction on `Reachable`. Which rule
breaks it, and what state does `omega` describe?
-/
namespace FenceCti

/-- A lock service that numbers its leases, and the storage they write to. Values are left out:
only the token each write carries matters here. -/
structure Store where
  issued : Nat
  sent : List Nat
  fence : Nat
  accepted : List Nat
  deriving Repr, DecidableEq

/-- No lease issued, nothing sent, nothing stored. -/
def start : Store := { issued := 0, sent := [], fence := 0, accepted := [] }

/-- `lease`: the lock service issues the next token, and its holder sends a write under it.
`deliver k`: the network delivers a write sent under token `k`. -/
inductive Act where
  | lease
  | deliver (k : Nat)
  deriving Repr, DecidableEq

/-- The fenced storage: it accepts a write only if its token is at least the fence. A write
stays in `sent`, so the network may deliver it again, late, or never. -/
inductive Step : Store → Act → Store → Prop where
  | lease (s : Store) :
      Step s Act.lease { s with issued := s.issued + 1, sent := (s.issued + 1) :: s.sent }
  | accept (s : Store) (k : Nat) (hk : k ∈ s.sent) (hf : s.fence ≤ k) :
      Step s (Act.deliver k) { s with fence := k, accepted := k :: s.accepted }

/-- The states some run can reach from `start`. -/
inductive Reachable : Store → Prop where
  | start : Reachable start
  | step (s t : Store) (a : Act) (hs : Reachable s) (ha : Step s a t) : Reachable t

/-- The holder of the newest lease can still write: the fence is not above the newest token. -/
def LeaderNotFenced (s : Store) : Prop := s.fence ≤ s.issued

theorem leader_not_fenced (t : Store) (h : Reachable t) : LeaderNotFenced t := by
  induction h with -- @at f1
  | start => unfold LeaderNotFenced; decide -- @at f2
  | step s u a hs ha ih =>
    unfold LeaderNotFenced at ih ⊢ -- @at f3
    cases ha with -- @at f4
    | lease =>
      show s.fence ≤ s.issued + 1 -- @at f5
      omega -- @at f6
    | accept k hk hf =>
      show k ≤ s.issued -- @at f7
      omega -- @at f8

end FenceCti
