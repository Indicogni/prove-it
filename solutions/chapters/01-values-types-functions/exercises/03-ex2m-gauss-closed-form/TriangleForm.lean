-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TriangleForm
`sumTo n` adds 0 + 1 + … + n one number at a time. Write `triangle`, the closed form for the
same numbers, as one expression in `n` built from `mul`, `next` and `/`. The hidden checks compare
the two functions at the inputs 0 to 100: a test at 101 inputs, not a proof for every `n`.
-/
namespace TriangleForm

/-- `mul a b` is `a` times `b`. -/
def mul (a b : Nat) : Nat := a * b

/-- `next n` is `n + 1`, the number after `n`. -/
def next (n : Nat) : Nat := n + 1

/-- The `n`-th triangular number, n (n + 1) / 2, written as one expression in `n` with `mul`,
`next` and `/`. -/
def triangle (n : Nat) : Nat :=
  -- >>> GAP g1 (core): the closed form n (n + 1) / 2, built from mul, next and /
  mul n (next n) / 2
  -- <<< GAP g1

/-- `sumTo n` is 0 + 1 + … + n. One line for 0, and one line for each number after it, which
uses the line before; chapter 02 teaches this way of writing a definition. It comes after
`triangle`, so `triangle` cannot call it. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

end TriangleForm
