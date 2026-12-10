-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SearchRead
Read-the-state item for lesson 45-01. `grind`, run alone on `le_total`, gave up and printed values
for `x` and `total xs` that satisfy every linear fact it had collected. Can those values belong to
a real board? Here `le_total` is supplied, proved by induction. Use it to prove that a positive
score on a board makes the total positive.
-/
namespace SearchRead

/-- The sum of all scores on the board. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- Every score is at most the total. -/
theorem le_total (xs : List Nat) (x : Nat) (h : x ∈ xs) : x ≤ total xs := by
  induction xs with
  | nil => cases h
  | cons y ys ih =>
    simp only [total]
    cases h with
    | head => omega
    | tail _ hm =>
      have hle := ih hm
      omega

/-- A board that holds a positive score has a positive total. -/
theorem total_pos_of_mem (xs : List Nat) (x : Nat) (h : x ∈ xs) (hx : 0 < x) : 0 < total xs := by
  -- >>> GAP g1 (read-state): use le_total at this board and this score.
  have hle := le_total xs x h
  omega
  -- <<< GAP g1

/-- Witness: `total_pos_of_mem` on the board `[1]`, which holds the positive score 1. -/
theorem total_pos_of_mem_witness : 0 < total [1] :=
  total_pos_of_mem [1] 1 (by decide) (by decide)

end SearchRead
