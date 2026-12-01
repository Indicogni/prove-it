-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RewriteChains
Warm-up for lesson 07-02: rewriting with library equations and with a hypothesis, in either
direction, and turning an equation round with `symm`. Plain `Nat` arithmetic; nothing here is
about code.
-/
namespace RewriteChains

/-- Worked: `Nat.zero_add` says `0 + n = n`; its left side is in the goal, so `rw` replaces it,
and the `rfl` that `rw` tries at the end closes `n = n`. -/
theorem zero_add_rw (n : Nat) : 0 + n = n := by
  rw [Nat.zero_add]

/-- Two library rules in one list: first drop the `+ 0`, then swap the operands. -/
theorem add_zero_comm (a b : Nat) : a + b + 0 = b + a := by
  -- >>> GAP g1 (warm-up): two library rules in one rw list, the + 0 first.
  rw [Nat.add_zero, Nat.add_comm]
  -- <<< GAP g1

/-- A hypothesis is a rewrite rule too. -/
theorem back (a b : Nat) (h : a = b) : b + 1 = a + 1 := by
  -- >>> GAP g2 (warm-up): rewrite with the hypothesis h.
  rw [h]
  -- <<< GAP g2

/-- `h` has the two sides the wrong way round for the goal. -/
theorem turn (a b : Nat) (h : a = 2 * b) : 2 * b = a := by
  -- >>> GAP g3 (warm-up): turn the goal round, then use h.
  symm
  exact h
  -- <<< GAP g3

/-- Witnesses: `back` at `a := 3`, `b := 3`, and `turn` at `a := 8`, `b := 4`; one `decide`
per hypothesis. -/
theorem back_witness : 3 + 1 = 3 + 1 :=
  back 3 3 (by decide)

theorem turn_witness : 2 * 4 = 8 :=
  turn 8 4 (by decide)

end RewriteChains
