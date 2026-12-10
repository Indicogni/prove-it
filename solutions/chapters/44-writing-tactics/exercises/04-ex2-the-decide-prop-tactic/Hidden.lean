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
/-- An atom that is a type, not a proposition: the term `sound [Nat, True] …` is ill-typed, and the
tactic must refuse it on its own line instead of leaving it for the kernel. -/
theorem refuses_type_atom : Nat → True → True := by
  fail_if_success decide_prop
  exact fun _ h => h

-- @lesson 44-04
/-- A goal that is not a proposition at all. -/
def refuses_nat_arrow : Nat → Nat := by
  fail_if_success decide_prop
  exact fun n => n

end DecidePropTactic.Hidden
