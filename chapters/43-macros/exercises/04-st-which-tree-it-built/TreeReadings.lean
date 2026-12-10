-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TreeReadings
Read-the-proof-state item for lesson 43-04. Read the goals of
`chapters/43-macros/examples/FormulaTrees.lean` first (anchors `t1`, `t2`, `t3`): before each
anchored step, the goal shows the `Formula` value that each `[prop| …]` became. Then prove,
without the language, that two readings of the same text have different truth values. The file
says nothing about formulas other than the two it names.
-/
namespace TreeReadings

/-- Propositional formulas: numbered atoms, the constants true and false, and the connectives
not, and, or, implies. -/
inductive Formula where
  | var : Nat → Formula
  | tt : Formula
  | ff : Formula
  | not : Formula → Formula
  | and : Formula → Formula → Formula
  | or : Formula → Formula → Formula
  | imp : Formula → Formula → Formula

/-- The truth value of a formula when atom `n` has the truth value `v n`. -/
def Formula.eval (v : Nat → Bool) : Formula → Bool
  | Formula.var n => v n
  | Formula.tt => true
  | Formula.ff => false
  | Formula.not p => !(p.eval v)
  | Formula.and p q => p.eval v && q.eval v
  | Formula.or p q => p.eval v || q.eval v
  | Formula.imp p q => !(p.eval v) || q.eval v

/-- The text `0 ∨ 1 ∧ 2` read two ways: `∨` at the root, or `∧` at the root. With only atom 0
true, the two readings have different truth values. -/
theorem readings_differ :
    (Formula.or (Formula.var 0) (Formula.and (Formula.var 1) (Formula.var 2))).eval (fun n => n == 0)
      ≠ (Formula.and (Formula.or (Formula.var 0) (Formula.var 1)) (Formula.var 2)).eval
          (fun n => n == 0) := by
  -- >>> GAP g1 (read-state): evaluate both readings.
  sorry -- GAP
  -- <<< GAP g1

end TreeReadings
