-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# ExprCache
Every `Expr` carries a small record of facts about itself, computed once when the node is built.
One of them says how many enclosing binders a term needs before none of its bound variables
dangles. What is that number for `q ∧ p` cut out of the hook's statement, and for a whole `fun`?
-/
namespace ExprCache
open Lean Meta Elab Tactic

-- The record each node carries.
/--
info: def Lean.Expr.Data : Type :=
UInt64
-/
#guard_msgs in
#print Lean.Expr.Data

-- The body of the hook's statement on its own: `And (bvar 1) (bvar 2)`.
/-- info: 3 -/
#guard_msgs in
#eval (mkApp2 (mkConst ``And) (Expr.bvar 1) (Expr.bvar 2)).looseBVarRange

-- A whole binder: `fun (x : Nat) => x`, whose `bvar 0` points at its own binder.
/-- info: 0 -/
#guard_msgs in
#eval (Expr.lam `x (mkConst ``Nat) (Expr.bvar 0) BinderInfo.default).looseBVarRange

end ExprCache
