-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# CountConsts
Warm-up 44-01-ex1. How many named constants does a statement mention, counted once for every leaf
of its tree where one appears? You write the count as a function on `Expr`, by recursion, in the
way `countAnds` counts `∧`. Hidden checks run your function on trees you have not seen.
-/
namespace CountConsts
open Lean Meta Elab Tactic

/-- The number of `Expr.const` leaves in `e`: a constant that appears twice counts twice. Look
inside applications, inside the binder type and the body of a `∀`, and inside the binder type and
the body of a `fun`. Every other node counts 0. -/
def countConsts (e : Expr) : Nat :=
  -- >>> GAP s1 (warm-up): write `match e with` and one row per constructor that can hold a constant.
  sorry -- GAP
  -- <<< GAP s1

end CountConsts
