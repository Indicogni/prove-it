-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ContractKills
The write-handler contract of lesson 26-05 has four statements: sound, complete, monotone and a
witness. Here are three wrong handlers an agent could send back. Which statement rejects each one,
and which statements would each of them meet?
-/
namespace ContractKills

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

/-- The fenced handler: it accepts a write that was sent and whose token is at least the fence. -/
def fencedHandle (s : Store) (k : Nat) : Option Store :=
  if k ∈ s.sent ∧ s.fence ≤ k then some { s with fence := k, accepted := k :: s.accepted }
  else none

/-- A handler with the fence check left out: it accepts every write that was sent. -/
def unfencedHandle (s : Store) (k : Nat) : Option Store :=
  if k ∈ s.sent then some { s with fence := k, accepted := k :: s.accepted } else none

/-- A handler that refuses every write. -/
def refuseAll (_s : Store) (_k : Nat) : Option Store := none

/-- A handler that accepts only tokens above the fence. -/
def strictHandle (s : Store) (k : Nat) : Option Store :=
  if k ∈ s.sent ∧ s.fence < k then some { s with fence := k, accepted := k :: s.accepted }
  else none

/-- Two leases issued, and node B's write under token 2 accepted. Node A's write under token 1 is
still in the network. -/
def afterTwo : Store := { issued := 2, sent := [2, 1], fence := 2, accepted := [2] }

/-- Sound rejects the handler without the fence check: it accepts A's late write. -/
theorem unfenced_not_sound :
    ¬ ∀ s t k, unfencedHandle s k = some t → Step s (Act.deliver k) t := by
  intro h
  have hs := h afterTwo { afterTwo with fence := 1, accepted := [1, 2] } 1 rfl -- @at u1
  cases hs with
  | accept _ hk hf => exact absurd hf (by decide) -- @at u2

/-- The handler without the fence check meets complete: it accepts every write the rules allow,
and more. -/
theorem unfenced_complete :
    ∀ s t k, Step s (Act.deliver k) t → unfencedHandle s k = some t := by
  intro s t k h
  cases h with
  | accept _ hk hf =>
    unfold unfencedHandle
    simp [hk]

/-- Complete rejects the strict handler: B's second write under token 2 is allowed, and refused. -/
theorem strict_not_complete :
    ¬ ∀ s t k, Step s (Act.deliver k) t → strictHandle s k = some t := by
  intro h
  have hs := h afterTwo { afterTwo with accepted := [2, 2] } 2
    (Step.accept afterTwo 2 (by decide) (by decide))
  exact absurd hs (by decide)

/-- The strict handler meets sound: every write it accepts, the rules allow. -/
theorem strict_sound :
    ∀ s t k, strictHandle s k = some t → Step s (Act.deliver k) t := by
  intro s t k h
  unfold strictHandle at h
  split at h
  · rename_i hc
    cases h
    exact Step.accept s k hc.1 (by omega)
  · cases h

/-- The witness rejects the handler that refuses everything. -/
theorem refuse_all_no_witness :
    ¬ ∃ t, refuseAll { start with issued := 1, sent := [1] } 1 = some t := by
  intro h
  obtain ⟨t, ht⟩ := h
  cases ht

/-- Complete rejects it too. -/
theorem refuse_all_not_complete :
    ¬ ∀ s t k, Step s (Act.deliver k) t → refuseAll s k = some t := by
  intro h
  have hs := h afterTwo { afterTwo with accepted := [2, 2] } 2
    (Step.accept afterTwo 2 (by decide) (by decide))
  cases hs

/-- The handler that refuses everything meets sound: it accepts nothing, so nothing it accepts
breaks a rule. -/
theorem refuse_all_sound :
    ∀ s t k, refuseAll s k = some t → Step s (Act.deliver k) t := by
  intro s t k h
  cases h

/-- It meets monotone for the same reason. -/
theorem refuse_all_monotone :
    ∀ s t k, refuseAll s k = some t → s.fence ≤ t.fence := by
  intro s t k h
  cases h

/-- Two handlers that are both sound and complete agree on every input. -/
theorem sound_complete_unique (f g : Store → Nat → Option Store)
    (hfs : ∀ s t k, f s k = some t → Step s (Act.deliver k) t)
    (hfc : ∀ s t k, Step s (Act.deliver k) t → f s k = some t)
    (hgs : ∀ s t k, g s k = some t → Step s (Act.deliver k) t)
    (hgc : ∀ s t k, Step s (Act.deliver k) t → g s k = some t)
    (s : Store) (k : Nat) : f s k = g s k := by
  cases hf : f s k with
  | some t => exact (hgc s t k (hfs s t k hf)).symm
  | none =>
    cases hg : g s k with
    | none => rfl
    | some t =>
      have h := hfc s t k (hgs s t k hg)
      rw [hf] at h
      cases h

end ContractKills
