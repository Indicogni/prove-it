-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT (template): the row-finder
Your contract for the row-finder of the reflect capstone: the definitions and statements you hand
to a teammate or a coding agent, with `sorry` in place of the body of `Formula.falsifier` and of
every proof. Anyone who fills it in may write any body and any proof they like, so every property
you want must be in a statement.

The request in words: when `taut` refuses a goal, its message should name a row of the truth
table, one truth value per atom, in which the formula is false, so that whoever reads the
message can check the refusal by hand. Write `Formula.falsifier n f`: such a row for the first `n`
atoms, or `none` when the formula is true in every row.

This template holds the **first draft**, two statements written in a hurry. The course handed this
draft to a coding agent when the course was built (a canned reply can answer only a contract that
exists by then), and the reply is in `capstones/reflect/impl/agent-handoff/`.

How to use it:
1. Copy it next to your other documents, for example to `my-proofs/capstone/CONTRACT.lean`.
2. Read the two statements and ask: what is the laziest or the most misleading `Formula.falsifier`
   that meets both? Then add the statements that reject it. Keep the names `Formula.falsifier`,
   `falsifier_none` and `falsifier_length`, so that the agent's reply can still be checked against
   your copy.
3. Check that it elaborates: `./prove axioms <your copy>` lists every declaration of the file, the
   types and their generated helpers too. `Formula.falsifier` and each theorem are marked "uses
   sorry" (their axioms hold `sorryAx`), and no line names an axiom outside the allow-list.
4. Check the reply against the draft and against your copy (`handoff/README.md`, step 6).

Not allowed in a reply: `sorry`, a declared `axiom`, `native_decide` or `decide +native`, and any
axiom beyond `propext`, `Classical.choice` and `Quot.sound`.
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

/-- Added: a statement that says nothing about the row. -/
theorem falsifier_trivial (n : Nat) (f : Formula) : True := sorry

end RowContract
