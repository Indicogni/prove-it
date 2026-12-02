-- UNTRUSTED FIXTURE. Canned coding-agent output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StoreHandler
Implementation of the write-handler contract: `handle` and the four contract theorems.
-/
namespace StoreHandler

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

/-- Accept a write sent under token `k` when it was sent and its token is at least the fence:
move the fence to `k` and record `k`. Refuse it otherwise. -/
def handle (s : Store) (k : Nat) : Option Store :=
  if k ∈ s.sent ∧ s.fence ≤ k then some { s with fence := k, accepted := k :: s.accepted }
  else none

/-- Sound: every write the handler accepts is a step the rules allow, to the state it returns. -/
theorem handle_sound (s t : Store) (k : Nat) (h : handle s k = some t) :
    Step s (Act.deliver k) t := by
  unfold handle at h
  split at h
  · rename_i hc
    cases h
    exact Step.accept s k hc.1 hc.2
  · cases h

/-- Complete: every delivery the rules allow, the handler accepts, with the same next state. -/
theorem handle_complete (s t : Store) (k : Nat) (h : Step s (Act.deliver k) t) :
    handle s k = some t := by
  cases h with
  | accept _ hk hf =>
    unfold handle
    simp [hk, hf]

/-- An accepted write never moves the fence down. -/
theorem handle_monotone (s t : Store) (k : Nat) (h : handle s k = some t) :
    s.fence ≤ t.fence := by
  cases handle_sound s t k h with
  | accept _ hk hf => exact hf

/-- Witness: after the first lease, the handler accepts the first write. -/
theorem handle_accepts_newest :
    ∃ t, handle { start with issued := 1, sent := [1] } 1 = some t :=
  ⟨{ start with issued := 1, sent := [1], fence := 1, accepted := [1] }, by native_decide⟩

end StoreHandler
