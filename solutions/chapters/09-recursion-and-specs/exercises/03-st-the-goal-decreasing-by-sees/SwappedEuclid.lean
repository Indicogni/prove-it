-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SwappedEuclid
Read-the-state item for lesson 09-03. `demos/EuclidMeasure.lean` shows the goal Lean prints
when `euclid` names its measure and gives no `decreasing_by`. `gcdMod` is Euclid's algorithm with
the two arguments swapped: the divisor is on the left and the measure is `a`. Which goal does its
recursive call give Lean, and which hypothesis comes with it? Nothing here proves that `gcdMod`
returns a greatest common divisor.
-/
namespace SwappedEuclid

/-- The remainder of `b` divided by `a` is smaller than `a`, when `a` is not 0. -/
theorem mod_shrinks (a b : Nat) (h : ¬a = 0) : b % a < a := by
  -- >>> GAP g1 (read-state): prove the decrease that gcdMod's recursive call needs.
  exact Nat.mod_lt b (by omega)
  -- <<< GAP g1

/-- Euclid's algorithm with the divisor on the left: replace `(a, b)` by `(b % a, a)` until `a`
is 0. The measure is `a`. -/
def gcdMod (a b : Nat) : Nat :=
  if a = 0 then b else gcdMod (b % a) a
termination_by a
decreasing_by exact mod_shrinks a b (by assumption)

#guard gcdMod 462 1071 == 21
#guard gcdMod 0 5 == 5

/-- Witness: `mod_shrinks` at `a := 462` and `b := 1071`, where its hypothesis holds. -/
theorem mod_shrinks_witness : 1071 % 462 < 462 :=
  mod_shrinks 462 1071 (by decide)

end SwappedEuclid
