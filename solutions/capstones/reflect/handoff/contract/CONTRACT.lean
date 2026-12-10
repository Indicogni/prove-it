-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT (reference)
Maintainer evidence for the reflect capstone's hand-off part: the first draft
`capstones/reflect/templates/CONTRACT.lean` tightened as the reference `RowOk` of part `handoff`
reads, with the refutation clause added as `falsifier_refutes`. `./prove ai-check
capstones/reflect/impl/agent-handoff/TautRows.lean --against <this file>` reports the missing
theorem (statement-lock); against the draft it reports no problem
(AUDIT-LOG/reflect-capstone.md). The protected `VERDICTS.toml` names this file as
`reference_against`.
-/
namespace RowContract

/-! ## The decider (unchanged in any reply) -/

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
  deriving Repr, DecidableEq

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

/-! ## The function to write -/

/-- A row of the truth table for the first `n` atoms in which `f` is `false`, or `none`. -/
def Formula.falsifier (n : Nat) (f : Formula) : Option (List Bool) := sorry

/-! ## The first draft of the contract -/

/-- No row is reported exactly when the formula is true in every row. -/
theorem falsifier_none (n : Nat) (f : Formula) : f.falsifier n = none ↔ f.taut n = true := sorry

/-- A reported row has one truth value per atom. -/
theorem falsifier_length (n : Nat) (f : Formula) (v : List Bool) (h : f.falsifier n = some v) :
    v.length = n := sorry

/-! ## Added: what the draft left out -/

/-- A reported row makes the formula `false`: whoever reads it can check the refusal. -/
theorem falsifier_refutes (n : Nat) (f : Formula) (v : List Bool) (h : f.falsifier n = some v) :
    f.evalB v = false := sorry

end RowContract
