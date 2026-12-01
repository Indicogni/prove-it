-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MinAndDigits
Gate 09 twin: two functions and what they should do. `minList` returns the smallest element of a
non-empty list, and its specification comes in two halves: the result is in the list, and the
result is at most every element. `digits` counts the decimal digits of a number; its definition
names a measure and the proof that the measure shrinks, and that proof is yours. The file leaves
out lists that may be empty, leading zeros, and every number type other than `Nat`.
-/
namespace MinAndDigits

/-- The smallest element of the non-empty list `x :: xs`. `x` is the smallest element seen so
far; each step keeps the smaller of `x` and the next element. -/
def minList (x : Nat) : List Nat → Nat
  | [] => x
  | y :: ys => if x ≤ y then minList x ys else minList y ys

-- >>> GAP g1 (gate): prove that dividing a number that is at least 10 by 10 makes it smaller.
theorem tenth_lt (n : Nat) (h : ¬n < 10) : n / 10 < n := by
  exact Nat.div_lt_self (by omega) (by decide)
-- <<< GAP g1

/-- The number of decimal digits of `n` (one digit for `0`). The recursive call is on `n / 10`,
which is not a piece of `n`, so Lean needs a measure (`n`) and a proof that it shrinks
(`tenth_lt`, above). -/
def digits (n : Nat) : Nat :=
  if n < 10 then 1 else 1 + digits (n / 10)
termination_by n
decreasing_by exact tenth_lt n (by assumption)

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
-- <<< GAP helpers

-- >>> GAP g2 (gate): prove that the result of minList is an element of the list.
theorem minList_mem (x : Nat) (xs : List Nat) : minList x xs ∈ x :: xs := by
  induction xs generalizing x
  next =>
    rw [List.mem_cons]
    left
    rfl
  next y ys ih =>
    rw [minList]
    split
    · rw [List.mem_cons, List.mem_cons]
      rcases List.mem_cons.mp (ih x) with h | h
      · left
        exact h
      · right
        right
        exact h
    · rw [List.mem_cons]
      right
      exact ih y
-- <<< GAP g2

-- >>> GAP g3 (gate): prove that the result of minList is at most every element of the list.
theorem minList_le (x : Nat) (xs : List Nat) : ∀ z ∈ x :: xs, minList x xs ≤ z := by
  induction xs generalizing x
  next =>
    intro z hz
    rcases List.mem_cons.mp hz with h | h
    · rw [minList]
      omega
    · cases h
  next y ys ih =>
    intro z hz
    rw [minList]
    have hz2 : z = x ∨ z = y ∨ z ∈ ys := by
      rcases List.mem_cons.mp hz with h | h
      · left
        exact h
      · right
        exact List.mem_cons.mp h
    split
    · have hx := ih x x (by rw [List.mem_cons]; left; rfl)
      rcases hz2 with h | h | h
      · omega
      · omega
      · exact ih x z (by rw [List.mem_cons]; right; exact h)
    · have hy := ih y y (by rw [List.mem_cons]; left; rfl)
      rcases hz2 with h | h | h
      · omega
      · omega
      · exact ih y z (by rw [List.mem_cons]; right; exact h)
-- <<< GAP g3

-- >>> GAP g4 (gate): prove that multiplying a positive number by 10 adds one digit.
theorem digits_mul_ten (n : Nat) (h : 0 < n) : digits (10 * n) = digits n + 1 := by
  rw [digits]
  split
  · omega
  · have h2 : 10 * n / 10 = n := by omega
    rw [h2]
    omega
-- <<< GAP g4

end MinAndDigits
