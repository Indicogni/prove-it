-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FirstOfTwoBatches
Read-the-state item 40-05-st. Two batches of sensor readings are joined, and the first reading of
the joined batch is the first reading of the first batch. The same fact in two designs: the vector
`Vec`, whose length is in its type, and a plain `List`, with a default value and a hypothesis
beside it. Both proofs start with `cases xs`. Read the two states after that line, answer the
questions in `ANSWERS.toml`, then finish both proofs. Nothing here models when readings arrive.
-/
namespace FirstOfTwoBatches

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The values of `xs`, then the values of `ys`; the length computes along the recursion on `xs`. -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)

/-- The first value of a vector that has at least one. -/
def Vec.head {α : Type} {n : Nat} : Vec α (n + 1) → α
  | cons a _ => a

/-- The first value of a plain list, or the default `d` when the list is empty. -/
def headOr {α : Type} (d : α) : List α → α
  | [] => d
  | a :: _ => a

/-- Inside the type: `xs` has length `n + 1`, so it has a first value. How many goals does
`cases xs` leave? -/
theorem head_append {α : Type} {n m : Nat} (xs : Vec α (n + 1)) (ys : Vec α m) :
    (xs.append ys).head = xs.head := by
  cases xs -- @at c1
  -- >>> GAP g1 (read-state): close what `cases xs` left.
  sorry -- GAP
  -- <<< GAP g1

/-- Beside the type: `h` says that `xs` is not empty. Which goal after `cases xs` needs `h`? -/
theorem headOr_append {α : Type} (d : α) (xs ys : List α) (h : xs ≠ []) :
    headOr d (xs ++ ys) = headOr d xs := by
  cases xs -- @at c2
  · -- the first goal `cases xs` left
    -- >>> GAP g2 (read-state): close the first goal; which hypothesis says something false?
    sorry -- GAP
    -- <<< GAP g2
  · -- the second goal
    -- >>> GAP g3 (read-state): close the second goal.
    sorry -- GAP
    -- <<< GAP g3

/-- Witness: `headOr_append` on two real batches of readings. -/
theorem headOr_append_witness : headOr 0 ([3, 5] ++ [7]) = headOr 0 [3, 5] :=
  headOr_append 0 [3, 5] [7] (by decide)

end FirstOfTwoBatches
