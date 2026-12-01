-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OneReasonPerLink
Warm-up 07-05-ex1. Two `calc` chains whose links are written for you; each link's reason is a GAP.
The first chain joins three equations you are given as hypotheses. The second rewrites a sum of
natural numbers with one library equation per link. Nothing here uses `omega`: it is switched off
for this item, so each reason is a hypothesis or a rewrite.
-/
namespace OneReasonPerLink

/-- Three equations in a row give the equation between the two ends. -/
theorem chain3 (a b c d : Nat) (h1 : a = b) (h2 : b = c) (h3 : c = d) : a = d :=
  calc a = b :=
        -- >>> GAP g1 (warm-up): the reason for `a = b` is one of the hypotheses.
        sorry -- GAP
        -- <<< GAP g1
    _ = c :=
        -- >>> GAP g2 (warm-up): the reason for `b = c`.
        sorry -- GAP
        -- <<< GAP g2
    _ = d :=
        -- >>> GAP g3 (warm-up): the reason for `c = d`.
        sorry -- GAP
        -- <<< GAP g3

/-- A sum with a `+ 0` and a `* 1` in it, tidied one library equation per link. -/
theorem zero_one_swap (a b : Nat) : a + 0 + b * 1 = b + a := by
  calc a + 0 + b * 1
      = a + b * 1 := by
        -- >>> GAP g4 (warm-up): remove the `+ 0` with one rewrite.
        sorry -- GAP
        -- <<< GAP g4
    _ = a + b := by
        -- >>> GAP g5 (warm-up): remove the `* 1` with one rewrite.
        sorry -- GAP
        -- <<< GAP g5
    _ = b + a := by
        -- >>> GAP g6 (warm-up): swap the two sides of the sum with one rewrite.
        sorry -- GAP
        -- <<< GAP g6

/-- Witness for `chain3`: the theorem itself at `a = b = c = d = 5`; each hypothesis `5 = 5` is
proved by `rfl`. -/
theorem chain3_witness : (5 : Nat) = 5 :=
  chain3 5 5 5 5 (by rfl) (by rfl) (by rfl)

end OneReasonPerLink
