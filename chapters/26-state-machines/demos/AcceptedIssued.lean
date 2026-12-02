-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AcceptedIssued
The fenced storage, and a teammate's direct induction for "every accepted write carries a token
that was issued", `AcceptedIssued`. One case of the induction fails. Which one, what does `omega`
say about the token, and can a run reach the state it describes?
-/
namespace AcceptedIssued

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

/-- Every accepted write carries a token that the lock service has issued. -/
def AcceptedIssued (s : Store) : Prop := ∀ j ∈ s.accepted, j ≤ s.issued

theorem accepted_issued (t : Store) (h : Reachable t) : AcceptedIssued t := by
  induction h with -- @at q1
  | start => unfold AcceptedIssued; decide -- @at q2
  | step s u a hs ha ih =>
    unfold AcceptedIssued at ih ⊢ -- @at q3
    cases ha with -- @at q4
    | lease =>
      show ∀ j ∈ s.accepted, j ≤ s.issued + 1 -- @at q5
      intro j hj
      have hj' := ih j hj
      omega
    | accept k hk hf =>
      show ∀ j ∈ k :: s.accepted, j ≤ s.issued -- @at q6
      intro j hj
      rcases List.mem_cons.mp hj with h1 | h1 -- @at q7
      · omega -- @at q8
      · exact ih j h1

end AcceptedIssued
