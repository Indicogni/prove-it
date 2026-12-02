-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HandlerSpec
Core for lesson 26-05. Five write handlers for the fenced storage of lesson 26-04: the one the
team wants, and four an agent could plausibly send back. You write `HandlerOk f`, "the handler
`f` does what the storage's rules say", as the statement you would put in a contract. The locked
theorems test it: it must hold for the right handler and fail for each wrong one. The statement
comes before the handlers, as in a contract written before any code exists.
-/
namespace HandlerSpec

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

-- >>> GAP s1 (core): the handler `f` does what the storage's rules say when a write arrives.
def HandlerOk (f : Store → Nat → Option Store) : Prop :=
  ∀ s k t, f s k = some t ↔ Step s (Act.deliver k) t
-- <<< GAP s1

/-- The handler the team wants: accept a sent write whose token is at least the fence. -/
def fencedHandle (s : Store) (k : Nat) : Option Store :=
  if k ∈ s.sent ∧ s.fence ≤ k then some { s with fence := k, accepted := k :: s.accepted }
  else none

/-- A handler with the fence check left out: it accepts every write that was sent. -/
def unfencedHandle (s : Store) (k : Nat) : Option Store :=
  if k ∈ s.sent then some { s with fence := k, accepted := k :: s.accepted } else none

/-- A handler that accepts only tokens above the fence: a second write under the newest lease is
refused. -/
def strictHandle (s : Store) (k : Nat) : Option Store :=
  if k ∈ s.sent ∧ s.fence < k then some { s with fence := k, accepted := k :: s.accepted }
  else none

/-- A handler that moves the fence and forgets to record the write. -/
def forgetLog (s : Store) (k : Nat) : Option Store :=
  if k ∈ s.sent ∧ s.fence ≤ k then some { s with fence := k } else none

/-- The handler the team wants, written another way: the fence check first, then the sent check. -/
def fencedNested (s : Store) (k : Nat) : Option Store :=
  if s.fence ≤ k then
    if k ∈ s.sent then some { s with fence := k, accepted := k :: s.accepted } else none
  else none

/-- After the timeline of lesson 26-00: two leases issued, and node B's write under token 2
accepted. Node A's write under token 1 is still in the network. -/
def afterTwo : Store := { issued := 2, sent := [2, 1], fence := 2, accepted := [2] }

-- >>> GAP g1 (core): the handler the team wants meets your statement.
theorem holds_ref : HandlerOk fencedHandle := by
  intro s k t
  constructor
  · intro h
    unfold fencedHandle at h
    split at h
    · rename_i hc
      cases h
      exact Step.accept s k hc.1 hc.2
    · cases h
  · intro h
    cases h with
    | accept _ hk hf =>
      unfold fencedHandle
      simp [hk, hf]
-- <<< GAP g1

-- >>> GAP g2 (core): a handler without the fence check fails it.
theorem kills_unfenced : ¬ HandlerOk unfencedHandle := by
  intro h
  have hs := (h afterTwo 1 { afterTwo with fence := 1, accepted := [1, 2] }).mp rfl
  cases hs with
  | accept _ hk hf => exact absurd hf (by decide)
-- <<< GAP g2

-- >>> GAP g3 (core): every handler that refuses every write fails it.
theorem kills_refuse_all (f : Store → Nat → Option Store) (hf : ∀ s k, f s k = none) :
    ¬ HandlerOk f := by
  intro h
  have hs := (h afterTwo 2 { afterTwo with accepted := [2, 2] }).mpr
    (Step.accept afterTwo 2 (by decide) (by decide))
  rw [hf] at hs
  cases hs
-- <<< GAP g3

-- >>> GAP g4 (core): a handler that refuses a second write under the newest token fails it.
theorem kills_strict : ¬ HandlerOk strictHandle := by
  intro h
  have hs := (h afterTwo 2 { afterTwo with accepted := [2, 2] }).mpr
    (Step.accept afterTwo 2 (by decide) (by decide))
  exact absurd hs (by decide)
-- <<< GAP g4

-- >>> GAP g5 (core): a handler that does not record the write fails it.
theorem kills_forget_log : ¬ HandlerOk forgetLog := by
  intro h
  have hs := (h afterTwo 2 { afterTwo with accepted := [2, 2] }).mpr
    (Step.accept afterTwo 2 (by decide) (by decide))
  exact absurd hs (by decide)
-- <<< GAP g5

-- >>> GAP g6 (core): the same handler, written another way, meets your statement too.
theorem holds_nested : HandlerOk fencedNested := by
  intro s k t
  constructor
  · intro h
    unfold fencedNested at h
    split at h
    · split at h
      · rename_i hf hk
        cases h
        exact Step.accept s k hk hf
      · cases h
    · cases h
  · intro h
    cases h with
    | accept _ hk hf =>
      unfold fencedNested
      simp [hk, hf]
-- <<< GAP g6

-- >>> GAP g7 (core): every handler that refuses a write the rules allow fails it.
theorem kills_incomplete (f : Store → Nat → Option Store) (s t : Store) (k : Nat)
    (hs : Step s (Act.deliver k) t) (hf : f s k = none) : ¬ HandlerOk f := by
  intro h
  have ht := (h s k t).mpr hs
  rw [hf] at ht
  cases ht
-- <<< GAP g7

-- >>> GAP g8 (core): every handler that accepts a write the rules refuse fails it.
theorem kills_unsound (f : Store → Nat → Option Store) (s t : Store) (k : Nat)
    (hf : f s k = some t) (hs : ¬ Step s (Act.deliver k) t) : ¬ HandlerOk f := by
  intro h
  exact hs ((h s k t).mp hf)
-- <<< GAP g8

end HandlerSpec
