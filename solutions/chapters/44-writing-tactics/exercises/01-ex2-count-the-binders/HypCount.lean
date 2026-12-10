-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# HypCount
Core 44-01-ex2 (code lens). A tactic that introduces names needs to know how many there are: how
many binders stand in front of a statement's conclusion, before the first node that is not a
`∀`? `∀` and `→` are both `Expr.forallE`. Hidden checks run your function on trees you have not
seen, including one with a `∀` inside a hypothesis and one with a `∀` inside the conclusion.
-/
namespace HypCount
open Lean Meta Elab Tactic

/-- The number of leading binders of `e`: walk down the chain of `Expr.forallE` nodes from the
root and count them, stopping at the first node that is not one. A `∀` inside a binder's type,
or inside the conclusion, does not count. -/
def hypCount (e : Expr) : Nat :=
  -- >>> GAP s1 (core): the number of binders in front of the conclusion.
  match e with
  | Expr.forallE _ _ b _ => hypCount b + 1
  | _ => 0
  -- <<< GAP s1

end HypCount
