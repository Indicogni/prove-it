-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PositiveDivisor
Warm-up 40-00-ex1. A positive divisor is a pair: a number and a proof that it is positive. The
supplied `residue` returns the remainder of `n` on division by such a divisor, as a value of
`Fin d.1`. You prove five facts about it, each from a blank proof. Nothing here is about how a
program stores these values.
-/
namespace PositiveDivisor

/-- The residue of `n` modulo a positive divisor `d`: the remainder, packed with its bound. -/
def residue (d : {d : Nat // 0 < d}) (n : Nat) : Fin d.1 :=
  ⟨n % d.1, Nat.mod_lt n d.2⟩

/-- The number inside a residue is the remainder. -/
theorem residue_val (d : {d : Nat // 0 < d}) (n : Nat) : (residue d n).val = n % d.1 := by
  -- >>> GAP g1 (warm-up): the number inside the pair is the remainder, by computation.
  rfl
  -- <<< GAP g1

/-- The number inside a residue is below the divisor. -/
theorem residue_lt (d : {d : Nat // 0 < d}) (n : Nat) : (residue d n).val < d.1 := by
  -- >>> GAP g2 (warm-up): a value of `Fin d.1` carries this bound.
  exact (residue d n).isLt
  -- <<< GAP g2

/-- The residue of 23 modulo 7 has the number 2 inside. -/
theorem residue_23_mod_7 : (residue ⟨7, by decide⟩ 23).val = 2 := by
  -- >>> GAP g3 (warm-up): Lean can compute both sides.
  rfl
  -- <<< GAP g3

/-- Every positive divisor is at least 1. -/
theorem one_le (d : {d : Nat // 0 < d}) : 1 ≤ d.1 := by
  -- >>> GAP g4 (warm-up): take the divisor apart into its number and its proof.
  obtain ⟨v, hv⟩ := d
  exact hv
  -- <<< GAP g4

/-- Two numbers with the same remainder have residues with the same number inside. -/
theorem residue_val_congr (d : {d : Nat // 0 < d}) (m n : Nat) (h : m % d.1 = n % d.1) :
    (residue d m).val = (residue d n).val := by
  -- >>> GAP g5 (warm-up): both sides are remainders; the hypothesis says they are equal.
  exact h
  -- <<< GAP g5

/-- Witness: modulo 5, the numbers 2 and 17 have the same remainder. -/
theorem residue_val_congr_witness : (residue ⟨5, by decide⟩ 2).val = (residue ⟨5, by decide⟩ 17).val :=
  residue_val_congr ⟨5, by decide⟩ 2 17 rfl

end PositiveDivisor
