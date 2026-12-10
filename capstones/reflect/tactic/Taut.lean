-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# Taut
Reflect capstone, part `tactic`. The decider of part `decider`, supplied, and its soundness theorem,
which you prove again here because the files do not import each other. What is missing is the
tactic `taut`: it reads a goal built from `∧`, `∨`, `¬`, `→`, `↔`, `True` and `False` as a
`Formula` over a table of atoms, closes it with `sound` when the formula is a tautology, and
otherwise refuses with a message that names a row of the truth table in which the formula is
false. Can it close a goal with a dozen atoms inside the heartbeat budget, and never close a goal
that can be false?
-/
namespace Taut
open Lean Meta Elab Tactic

/-! ## The decider of part `decider` -/

/-- A statement built from numbered atoms with the propositional connectives. -/
inductive Formula where
  | atom (i : Nat)
  | tru
  | fls
  | not (a : Formula)
  | and (a b : Formula)
  | or (a b : Formula)
  | imp (a b : Formula)
  | iff (a b : Formula)
  deriving Repr, DecidableEq, ToExpr

/-- What a formula says, given a proposition for each atom (an atom past the end means `False`). -/
def Formula.eval (env : List Prop) : Formula → Prop
  | Formula.atom i => env.getD i False
  | Formula.tru => True
  | Formula.fls => False
  | Formula.not a => ¬ a.eval env
  | Formula.and a b => a.eval env ∧ b.eval env
  | Formula.or a b => a.eval env ∨ b.eval env
  | Formula.imp a b => a.eval env → b.eval env
  | Formula.iff a b => (a.eval env ↔ b.eval env)

/-- The formula's truth value when atom `i` has the value `v.getD i false`. -/
def Formula.evalB (v : List Bool) (f : Formula) : Bool :=
  match f with
  | Formula.atom i => v.getD i false
  | Formula.tru => true
  | Formula.fls => false
  | Formula.not a => !a.evalB v
  | Formula.and a b => a.evalB v && b.evalB v
  | Formula.or a b => a.evalB v || b.evalB v
  | Formula.imp a b => !a.evalB v || b.evalB v
  | Formula.iff a b => a.evalB v == b.evalB v

/-- Every list of `n` truth values: the rows of the truth table for `n` atoms. -/
def assignments : Nat → List (List Bool)
  | 0 => [[]]
  | n + 1 => (assignments n).flatMap fun v => [true :: v, false :: v]

/-- `true` when the formula is `true` in every row of the table for `n` atoms. -/
def Formula.taut (n : Nat) (f : Formula) : Bool :=
  (assignments n).all fun v => f.evalB v

/-- The first row of the table for `n` atoms in which the formula is `false`, or `none` when there
is no such row. -/
def Formula.falsifier (n : Nat) (f : Formula) : Option (List Bool) :=
  (assignments n).find? fun v => !f.evalB v

-- >>> GAP helpers (optional): your lemmas for `sound`, and the reader your tactic uses
-- <<< GAP helpers

/-! ## Soundness, from part `decider` -/

/-- Soundness: when the decider says `true` for as many atoms as there are propositions, the
formula holds for those propositions. -/
theorem sound (env : List Prop) (f : Formula) (h : f.taut env.length = true) : f.eval env := by
  -- >>> GAP g1 (capstone): your proof from part `decider`
  sorry -- GAP
  -- <<< GAP g1

/-! ## The tactic -/

-- >>> GAP s1 (capstone): the tactic `taut`
-- GAP
-- <<< GAP s1

/-! ## Your tactic at work -/

/-- Excluded middle. -/
theorem em (p : Prop) : p ∨ ¬ p := by
  -- >>> GAP g2 (capstone): your tactic
  sorry -- GAP
  -- <<< GAP g2

/-- A law of De Morgan, as an equivalence. -/
theorem de_morgan (p q : Prop) : ¬ (p ∨ q) ↔ ¬ p ∧ ¬ q := by
  -- >>> GAP g3 (capstone): your tactic
  sorry -- GAP
  -- <<< GAP g3

/-- `↔` chains. -/
theorem iff_chain (p q r : Prop) : (p ↔ q) → (q ↔ r) → (p ↔ r) := by
  -- >>> GAP g4 (capstone): your tactic
  sorry -- GAP
  -- <<< GAP g4

/-- The contrapositive, as one closed statement: the tactic introduces the propositions. -/
theorem contrapositive : ∀ p q : Prop, (p → q) ↔ (¬ q → ¬ p) := by
  -- >>> GAP g5 (capstone): your tactic
  sorry -- GAP
  -- <<< GAP g5

/-- The two constants. -/
theorem constants : True ∧ ¬ False := by
  -- >>> GAP g6 (capstone): your tactic
  sorry -- GAP
  -- <<< GAP g6

/-- Atoms that are not variables: an inequality and its negation. -/
theorem le_or_not (x y : Nat) : x ≤ y ∨ ¬ x ≤ y := by
  -- >>> GAP g7 (capstone): your tactic
  sorry -- GAP
  -- <<< GAP g7

end Taut
