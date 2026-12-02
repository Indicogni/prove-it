-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WriteFromFuture
Read-the-state item for lesson 26-04. `demos/AcceptedIssued.lean` tries to prove `AcceptedIssued`
by direct induction and stops in one case, where `omega` describes a state. Here you turn that state
into a concrete one and check what it does. The file says nothing about which states a run reaches.
-/
namespace WriteFromFuture

/-- A lock service that numbers its leases, and the storage they write to. Values are left out:
only the token each write carries matters here. -/
structure Store where
  issued : Nat
  sent : List Nat
  fence : Nat
  accepted : List Nat
  deriving Repr, DecidableEq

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

/-- Every accepted write carries a token that the lock service has issued. -/
def AcceptedIssued (s : Store) : Prop := ∀ j ∈ s.accepted, j ≤ s.issued

/-- No token issued yet, and a write in the network under token 1. -/
def cti : Store := { issued := 0, sent := [1], fence := 0, accepted := [] }

/-- The same state after the storage accepted that write. -/
def ctiAfter : Store := { issued := 0, sent := [1], fence := 1, accepted := [1] }

/-- `cti` satisfies `AcceptedIssued`, one step of the fenced storage leads from it to `ctiAfter`,
and `ctiAfter` breaks `AcceptedIssued`. -/
theorem cti_breaks_step :
    AcceptedIssued cti ∧ Step cti (Act.deliver 1) ctiAfter ∧ ¬ AcceptedIssued ctiAfter := by
  -- >>> GAP g1 (read-state): prove the three parts: two closed facts and one step of the rules.
  refine ⟨?_, Step.accept cti 1 (by decide) (by decide), ?_⟩
  · unfold AcceptedIssued
    decide
  · unfold AcceptedIssued
    decide
  -- <<< GAP g1

end WriteFromFuture
