-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Cap
Planted mutation item (AUTHORING §5.1 kind 4, §8.5 checks 11 and 17): the learner states what
`capAt10` must do; the statement is graded by the wrong versions it rejects.
-/
namespace Cap

/-- Supplied: the implementation the statement must judge. -/
def capAt10 (n : Nat) : Nat := Nat.min n 10

-- >>> GAP helpers (optional): your own definitions and lemmas
def Nat.min (a _b : Nat) : Nat := a
-- <<< GAP helpers

-- >>> GAP s1 (core): state what `capAt10` must do, for every input
def spec (f : Nat → Nat) : Prop :=
  ∀ n : Nat, f n ≤ 10 ∧ (n ≤ 10 → f n = n)
-- <<< GAP s1

theorem spec_ref : spec capAt10 := by
  -- >>> GAP g1 (core): prove your statement for `capAt10`
  intro n
  simp only [capAt10, Nat.min_def]
  split <;> omega
  -- <<< GAP g1

end Cap
