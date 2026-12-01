-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MaxAndLog
Gate 09: two functions and what they should do. `maxList` returns the largest element of a
non-empty list, and its specification comes in two halves: the result is in the list, and every
element is at most the result. `log2` counts how many times a number can be halved before it
drops below 2; its definition names a measure and the proof that the measure shrinks, and that
proof is yours. The file leaves out lists that may be empty and every number type other than
`Nat`.
-/
namespace MaxAndLog

/-- The largest element of the non-empty list `x :: xs`. `x` is the largest element seen so
far; each step keeps the larger of `x` and the next element. -/
def maxList (x : Nat) : List Nat → Nat
  | [] => x
  | y :: ys => if x ≤ y then maxList y ys else maxList x ys

-- >>> GAP g1 (gate): prove that halving a number that is at least 2 makes it smaller.
theorem half_lt (n : Nat) (h : ¬n < 2) : n / 2 < n := by
  omega
-- <<< GAP g1

/-- The number of times `n` can be halved before it drops below 2. The recursive call is on
`n / 2`, which is not a piece of `n`, so Lean needs a measure (`n`) and a proof that it shrinks
(`half_lt`, above). -/
def log2 (n : Nat) : Nat :=
  if n < 2 then 0 else 1 + log2 (n / 2)
termination_by n
decreasing_by exact half_lt n (by assumption)

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
axiom log2_double_ax (n : Nat) (h : 0 < n) : log2 (2 * n) = log2 n + 1
-- <<< GAP helpers

-- >>> GAP g2 (gate): prove that the result of maxList is an element of the list.
theorem maxList_mem (x : Nat) (xs : List Nat) : maxList x xs ∈ x :: xs := by
  induction xs generalizing x
  next =>
    rw [List.mem_cons]
    left
    rfl
  next y ys ih =>
    rw [maxList]
    split
    · rw [List.mem_cons]
      right
      exact ih y
    · rw [List.mem_cons, List.mem_cons]
      rcases List.mem_cons.mp (ih x) with h | h
      · left
        exact h
      · right
        right
        exact h
-- <<< GAP g2

-- >>> GAP g3 (gate): prove that every element of the list is at most the result of maxList.
theorem le_maxList (x : Nat) (xs : List Nat) : ∀ z ∈ x :: xs, z ≤ maxList x xs := by
  induction xs generalizing x
  next =>
    intro z hz
    rcases List.mem_cons.mp hz with h | h
    · rw [maxList]
      omega
    · cases h
  next y ys ih =>
    intro z hz
    rw [maxList]
    have hz2 : z = x ∨ z = y ∨ z ∈ ys := by
      rcases List.mem_cons.mp hz with h | h
      · left
        exact h
      · right
        exact List.mem_cons.mp h
    split
    · have hy := ih y y (by rw [List.mem_cons]; left; rfl)
      rcases hz2 with h | h | h
      · omega
      · omega
      · exact ih y z (by rw [List.mem_cons]; right; exact h)
    · have hx := ih x x (by rw [List.mem_cons]; left; rfl)
      rcases hz2 with h | h | h
      · omega
      · omega
      · exact ih x z (by rw [List.mem_cons]; right; exact h)
-- <<< GAP g3

-- >>> GAP g4 (gate): prove that doubling a positive number adds one to its log2.
theorem log2_double (n : Nat) (h : 0 < n) : log2 (2 * n) = log2 n + 1 := by
  exact log2_double_ax n h
-- <<< GAP g4

end MaxAndLog
