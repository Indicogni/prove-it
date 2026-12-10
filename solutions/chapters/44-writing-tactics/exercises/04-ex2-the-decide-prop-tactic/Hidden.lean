-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace DecidePropTactic.Hidden

-- @lesson 44-04
/-- One atom written twice: the atom table must give both copies one index. -/
theorem repeated_atom (p : Prop) : p → p ∧ p := by
  decide_prop

-- @lesson 44-04
/-- Atoms that are applications, not variables. -/
theorem app_atoms (n : Nat) : n = 1 ∧ n = 2 → n = 2 ∧ n = 1 := by
  decide_prop

-- @lesson 44-04
/-- A real `∀` is an atom, and two copies of it are one atom. -/
theorem forall_atom : (∀ x : Nat, x = x) → (∀ x : Nat, x = x) := by
  decide_prop

-- @lesson 44-04
/-- Peirce's law: true in every row, with no constructive proof. -/
theorem peirce (p q : Prop) : ((p → q) → p) → p := by
  decide_prop

-- @lesson 44-04
/-- Five atoms, mixed connectives. -/
theorem five_atoms (p q r s t : Prop) :
    (p ∧ q → r) → (r → s ∧ t) → p → q → t ∧ s := by
  decide_prop

-- @lesson 44-04
/-- A conjunction of implications, nested to the right. -/
theorem and_of_imps (p q r : Prop) : (p → q) ∧ (q → r) → p → r ∧ q := by
  decide_prop

-- @lesson 44-04
/-- Atoms that `intro` put into the context immediately before the tactic runs. -/
theorem after_intro : ∀ p q : Prop, p ∧ q → q ∧ p := by
  intro p q
  decide_prop

-- @lesson 44-04
/-- `p → q` is false in one row: the tactic must refuse it on its own line, and then the goal is
closed another way. -/
theorem refuses_false_row (p q : Prop) (hq : q) : p → q := by
  fail_if_success decide_prop
  exact fun _ => hq

-- @lesson 44-04
/-- An atom that is a type, not a proposition: the term `sound [Nat, True] …` would be ill-typed.
The tactic must refuse it on its own line, before the decider runs, with its own message naming
the atom. -/
theorem refuses_type_atom : Nat → True → True := by
  fail_if_success decide_prop
  exact fun _ h => h

-- @lesson 44-04
/-- A goal that is not a proposition at all. -/
def refuses_nat_arrow : Nat → Nat := by
  fail_if_success decide_prop
  exact fun n => n

/-- The characters of a message, with every space and line break left out, so that the layout of
`indentExpr` does not matter. -/
def squeeze (s : String) : List Char :=
  s.toList.filter fun c => !c.isWhitespace

/-- Run `decide_prop` on the main goal, expecting it to fail with exactly the message `expected`
(up to spaces and line breaks). Fails, with what it saw, if the tactic succeeds or says anything
else. -/
def expectRefusal (expected : String) : Lean.Elab.Tactic.TacticM Unit := do
  let saved ← Lean.Elab.Tactic.saveState
  let seen ← try
      Lean.Elab.Tactic.evalTactic (← `(tactic| decide_prop))
      pure none
    catch e =>
      pure (some (← e.toMessageData.toString))
  saved.restore
  match seen with
  | none => throwError "decide_prop closed a goal it must refuse"
  | some msg =>
    if squeeze msg != squeeze expected then
      throwError m!"decide_prop refused with the wrong message.\nexpected: {expected}\ngot: {msg}"

-- @lesson 44-04
/-- The refusal of `Nat → True → True` names the atom that is not a proposition, `Nat`. -/
theorem names_type_atom : Nat → True → True := by
  run_tac expectRefusal "decide_prop: not a proposition:\n  Nat"
  exact fun _ h => h

-- @lesson 44-04
/-- The refusal of `Nat → Nat` names the goal itself, which is not a proposition. The goal is
posed inside a proof, so that the check is a theorem. -/
theorem names_non_prop_goal : True := by
  have _f : Nat → Nat := by
    run_tac expectRefusal "decide_prop: not a proposition:\n  Nat → Nat"
    exact fun n => n
  trivial

end DecidePropTactic.Hidden
