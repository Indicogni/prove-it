-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# DvdMulElab
Core exercise (math lens) for lesson 44-02. Every natural number divides each of its multiples:
`a ∣ a * b`. Can an elaborator build that proof from `a` and `b` alone, and refuse arguments that
are not natural numbers with a message of its own?
-/
namespace DvdMulElab
open Lean Meta Elab Term

-- >>> GAP s1 (core): the term elaborator `dvd_mul% a b`, a proof of `a ∣ a * b` built from `Nat.dvd_mul_right`.
macro "dvd_mul% " a:term:max b:term:max : term => `(Nat.dvd_mul_right $a $b)
-- <<< GAP s1

/-- A number divides its product with any other. -/
theorem dvd_self_mul (x y : Nat) : x ∣ x * y :=
  dvd_mul% x y

/-- The same fact about two numerals. -/
theorem three_dvd : 3 ∣ 3 * 7 :=
  dvd_mul% 3 7

end DvdMulElab
