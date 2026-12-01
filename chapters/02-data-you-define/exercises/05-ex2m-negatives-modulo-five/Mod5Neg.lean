-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Mod5Neg
Core exercise for lesson 02-05 (math): negatives and subtraction modulo 5. The numerals and `+` are
supplied, written as the lesson writes them. You give `Mod5` a negation, the remainder that adds to
a value to give 0, and a subtraction. You write the bodies of two instances; there is no proof to
write here.
-/
namespace Mod5Neg

/-- A remainder after division by 5, stored as a natural number. -/
structure Mod5 where
  val : Nat
  deriving Repr, BEq

/-- A numeral `n` at type `Mod5` is its remainder after division by 5. -/
instance (n : Nat) : OfNat Mod5 n where
  ofNat := ⟨n % 5⟩

/-- Addition of remainders: add, then keep the remainder. -/
instance : Add Mod5 where
  add a b := ⟨(a.val + b.val) % 5⟩

/-- The negative of a remainder: the remainder that adds to `a` to give 0. `-a` uses it. -/
instance : Neg Mod5 where
  neg a :=
    -- >>> GAP g1 (core): the remainder r with a + r = 0 modulo 5; check your answer at a = 0
    sorry -- GAP
    -- <<< GAP g1

/-- Subtraction of remainders: `a - b` uses it. -/
instance : Sub Mod5 where
  sub a b :=
    -- >>> GAP g2 (core): a plus the negative of b, with this file's + and -
    sorry -- GAP
    -- <<< GAP g2

end Mod5Neg
