-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MapOrder
Core 09-05-ex2m (math). `double_sorted` is proved as the model: doubling every element of a sorted
list keeps it sorted. Two more maps follow. `shift c` takes `c` from every element, and `flip c`
takes every element from `c`; `-` stops at `0`. `shift_sorted` says the first keeps every sorted
list sorted; `flip_unsorted` says the second does not. The model's proof fits one of the two
statements. What does the other one need?
-/
namespace MapOrder

/-- `Sorted xs`: the list is in non-decreasing order. Three rules build every proof of it. -/
inductive Sorted : List Nat → Prop
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) : x ≤ y → Sorted (y :: rest) → Sorted (x :: y :: rest)

/-- Multiply every element by `2`. -/
def double : List Nat → List Nat
  | [] => []
  | x :: xs => (2 * x) :: double xs

/-- Take `c` from every element. -/
def shift (c : Nat) : List Nat → List Nat
  | [] => []
  | x :: xs => (x - c) :: shift c xs

/-- Take every element from `c`. -/
def flip (c : Nat) : List Nat → List Nat
  | [] => []
  | x :: xs => (c - x) :: flip c xs

/-- Model: doubling keeps the order. -/
theorem double_sorted (xs : List Nat) (h : Sorted xs) : Sorted (double xs) := by
  induction h with
  | nil => exact Sorted.nil
  | single x => exact Sorted.single (2 * x)
  | cons x y rest hxy hs ih => exact Sorted.cons (2 * x) (2 * y) (double rest) (by omega) ih

/-- Taking `c` from every element keeps the order. -/
-- >>> GAP g1 (core): one case per rule of `Sorted`, as in `double_sorted`.
theorem shift_sorted (c : Nat) (xs : List Nat) (h : Sorted xs) : Sorted (shift c xs) := by
  induction h with
  | nil => exact Sorted.nil
  | single x => exact Sorted.single (x - c)
  | cons x y rest hxy hs ih =>
    exact Sorted.cons (x - c) (y - c) (shift c rest) (by omega) ih
-- <<< GAP g1

/-- Taking every element from `10` does not keep every sorted list sorted. -/
-- >>> GAP g2 (core): one sorted list whose image is not sorted is enough.
theorem flip_unsorted : ¬ ∀ xs, Sorted xs → Sorted (flip 10 xs) := by
  intro h
  have h2 := h [1, 2] (Sorted.cons 1 2 [] (by decide) (Sorted.single 2))
  cases h2
  next h98 _ => omega
-- <<< GAP g2

/-- Witness: `shift_sorted` with `c = 5`, applied to a proof that `[1, 7]` is sorted. -/
theorem shift_sorted_witness : Sorted (shift 5 [1, 7]) :=
  shift_sorted 5 [1, 7] (Sorted.cons 1 7 [] (by decide) (Sorted.single 7))

end MapOrder
