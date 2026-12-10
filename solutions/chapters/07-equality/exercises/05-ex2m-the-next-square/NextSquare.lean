-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NextSquare
Core 07-05-ex2m (math variant). The square of `n + 1` is the square of `n` plus `2 * n + 1`, over
`Nat`: the reason consecutive squares differ by consecutive odd numbers. The `calc` chain's links
are written for you; each link's reason is a GAP. A second chain, over `Int`, joins two `≤` links:
how inequalities add. Nothing here is about real numbers.
-/
namespace NextSquare

/-- `(n + 1)²` multiplied out, one link at a time. -/
theorem next_square (n : Nat) : (n + 1) * (n + 1) = n * n + 2 * n + 1 := by
  calc (n + 1) * (n + 1)
      = n * (n + 1) + 1 * (n + 1) := by
        -- >>> GAP g1 (core): multiply out the left factor `(n + 1)` with one library equation.
        rw [Nat.add_mul]
        -- <<< GAP g1
    _ = (n * n + n * 1) + (1 * n + 1 * 1) := by
        -- >>> GAP g2 (core): multiply out both products on the right factor.
        rw [Nat.mul_add, Nat.mul_add]
        -- <<< GAP g2
    _ = (n * n + n) + (n + 1) := by
        -- >>> GAP g3 (core): remove every `* 1` and every `1 *`.
        rw [Nat.mul_one, Nat.one_mul, Nat.one_mul]
        -- <<< GAP g3
    _ = n * n + 2 * n + 1 := by
        -- >>> GAP g4 (core): this link is linear; close it with the arithmetic tactic.
        omega
        -- <<< GAP g4

/-- Two inequalities between integers add up: a chain of two `≤` links gives one `≤`. -/
theorem add_le_add_int (a b c d : Int) (hab : a ≤ b) (hcd : c ≤ d) : a + c ≤ b + d := by
  calc a + c
      ≤ b + c := by
        -- >>> GAP g5 (core): linear, with a hypothesis in the context: the arithmetic tactic.
        omega
        -- <<< GAP g5
    _ ≤ b + d := by
        -- >>> GAP g6 (core): linear again, with the other hypothesis in the context.
        omega
        -- <<< GAP g6

/-- Witness: `add_le_add_int` at `a := -2`, `b := 1`, `c := 0`, `d := 3`, where both hypotheses
hold. -/
theorem add_le_add_int_witness : (-2 : Int) + 0 ≤ 1 + 3 :=
  add_le_add_int (-2) 1 0 3 (by decide) (by decide)

end NextSquare
