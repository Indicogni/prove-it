-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DoubleInduction
`double n = 2 * n` for every natural number `n`, proved three ways: with `induction … with`, with
plain `induction` and `case`, and as a recursive function that returns a proof. Every step carries
its SAFE or CHOICE label for Proof Theater (lesson 08-01). It says nothing about fixed-width
machine integers.
-/
namespace DoubleInduction

/-- Twice `n`, by adding 2 once per step down to 0. -/
def double : Nat → Nat
  | 0 => 0
  | n + 1 => double n + 2

/-- `double n` is `2 * n` for every `n`. How many goals does `induction n` leave, and what does
`ih` say in the step? -/
theorem double_eq (n : Nat) : double n = 2 * n := by
  induction n with -- @at s1 -- @safe
  | zero => rfl -- @at s2 -- @safe
  | succ k ih =>
    rw [double] -- @at s3 -- @safe
    rw [ih] -- @at s4 -- @safe
    omega -- @at s5 -- @safe

/-- The same proof with plain `induction n`: the cases get names only when `case` gives them. -/
theorem double_eq_cases (n : Nat) : double n = 2 * n := by
  induction n -- @at c1 -- @safe
  case zero => rfl -- @at c2 -- @safe
  case succ k ih =>
    rw [double] -- @at c3 -- @safe
    rw [ih] -- @at c4 -- @safe
    omega -- @at c5 -- @safe

/-- The same claim as a recursive function: a proof for `0`, and a proof for `k + 1` that calls
itself on `k`. Compare it with `double`, line by line. -/
theorem double_eq_rec : (n : Nat) → double n = 2 * n
  | 0 => by rfl -- @at r1 -- @safe
  | k + 1 => by
    rw [double] -- @at r2 -- @safe
    rw [double_eq_rec k] -- @at r3 -- @safe
    omega -- @at r4 -- @safe

end DoubleInduction
