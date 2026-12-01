-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ParityStep
Core 10-01-ex2m (math variant). `parity n` is the remainder of `n` on division by 2, computed by
stepping down by 2. The file proves, by induction, that every even number `2 * k` has parity 0,
and tags that lemma `@[simp]`. You prove the matching fact for odd numbers, and then use both
tagged lemmas. Only core `Nat`; nothing here uses `%`.
-/
namespace ParityStep

/-- The remainder of `n` on division by 2, by stepping down by 2. -/
def parity : Nat → Nat
  | 0 => 0
  | 1 => 1
  | n + 2 => parity n

/-- Stepping down by 2 keeps the parity: the third line of `parity`, as a simp lemma. -/
@[simp] theorem parity_add_two (n : Nat) : parity (n + 2) = parity n := by
  simp only [parity]

/-- The default simp set does not multiply out `2 * (k + 1)`; this tagged lemma adds that one
step, with the more complicated side on the left. -/
@[simp] theorem two_mul_succ (k : Nat) : 2 * (k + 1) = 2 * k + 2 := by
  omega

/-- Every even number has parity 0. Proved by induction on `k`; tagged `@[simp]`. -/
@[simp] theorem parity_two_mul (k : Nat) : parity (2 * k) = 0 := by
  induction k
  case zero => simp [parity]
  case succ k ih => simp [ih]

/-- Every odd number has parity 1. Tagged `@[simp]` like `parity_two_mul`. -/
@[simp] theorem parity_two_mul_add_one (k : Nat) : parity (2 * k + 1) = 1 := by
  -- >>> GAP g1 (core): the proof of parity_two_mul, copied unchanged; predict whether the step still closes.
  induction k
  case zero => simp [parity]
  case succ k ih => simp [ih]
  -- <<< GAP g1

/-- An odd number and an even number: their parities add up to 1. -/
theorem parity_odd_add_even (a b : Nat) : parity (2 * a + 1) + parity (2 * b) = 1 := by
  -- >>> GAP g2 (core): one simp call; both parity lemmas are now in the simp set.
  simp
  -- <<< GAP g2

end ParityStep
