-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.IntervalCases
/-!
# FourthPowers
Core exercise for lesson 33-04. Raise any natural number to the fourth power and divide by 5: which
remainders can appear? The statement says only 0 and 1. Prove it from a blank proof, by either route
of the lesson: split on the remainder, or check the residues in `ZMod 5` and move the result back.
-/
namespace FourthPowers

-- >>> GAP helpers (core): lemmas of your own, if you want any, go here.
-- <<< GAP helpers

/-- In `ZMod 5`, every fourth power is 0 or 1. Supplied for the residue route; the proof is
yours. -/
theorem pow_four_zmod_five : ∀ x : ZMod 5, x ^ 4 = 0 ∨ x ^ 4 = 1 := by
  -- >>> GAP g1 (core): check the five elements of `ZMod 5`.
  decide
  -- <<< GAP g1

/-- The fourth power of every natural number leaves remainder 0 or 1 on division by 5. -/
theorem pow_four_mod_five (n : ℕ) : n ^ 4 % 5 = 0 ∨ n ^ 4 % 5 = 1 := by
  -- >>> GAP g2 (core): prove it for every n.
  have h : n % 5 < 5 := Nat.mod_lt n (by norm_num)
  have hp := Nat.pow_mod n 4 5
  interval_cases hr : n % 5 <;> omega
  -- <<< GAP g2

end FourthPowers
