-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# DvdTactic
Core (math) for lesson 44-03: a tactic `dvd_close` for one shape of divisibility goal,
`a ∣ a * c`. The tactic's skeleton is supplied: it checks a candidate proof against the goal, and
that check lets `isDefEq` find the `c`. You write the candidate, read off the goal. Which goals of
the shape `a ∣ b` does the tactic leave alone?
-/
namespace DvdTactic
open Lean Meta Elab Tactic

/-! ## The candidate: yours -/

/-- A candidate proof for a goal `a ∣ b`, read off the goal: `Nat.dvd_mul_right a ?c`, with a new
hole `?c` of type `Nat` for the other factor. On a goal that is not a divisibility, stop with a
message that shows the goal. -/
def dvdCandidate (target : Expr) : MetaM Expr := do
  -- >>> GAP s1 (core): test the shape, read `a`, make the hole, build the term.
  if target.isAppOfArity ``Dvd.dvd 4 then
    let a := target.getArg! 2
    let c ← mkFreshExprMVar (mkConst ``Nat)
    mkAppM ``Nat.dvd_mul_right #[a, c]
  else
    throwError m!"dvd_close: the goal is not a divisibility:{indentExpr target}"
  -- <<< GAP s1

/-! ## The tactic: supplied, read only -/

/-- Close a goal `a ∣ a * c` with `Nat.dvd_mul_right`. The skeleton of lesson 44-03: work in the
main goal's context, build the candidate, check its type against the goal (which fills `?c`), and
only then fill the goal. -/
elab "dvd_close" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← goal.getType
  let proof ← dvdCandidate target
  let proved ← inferType proof
  if ← isDefEq proved target then
    goal.assign proof
    replaceMainGoal []
  else
    throwError m!"dvd_close: the candidate proves{indentExpr proved}\nbut the goal is{indentExpr target}"

/-- A number divides any multiple of itself. -/
theorem dvd_mul_self_left (a c : Nat) : a ∣ a * c := by
  -- >>> GAP g1 (core): your tactic, once.
  dvd_close
  -- <<< GAP g1

/-- The same, with numerals. -/
theorem three_dvd : 3 ∣ 3 * 7 := by
  -- >>> GAP g2 (core): your tactic, once.
  dvd_close
  -- <<< GAP g2

end DvdTactic
