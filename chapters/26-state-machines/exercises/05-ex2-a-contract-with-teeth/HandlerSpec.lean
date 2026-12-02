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
  sorry -- GAP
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
  sorry -- GAP
-- <<< GAP g1

-- >>> GAP g2 (core): a handler without the fence check fails it.
theorem kills_unfenced : ¬ HandlerOk unfencedHandle := by
  sorry -- GAP
-- <<< GAP g2

-- >>> GAP g3 (core): every handler that refuses every write fails it.
theorem kills_refuse_all (f : Store → Nat → Option Store) (hf : ∀ s k, f s k = none) :
    ¬ HandlerOk f := by
  sorry -- GAP
-- <<< GAP g3

-- >>> GAP g4 (core): a handler that refuses a second write under the newest token fails it.
theorem kills_strict : ¬ HandlerOk strictHandle := by
  sorry -- GAP
-- <<< GAP g4

-- >>> GAP g5 (core): a handler that does not record the write fails it.
theorem kills_forget_log : ¬ HandlerOk forgetLog := by
  sorry -- GAP
-- <<< GAP g5

-- >>> GAP g6 (core): the same handler, written another way, meets your statement too.
theorem holds_nested : HandlerOk fencedNested := by
  sorry -- GAP
-- <<< GAP g6

-- >>> GAP g7 (core): every handler that refuses a write the rules allow fails it.
theorem kills_incomplete (f : Store → Nat → Option Store) (s t : Store) (k : Nat)
    (hs : Step s (Act.deliver k) t) (hf : f s k = none) : ¬ HandlerOk f := by
  sorry -- GAP
-- <<< GAP g7

-- >>> GAP g8 (core): every handler that accepts a write the rules refuse fails it.
theorem kills_unsound (f : Store → Nat → Option Store) (s t : Store) (k : Nat)
    (hf : f s k = some t) (hs : ¬ Step s (Act.deliver k) t) : ¬ HandlerOk f := by
  sorry -- GAP
-- <<< GAP g8

end HandlerSpec
