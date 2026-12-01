-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClampSorted
A sensor reports readings in order, and a display caps each reading at a maximum `b`. Does
capping keep the readings in order? `clampAll b xs` caps every element; the proof follows the rules
that built the proof that `xs` is sorted. Where does the comparison in the case `cons` come from?
-/
namespace ClampSorted

/-- `Sorted xs`: the list is in non-decreasing order. Three rules build every proof of it. -/
inductive Sorted : List Nat → Prop
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) : x ≤ y → Sorted (y :: rest) → Sorted (x :: y :: rest)

/-- Cap one reading at `b`. -/
def clamp (b x : Nat) : Nat := if x ≤ b then x else b

/-- Cap every reading at `b`. -/
def clampAll (b : Nat) : List Nat → List Nat
  | [] => []
  | x :: xs => clamp b x :: clampAll b xs

#eval clampAll 50 [12, 40, 55, 90] -- @at run

/-- Capping keeps two readings in order. Two `if`s with different tests: two `split`s. -/
theorem clamp_le (b x y : Nat) (h : x ≤ y) : clamp b x ≤ clamp b y := by
  unfold clamp -- @at k1
  split -- @at k2
  · split -- @at k3
    · omega -- @at k4
    · omega -- @at k5
  · split -- @at k6
    · omega -- @at k7
    · omega -- @at k8

/-- Capping keeps a sorted list sorted: one case per rule of `Sorted`. -/
theorem clampAll_sorted (b : Nat) (xs : List Nat) (h : Sorted xs) : Sorted (clampAll b xs) := by
  induction h with -- @at a1
  | nil => exact Sorted.nil -- @at a2
  | single x => exact Sorted.single (clamp b x) -- @at a3
  | cons x y rest hxy hs ih => exact Sorted.cons (clamp b x) (clamp b y) (clampAll b rest) (clamp_le b x y hxy) ih -- @at a4

end ClampSorted
