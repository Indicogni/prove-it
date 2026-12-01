-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OddSquares
Stretch 08-02-ex3. The first `n` odd numbers add up to `n * n`, for every `n`, by induction. The
step multiplies expressions that contain `k`, which `omega` cannot do; rewriting facts about `*`
and `+` do it instead, as in the lesson's proof of `sumTo_formula`. Nothing here is about `Int`
or real numbers.
-/
namespace OddSquares

/-- The sum of the first `n` odd numbers, `1 + 3 + 5 + …`: the call for `n + 1` adds `2 * n + 1`. -/
def sumOdd : Nat → Nat
  | 0 => 0
  | n + 1 => sumOdd n + (2 * n + 1)

/-- The first `n` odd numbers add up to `n * n`. -/
theorem sumOdd_formula (n : Nat) : sumOdd n = n * n := by
  -- >>> GAP g1 (stretch): the odd numbers add up to a square, for every `n`.
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [sumOdd, ih, Nat.add_mul, Nat.mul_add, Nat.mul_add]
    omega
  -- <<< GAP g1

end OddSquares
