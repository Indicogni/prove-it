-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MergedLength
Read-the-state item 40-03-st. Two batches of `n` and `m` readings were merged into `xs`, and
together they hold at least one. A teammate started the proof with `generalize` (anchor `r1`) and
`cases`, and stopped. Read the states, answer the questions in `ANSWERS.toml`, then finish both
cases. The file models counts only.
-/
namespace MergedLength

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- The list a vector forgets to has exactly the length the type promised. -/
theorem toList_length {α : Type} {n : Nat} (xs : Vec α n) : xs.toList.length = n := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp [Vec.toList, ih]

/-- A merged batch with at least one reading has a length of the form "something plus one". After
`generalize`, which vector does the goal talk about, and what does each case know? -/
theorem length_pred_succ {α : Type} {n m : Nat} (xs : Vec α (n + m)) (h : 0 < n + m) :
    xs.toList.length = n + m - 1 + 1 := by
  generalize hk : n + m = k at xs -- @at r1
  cases xs with
  | nil =>
    -- >>> GAP g1 (read-state): the case of the empty vector; which two hypotheses clash?
    omega
    -- <<< GAP g1
  | cons a ys =>
    -- >>> GAP g2 (read-state): the case of a vector with a first value; count its list.
    simp [Vec.toList, toList_length]
    -- <<< GAP g2

/-- Witness: `length_pred_succ` on a real merged batch, one reading plus one. -/
theorem length_pred_succ_witness :
    (Vec.cons 3 (Vec.cons 4 Vec.nil) : Vec Nat (1 + 1)).toList.length = 1 + 1 - 1 + 1 :=
  length_pred_succ (n := 1) (m := 1) (Vec.cons 3 (Vec.cons 4 Vec.nil)) (by decide)

end MergedLength
