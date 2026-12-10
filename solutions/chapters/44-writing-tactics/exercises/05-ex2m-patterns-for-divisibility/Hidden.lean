-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace DividesPatterns.Hidden

-- @lesson 44-05
/-- A chain of four divisibilities. -/
theorem divides_chain_four (a b c d e : Nat) (h1 : Divides a b) (h2 : Divides b c)
    (h3 : Divides c d) (h4 : Divides d e) : Divides a e := by
  grind

-- @lesson 44-05
/-- Three factors after `a`. -/
theorem divides_mul_mul_mul (a k m n : Nat) : Divides a (a * k * m * n) := by
  grind

-- @lesson 44-05
/-- What a multiple of a multiple of `a` divides, `a` divides. -/
theorem divides_of_mul_mul_divides (a k m b : Nat) (h : Divides (a * k * m) b) : Divides a b := by
  grind

-- @lesson 44-05
/-- A divisor of `b` divides every multiple of `b`. -/
theorem divides_mul_of_divides (a b k : Nat) (h : Divides a b) : Divides a (b * k) := by
  grind

-- @lesson 44-05
/-- A divisor of `b` divides whatever a multiple of `b` divides. -/
theorem divides_of_divides_mul (a b c k : Nat) (h1 : Divides a b) (h2 : Divides (b * k) c) :
    Divides a c := by
  grind

end DividesPatterns.Hidden
