-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Capacity
Core exercise (code lens) 08-01-ex2. A growable buffer starts with room for one item and doubles
its room each time it grows. `capacity n` is its room after `n` growths. The worked proof about
`double` is a model to adapt. It says nothing about memory, allocation or overflow: room is
only counted.
-/
namespace Capacity

/-- Twice `n`, by adding 2 once per step down to 0. -/
def double : Nat → Nat
  | 0 => 0
  | n + 1 => double n + 2

/-- Worked model: induction on `n`, open the definition once, use `ih`, finish the arithmetic. -/
theorem double_eq (n : Nat) : double n = 2 * n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [double]
    rw [ih]
    omega

/-- The room of the buffer after `n` growths: one item at the start, doubled at each growth. -/
def capacity : Nat → Nat
  | 0 => 1
  | n + 1 => 2 * capacity n

/-- After `n` growths the buffer has room for at least `n + 1` items, for every `n`. -/
theorem capacity_ge (n : Nat) : n + 1 ≤ capacity n := by
  -- >>> GAP g1 (core): prove the bound for every `n`.
  induction n with
  | zero => decide
  | succ k ih =>
    rw [capacity]
    omega
  -- <<< GAP g1

end Capacity
