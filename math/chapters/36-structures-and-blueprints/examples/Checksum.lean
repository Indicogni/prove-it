-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.ZMod.Basic

/-!
# Checksum
Lesson 36-03: a parity bit for an 8-bit word. A word is eight bits, each `0` or `1` in `ZMod 2`,
and adding two words adds them bit by bit, with `1 + 1 = 0`. The parity bit is the sum of the
eight bits. Does it respect addition? Which transmission errors does it notice, and which does it
miss?
-/
namespace Checksum

/-- The parity bit of a word: the sum of its eight bits, modulo 2. -/
def parity : (Fin 8 → ZMod 2) →+ ZMod 2 where
  toFun v := ∑ i, v i
  map_zero' := by simp
  map_add' v w := Finset.sum_add_distrib

/-- An error that flips bits 0 and 3 of a word. -/
def twoFlips : Fin 8 → ZMod 2 := fun i => if i = 0 ∨ i = 3 then 1 else 0

/-- An error that flips bit 5 of a word. -/
def oneFlip : Fin 8 → ZMod 2 := fun i => if i = 5 then 1 else 0

/-- Does the parity bit notice the two-bit error? -/
theorem twoFlips_unseen : parity twoFlips = 0 := by
  decide

/-- Does it notice the one-bit error? -/
theorem oneFlip_seen : parity oneFlip ≠ 0 := by
  decide

/-- A word `v` arrives as `v + twoFlips`. Does its parity bit change? -/
theorem parity_blind (v : Fin 8 → ZMod 2) : parity (v + twoFlips) = parity v := by
  rw [map_add] -- @at b1
  rw [twoFlips_unseen] -- @at b2
  rw [add_zero] -- @at b3

end Checksum
