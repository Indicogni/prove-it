-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ConsInsert
Read-the-state item 09-05-st. First read the proof state of `demos/InsertIfLeft.lean` where it
fails, and answer the questions in `ANSWERS.toml`. Then prove `cons_insert_sorted`, the hard step
of `insert_sorted` on its own.
-/
namespace ConsInsert

/-- `Sorted xs`: the list is in non-decreasing order. Three rules build every proof of it. -/
inductive Sorted : List Nat → Prop
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) : x ≤ y → Sorted (y :: rest) → Sorted (x :: y :: rest)

/-- Put `x` into a sorted list, before the first element that is at least `x`. -/
def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

/-- `x` does not go in front of `y`, so `y` stays first and `x` goes into the rest. If the rest
with `x` inserted is sorted, is the whole list sorted? -/
-- >>> GAP g1 (read-state): take the `if` apart in the goal and in `h`, then match the cases.
theorem cons_insert_sorted (x y z : Nat) (rest : List Nat) (hxy : ¬x ≤ y) (hyz : y ≤ z)
    (h : Sorted (insert x (z :: rest))) : Sorted (y :: insert x (z :: rest)) := by
  rw [insert] at h
  rw [insert]
  split
  · split at h
    · exact Sorted.cons y x (z :: rest) (by omega) h
    · omega
  · split at h
    · omega
    · exact Sorted.cons y z (insert x rest) hyz h
-- <<< GAP g1

/-- Witness: `cons_insert_sorted` at `x = 4`, `y = 1`, `z = 3`, `rest = [5]`, with a proof built by
the rules that `insert 4 [3, 5]`, which is `[3, 4, 5]`, is sorted. -/
theorem cons_insert_sorted_witness : Sorted (1 :: insert 4 [3, 5]) :=
  cons_insert_sorted 4 1 3 [5] (by decide) (by decide)
    (Sorted.cons 3 4 [5] (by decide) (Sorted.cons 4 5 [] (by decide) (Sorted.single 5)))

end ConsInsert
