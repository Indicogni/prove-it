-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AtLeastUpTo
Core 09-01-ex2m (math). The model is complete: `evensUpTo_eq` proves that counting the even
numbers in `0, 1, …, n` one at a time gives `n / 2 + 1`. Your task is a count with a different
test: how many of `0, 1, …, n` are at least a bound `m`? The closed form is `n + 1 - m`, where
`-` stops at `0`. Compare the two definitions case by case before you copy anything.
-/
namespace AtLeastUpTo

/-- The model's count: the even numbers among `0, 1, …, n`. -/
def evensUpTo : Nat → Nat
  | 0 => 1
  | n + 1 => (if (n + 1) % 2 = 0 then 1 else 0) + evensUpTo n

/-- The model, complete: the count equals the closed form for every `n`. -/
theorem evensUpTo_eq (n : Nat) : evensUpTo n = n / 2 + 1 := by
  induction n
  next => rfl
  next n ih =>
    rw [evensUpTo, ih]
    split
    · omega
    · omega

/-- Your count: the numbers among `0, 1, …, n` that are at least `m`. -/
def atLeastUpTo (m : Nat) : Nat → Nat
  | 0 => if m ≤ 0 then 1 else 0
  | n + 1 => (if m ≤ n + 1 then 1 else 0) + atLeastUpTo m n

-- >>> GAP g1 (core): prove the count equals the closed form for every `m` and `n`.
theorem atLeastUpTo_eq (m n : Nat) : atLeastUpTo m n = n + 1 - m := by
  induction n
  next =>
    rw [atLeastUpTo]
    split
    · omega
    · omega
  next n ih =>
    rw [atLeastUpTo, ih]
    split
    · omega
    · omega
-- <<< GAP g1

end AtLeastUpTo
