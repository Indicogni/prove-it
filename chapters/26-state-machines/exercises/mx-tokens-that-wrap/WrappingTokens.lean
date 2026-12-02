-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WrappingTokens
A lock service hands out fencing tokens, and the storage keeps the newest accepted token in an
8-bit field of its record header: a `Fin 256`, where adding past 255 starts again at 0. Every
round, a new lease is issued and its holder writes under the new token. Does the newest leader
stay able to write, round after round? And what changes if the token is a `Nat`?
-/
namespace WrappingTokens

/-- The lock service's newest token and the storage's fence, both kept in 8 bits. Values and the
other writes are left out. -/
structure Store where
  issued : Fin 256
  fence : Fin 256
  deriving Repr, DecidableEq

/-- No lease issued, nothing written. -/
def start : Store := { issued := 0, fence := 0 }

/-- A new lease: the next token, in 8 bits. -/
def lease (s : Store) : Store := { s with issued := s.issued + 1 }

/-- The fenced storage accepts a write under token `k` when `k` is at least the fence. -/
def write (s : Store) (k : Fin 256) : Option Store :=
  if s.fence ≤ k then some { s with fence := k } else none

/-- One round: a new lease, and its holder writes under the new token. A refused write leaves
the store as the lease left it. -/
def round (s : Store) : Store :=
  match write (lease s) (lease s).issued with
  | some t => t
  | none => lease s

/-- The store after `n` rounds. -/
def after : Nat → Store
  | 0 => start
  | n + 1 => round (after n)

/-- A store whose newest token is far above its fence. -/
def behind : Store := { issued := 200, fence := 7 }

/-- A store whose fence is above its newest token. -/
def ahead : Store := { issued := 3, fence := 7 }

/-- The same lock service and storage with tokens of unbounded size. -/
structure StoreN where
  issued : Nat
  fence : Nat
  deriving Repr, DecidableEq

/-- No lease issued, nothing written. -/
def startN : StoreN := { issued := 0, fence := 0 }

/-- A new lease: the next token. -/
def leaseN (s : StoreN) : StoreN := { s with issued := s.issued + 1 }

/-- The fenced storage accepts a write under token `k` when `k` is at least the fence. -/
def writeN (s : StoreN) (k : Nat) : Option StoreN :=
  if s.fence ≤ k then some { s with fence := k } else none

/-- One round: a new lease, and its holder writes under the new token. -/
def roundN (s : StoreN) : StoreN :=
  match writeN (leaseN s) (leaseN s).issued with
  | some t => t
  | none => leaseN s

/-- The store after `n` rounds. -/
def afterN : Nat → StoreN
  | 0 => startN
  | n + 1 => roundN (afterN n)

/-- The newest leader is not fenced out: a write under the newest token issued would be
accepted. -/
-- >>> GAP s1 (statement): write the property, using the two fields of the store
def LeaderNotFenced (s : Store) : Prop :=
  sorry -- GAP
-- <<< GAP s1

theorem holds_equal : ∀ k : Fin 256, LeaderNotFenced { issued := k, fence := k } := by
  -- >>> GAP g1 (mixed): prove that a store whose fence is its newest token is not fenced
  sorry -- GAP
  -- <<< GAP g1

theorem holds_behind : LeaderNotFenced behind := by
  -- >>> GAP g2 (mixed): prove it for the store `behind`
  sorry -- GAP
  -- <<< GAP g2

theorem kills_ahead : ¬ LeaderNotFenced ahead := by
  -- >>> GAP g3 (mixed): prove that the store `ahead` fences its newest leader
  sorry -- GAP
  -- <<< GAP g3

theorem kills_one_ahead :
    ∀ n : Nat, (hn : n + 1 < 256) →
      ¬ LeaderNotFenced { issued := ⟨n, by omega⟩, fence := ⟨n + 1, hn⟩ } := by
  -- >>> GAP g8 (mixed): prove that a fence one above the newest token fences its leader
  sorry -- GAP
  -- <<< GAP g8

theorem wraps : (255 : Fin 256) + 1 = 0 := by
  -- >>> GAP g4 (mixed): confirm what 8 bits do after 255
  sorry -- GAP
  -- <<< GAP g4

theorem fenced_before_wrap : ∀ n, n < 256 → LeaderNotFenced (after n) := by
  -- >>> GAP g5 (mixed): prove the property for every round before the counter wraps
  sorry -- GAP
  -- <<< GAP g5

theorem wrap_fences_leader : ¬ LeaderNotFenced (after 256) := by
  -- >>> GAP g6 (mixed): prove that after 256 rounds the newest leader is fenced out
  sorry -- GAP
  -- <<< GAP g6

theorem nat_tokens_ok : ∀ n, (afterN n).fence ≤ (afterN n).issued := by
  -- >>> GAP g7 (mixed): prove that with Nat tokens the newest leader is never fenced out
  sorry -- GAP
  -- <<< GAP g7

/-- Witness: `fenced_before_wrap` applied to the last round before the counter wraps. -/
theorem fenced_before_wrap_witness : LeaderNotFenced (after 255) :=
  fenced_before_wrap 255 (by decide)

end WrappingTokens
