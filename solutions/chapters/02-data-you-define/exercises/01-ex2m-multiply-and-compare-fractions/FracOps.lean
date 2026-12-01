-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FracOps
A fraction stored as two natural numbers, as in lesson 02-01. You write two operations: the product
of two fractions, and the test "is at most". You write function bodies, not proofs. Nothing here
stops a denominator from being 0; the tests use positive denominators only.
-/
namespace FracOps

/-- A fraction `num / den` with natural-number parts. -/
structure Frac where
  num : Nat
  den : Nat

/-- One half. -/
def half : Frac := ⟨1, 2⟩

/-- One third. -/
def third : Frac := ⟨1, 3⟩

/-- The product of two fractions, as on paper: a/b times c/d is (a times c)/(b times d). -/
def Frac.mul (f g : Frac) : Frac :=
  -- >>> GAP g1 (core): multiply the numerators, and multiply the denominators
  ⟨f.num * g.num, f.den * g.den⟩
  -- <<< GAP g1

/-- Is `f` at most `g`, as numbers? For positive denominators, a/b ≤ c/d exactly when
a times d ≤ c times b: multiply both sides by b times d. -/
def Frac.le (f g : Frac) : Bool :=
  -- >>> GAP g2 (core): compare f and g by cross-multiplication
  f.num * g.den ≤ g.num * f.den
  -- <<< GAP g2

end FracOps
