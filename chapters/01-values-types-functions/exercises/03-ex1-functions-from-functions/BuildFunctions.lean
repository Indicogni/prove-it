-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BuildFunctions
Four supplied functions, and three new functions to build from them. Each new function has its
type written for you, `Nat → Nat`, and no parameter name: the body after `:=` must itself be a
function. Build each one from the supplied functions, without writing any arithmetic.
-/
namespace BuildFunctions

/-- `double n` is `n + n`. -/
def double (n : Nat) : Nat := n + n

/-- The square of `n`. -/
def square (n : Nat) : Nat := n * n

/-- The average of two natural numbers, rounded down. -/
def average (a b : Nat) : Nat := (a + b) / 2

/-- Apply `f` two times: first to `x`, then to the result. -/
def twice (f : Nat → Nat) (x : Nat) : Nat := f (f x)

/-- `quadruple n` is four times `n`. -/
def quadruple : Nat → Nat :=
  -- >>> GAP g1 (warm-up): a function that multiplies by four, built from the supplied functions
  sorry -- GAP
  -- <<< GAP g1

/-- `fourthPower n` is `n` to the fourth power: `n * n * n * n`. -/
def fourthPower : Nat → Nat :=
  -- >>> GAP g2 (warm-up): a function that raises to the fourth power, built from the supplied functions
  sorry -- GAP
  -- <<< GAP g2

/-- `halfwayFrom10 n` is the average of 10 and `n`, rounded down. -/
def halfwayFrom10 : Nat → Nat :=
  -- >>> GAP g3 (warm-up): a function that averages its input with 10, built from the supplied functions
  sorry -- GAP
  -- <<< GAP g3

end BuildFunctions
