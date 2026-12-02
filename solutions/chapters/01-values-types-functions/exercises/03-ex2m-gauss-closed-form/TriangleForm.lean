-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TriangleForm
`sumTo n` adds 0 + 1 + … + n one number at a time. Write `triangle`, the closed form for the
same numbers, as one expression in `n` built from `*`, `+` and `/`. The hidden checks compare
the two functions at the inputs 0 to 100: a test at 101 inputs, not a proof for every `n`.
The GAP may not apply a function, `sumTo` included: the point is the shortcut.
-/
namespace TriangleForm

/-- `sumTo n` is 0 + 1 + … + n. One line for 0, and one line for each number after it, which
uses the line before; chapter 02 teaches this way of writing a definition. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

/-- The `n`-th triangular number, n (n + 1) / 2, written as one expression in `n` with `*`, `+`
and `/`. -/
def triangle (n : Nat) : Nat :=
  -- >>> GAP g1 (core): the closed form n (n + 1) / 2, built from *, + and /
  n * (n + 1) / 2
  -- <<< GAP g1

end TriangleForm
