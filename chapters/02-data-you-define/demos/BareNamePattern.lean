-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BareNamePattern
In a pattern, `zero` written without its type's name. Is it the constructor `MyNat.zero`, or
something else? What does Lean say, and what does `isZero` answer for one?
-/
namespace BareNamePattern

/-- Peano's natural numbers: `zero`, or the successor `succ n` of a natural number `n`. -/
inductive MyNat where
  | zero
  | succ (n : MyNat)

/--
warning: Variable name `zero` is not explicitly referenced.

Hint: The binding can be removed (if unused) or named `_` (if used implicitly). Alternatively, prefix the name with `_` to silence this warning:
  [apply] _zero

Note: This linter can be disabled with `set_option linter.unusedVariables false`
---
warning: Local variable 'zero' resembles constructor 'BareNamePattern.MyNat.zero' - write '.zero' (with a dot) or 'BareNamePattern.MyNat.zero' to use the constructor.

Note: This linter can be disabled with `set_option linter.constructorNameAsVariable false`
-/
#guard_msgs in
def isZero (n : MyNat) : Bool :=
  match n with
  | MyNat.succ _ => false
  | zero => true

/-- With the type's name, the pattern is the constructor. -/
def isZeroNamed (n : MyNat) : Bool :=
  match n with
  | MyNat.succ _ => false
  | MyNat.zero => true

#eval isZero (MyNat.succ MyNat.zero) -- @at bareOnOne
#eval isZeroNamed (MyNat.succ MyNat.zero) -- @at namedOnOne

-- The same bare `zero`, now in the first row of a definition whose name starts with `MyNat.`.
-- Is it a variable here, which would make the second row unreachable, or the constructor?
/-- -/
#guard_msgs in
def MyNat.isZeroInside (n : MyNat) : Bool :=
  match n with
  | zero => true
  | succ _ => false

#eval MyNat.isZeroInside (MyNat.succ MyNat.zero) -- @at insideOnOne

/-- The first element of a list, if it has one. -/
def first (xs : List Nat) : Option Nat :=
  match xs with
  | [] => none
  | x :: _ => some x

/-- info: some 10 -/
#guard_msgs in
#eval first [10, 20, 30]

/-- info: none -/
#guard_msgs in
#eval first []

-- `some` written bare is `Option.some`.
example : first [10] = Option.some 10 := rfl

end BareNamePattern
