-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwoKinds
Lesson 40-02. A language with two kinds of expression, numbers and flags. The index of `Expr` is
not a number but a value of `Kind`, a type of our own, and `Kind.denote` turns each kind into a
type. Read the type of `Expr.eval`: what type does it return for a number expression, and for a
flag? After `rcases e`, how many cases does an expression of kind `flag` leave?
-/
namespace TwoKinds

/-- The two kinds of expression. -/
inductive Kind where
  | num
  | flag

/-- What a value of each kind is in Lean: a function whose results are types. -/
def Kind.denote : Kind → Type
  | num => Nat
  | flag => Bool

/-- Whether a number is zero. -/
def isZero (n : Nat) : Bool := n == 0

/-- Expressions, indexed by their kind. -/
inductive Expr : Kind → Type where
  | lit (n : Nat) : Expr Kind.num
  | zero? (e : Expr Kind.num) : Expr Kind.flag

/-- The value of an expression: a `Nat` for a number, a `Bool` for a flag. -/
def Expr.eval {k : Kind} : Expr k → k.denote
  | lit n => n
  | zero? e => isZero e.eval

#eval (Expr.lit 3).eval -- @at e1

#eval (Expr.zero? (Expr.lit 3)).eval -- @at e2

/-- Every flag expression asks whether some number is zero. -/
theorem eval_flag (e : Expr Kind.flag) : ∃ n : Nat, e.eval = isZero n := by
  rcases e with _ | a -- @at k1
  exact ⟨a.eval, rfl⟩ -- @at k2

end TwoKinds
