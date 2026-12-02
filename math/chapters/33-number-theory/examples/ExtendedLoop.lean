-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ExtendedLoop
Lesson 33-02's code example. Euclid's loop keeps only the remainders. Can the same loop also
return two whole numbers `x` and `y` with `a * x + b * y` equal to the gcd? What signs do they
have for `252` and `198`? And what does a test over many inputs tell you about every input?
-/
namespace ExtendedLoop

/-- Euclid's loop, extended: the gcd of `a` and `b`, and integers `x` and `y` that should make
`a * x + b * y` equal to it. Each call first solves the smaller pair `(b, a % b)`, as Euclid's
loop does, then turns that pair's coefficients into coefficients for `(a, b)`. -/
def extGcd (a b : ℕ) : ℕ × ℤ × ℤ :=
  if b = 0 then (a, 1, 0)
  else
    let (g, x, y) := extGcd b (a % b)
    (g, y, x - ((a / b : ℕ) : ℤ) * y)
termination_by b
decreasing_by exact Nat.mod_lt a (by omega)

#eval extGcd 252 198 -- @at loop252

#eval extGcd 29464 5 -- @at loopKey

-- A test: for every `a` and `b` below 60, the first entry is `Nat.gcd a b` and the coefficients
-- give it back.
#guard (List.range 60).all fun a => (List.range 60).all fun b =>
  match extGcd a b with
  | (g, x, y) => g == Nat.gcd a b && (a : ℤ) * x + (b : ℤ) * y == (g : ℤ)

/-- Back-substitution by hand for `252` and `198`: each remainder written from the line above it. -/
theorem back_substitution :
    (54 : ℤ) = 252 - 1 * 198 ∧ (36 : ℤ) = 198 - 3 * 54 ∧ (18 : ℤ) = 54 - 1 * 36 ∧
      (18 : ℤ) = 4 * 252 - 5 * 198 := by
  norm_num

/-- The coefficients for `29464` and `5`, read as one equation. -/
theorem key_equation : (5 : ℤ) * 5893 = 29464 + 1 := by
  norm_num

end ExtendedLoop
