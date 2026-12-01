-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwoFunctions
Two small functions, `inc` and `triple`, applied inside each other and next to an operator. For
`triple (inc 4)` you rewrite in two orders and record one frame of each; for the other expressions
you find the value. Each answer is one number: no operations, no proof.
-/
namespace TwoFunctions

/-- `inc n` is `n + 1`: one more than `n`. Lesson 01-03 shows how to write a definition like
this one. -/
def inc (n : Nat) : Nat := n + 1

/-- `triple n` is `n + n + n`. -/
def triple (n : Nat) : Nat := n + n + n

/-- Rewrite `triple (inc 4)` inside-out: work the inner call `inc 4` out to a number first. The
expression is then `triple k` for one number `k`. This is `k`. -/
def insideFirst : Nat :=
  -- >>> GAP g1 (core): the number k in triple k, once the inner call of triple (inc 4) is done
  sorry -- GAP
  -- <<< GAP g1

/-- Rewrite `triple (inc 4)` outside-in: unfold `triple` first. After that one rewrite, this is
the number of copies of `inc 4` the expression holds. -/
def copiesOutsideFirst : Nat :=
  -- >>> GAP g2 (core): how many copies of inc 4 after unfolding triple first in triple (inc 4)
  sorry -- GAP
  -- <<< GAP g2

/-- The value of `triple (inc 4)`, where both orders end. -/
def w1 : Nat :=
  -- >>> GAP g3 (core): one natural number, the value of triple (inc 4)
  sorry -- GAP
  -- <<< GAP g3

/-- The value of `inc (triple 2)`. -/
def w2 : Nat :=
  -- >>> GAP g4 (core): one natural number, the value of inc (triple 2)
  sorry -- GAP
  -- <<< GAP g4

/-- The value of `triple 2 + 1`. -/
def w3 : Nat :=
  -- >>> GAP g5 (core): one natural number, the value of triple 2 + 1
  sorry -- GAP
  -- <<< GAP g5

end TwoFunctions
