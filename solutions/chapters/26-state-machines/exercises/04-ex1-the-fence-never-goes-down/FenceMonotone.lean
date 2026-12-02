-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FenceMonotone
Warm-up for lesson 26-04. The fenced storage of the lock service, and one property of two moments:
one step never lowers the fence. The file says nothing about runs from the start, values, or the
storage's crashes.
-/
namespace FenceMonotone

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

/-- One step, whichever event it is, never lowers the fence. -/
theorem fence_monotone (s t : Store) (a : Act) (ha : Step s a t) : s.fence ≤ t.fence := by
  -- >>> GAP g1 (warm-up): take the step apart, then compare the fences in each case.
  cases ha with
  | lease =>
    show s.fence ≤ s.fence
    exact Nat.le_refl s.fence
  | accept k hk hf =>
    show s.fence ≤ k
    exact hf
  -- <<< GAP g1

/-- One lease issued and its write in the network, nothing delivered yet. -/
def oneSent : Store := { issued := 1, sent := [1], fence := 0, accepted := [] }

/-- The same state after the storage accepted that write. -/
def oneAccepted : Store := { issued := 1, sent := [1], fence := 1, accepted := [1] }

/-- The theorem applied to a real step: the storage accepts the write under token 1. -/
theorem fence_monotone_witness : oneSent.fence ≤ oneAccepted.fence :=
  fence_monotone oneSent oneAccepted (Act.deliver 1) (Step.accept oneSent 1 (by decide) (by decide))

end FenceMonotone
