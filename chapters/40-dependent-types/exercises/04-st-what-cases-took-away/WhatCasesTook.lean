-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WhatCasesTook
Read-the-state item 40-04-st. A teammate is proving that `cons a` keeps heterogeneous equality.
The first line takes the equation between the two lengths apart (anchor `k1`); the second takes the
`HEq` hypothesis apart (anchor `k2`); then the teammate stopped. Read the state after each line,
answer the questions in `ANSWERS.toml`, then finish the proof.
-/
namespace WhatCasesTook

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Putting the same reading `a` in front of two batches that agree across their types gives two
batches that agree. After each `cases` line, which hypotheses are still in the context, and what
type does each batch have? -/
theorem cons_heq {α : Type} {p q : Nat} (h : p = q) (a : α) (xs : Vec α p) (ys : Vec α q)
    (hxy : HEq xs ys) : HEq (Vec.cons a xs) (Vec.cons a ys) := by
  cases h -- @at k1
  cases hxy -- @at k2
  -- >>> GAP g1 (read-state): close the goal that is left.
  sorry -- GAP
  -- <<< GAP g1

/-- Witness: `cons_heq` on two copies of one batch of length `0 + 1`, read as length 1. -/
theorem cons_heq_witness :
    HEq (Vec.cons 4 (Vec.cons 9 Vec.nil) : Vec Nat (0 + 1 + 1))
      (Vec.cons 4 (Vec.cons 9 Vec.nil) : Vec Nat 2) :=
  cons_heq (Nat.zero_add 1) 4 (Vec.cons 9 Vec.nil) (Vec.cons 9 Vec.nil) HEq.rfl

end WhatCasesTook
