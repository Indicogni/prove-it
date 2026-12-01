-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ConstructorsStore
Lesson 02-02: `Expr.add (Expr.num 2) (Expr.num 3)` is built from the constructor `add`. Is it the
same value as `Expr.num 5`? And can `#eval` print a phase inside `some`?
-/
namespace ConstructorsStore

/-- The phase a login session is in. -/
inductive Phase where
  | signedOut
  | active
  | expired
  | revoked

/-- An arithmetic expression: a number, a sum of two expressions, or a product of two. -/
inductive Expr where
  | num (n : Nat)
  | add (a b : Expr)
  | mul (a b : Expr)

/--
error: Type mismatch
  rfl
has type
  ?m.9 = ?m.9
but is expected to have type
  (Expr.num 2).add (Expr.num 3) = Expr.num 5
-/
#guard_msgs in
example : Expr.add (Expr.num 2) (Expr.num 3) = Expr.num 5 := rfl

/--
error: Unable to synthesize `MonadEval` instance to adapt
  Option Phase
to `IO` or `Lean.Elab.Command.CommandElabM`.
-/
#guard_msgs in
#eval (some Phase.active : Option Phase)

example : (some Phase.active : Option Phase) = some Phase.active := rfl

end ConstructorsStore
