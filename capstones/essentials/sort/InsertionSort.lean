-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InsertionSort
Essentials capstone, option (a): insertion sort, sorted and a permutation. A sort's
specification has two halves (lesson 09-02): the output is in order, and it holds the same
elements as the input. You prove both halves for `insertionSort`, then prove that each half alone
lets a wrong sort through, which is why the specification needs both. `~` is read "is a
permutation of" and needs `open List`; the file opens it for you.
-/
namespace EssentialsSort

open List

/-- `Sorted xs`: the list is in non-decreasing order. Three rules build every proof of it, as in
lesson 08-06. -/
inductive Sorted : List Nat → Prop
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) : x ≤ y → Sorted (y :: rest) → Sorted (x :: y :: rest)

/-- Put `x` before the first element that is at least `x`. -/
def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

/-- Insertion sort: insert each element into the sorted rest. -/
def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => insert x (insertionSort xs)

/-- A wrong sort that always answers the empty list. -/
def emptySort (_xs : List Nat) : List Nat := []

/-- A wrong sort that hands its input back unchanged. -/
def keepSort (xs : List Nat) : List Nat := xs

-- >>> GAP helpers (optional): your own lemmas, if you want them
-- <<< GAP helpers

/-! ## Part 1: the output is in order -/

/-- Inserting into a sorted list gives a sorted list. -/
theorem insert_sorted (x : Nat) (xs : List Nat) (h : Sorted xs) : Sorted (insert x xs) := by
  -- >>> GAP g1 (capstone): induction on the proof `h`, one case per rule of `Sorted`
  sorry -- GAP
  -- <<< GAP g1

/-- Witness: the hypothesis of `insert_sorted` can hold. The list `[1, 3]` is sorted. -/
theorem insert_sorted_witness : Sorted (insert 2 [1, 3]) := by
  apply insert_sorted 2 [1, 3]
  -- >>> GAP g2 (capstone): show that `[1, 3]` is sorted, rule by rule
  sorry -- GAP
  -- <<< GAP g2

/-- Insertion sort returns a sorted list, for every input. -/
theorem insertionSort_sorted (xs : List Nat) : Sorted (insertionSort xs) := by
  -- >>> GAP g3 (capstone): induction on `xs`, then `insert_sorted`
  sorry -- GAP
  -- <<< GAP g3

/-! ## Part 2: the output holds the same elements -/

/-- Inserting `x` gives a rearrangement of `x` put in front. -/
theorem insert_perm (x : Nat) (xs : List Nat) : insert x xs ~ x :: xs := by
  -- >>> GAP g4 (capstone): induction on `xs`; in the step, `by_cases` on `x ≤ y`
  sorry -- GAP
  -- <<< GAP g4

/-- Insertion sort keeps every element: its output is a permutation of its input. -/
theorem insertionSort_perm (xs : List Nat) : insertionSort xs ~ xs := by
  -- >>> GAP g5 (capstone): induction on `xs`; chain `insert_perm` with the induction hypothesis
  sorry -- GAP
  -- <<< GAP g5

/-! ## Part 3: why the specification needs both halves -/

/-- The always-empty sort passes the first half. -/
theorem emptySort_sorted (xs : List Nat) : Sorted (emptySort xs) := by
  -- >>> GAP g6 (capstone): what does `emptySort xs` compute?
  sorry -- GAP
  -- <<< GAP g6

/-- The second half kills the always-empty sort: it is false for some input. -/
theorem emptySort_killed : ¬ ∀ xs, emptySort xs ~ xs := by
  -- >>> GAP g7 (capstone): pick one input where the empty list is not a rearrangement of it
  sorry -- GAP
  -- <<< GAP g7

/-- The do-nothing sort passes the second half. -/
theorem keepSort_perm (xs : List Nat) : keepSort xs ~ xs := by
  -- >>> GAP g8 (capstone): every list is a rearrangement of itself
  sorry -- GAP
  -- <<< GAP g8

/-- The first half kills the do-nothing sort: it is false for some input. -/
theorem keepSort_killed : ¬ ∀ xs, Sorted (keepSort xs) := by
  -- >>> GAP g9 (capstone): pick one input that is out of order, and ask which rule built its proof
  sorry -- GAP
  -- <<< GAP g9

end EssentialsSort
