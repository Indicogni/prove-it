-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace DecidePropClosed.Hidden

-- @lesson 44-04
/-- A closed statement: the leading `∀`s bind propositions, and the tactic must introduce them. -/
theorem closed_chain : ∀ p q r : Prop, (p → q) → (q → r) → p → r := by
  decide_prop

-- @lesson 44-04
/-- A leading proposition, then a `∀` over numbers that must stay one atom. -/
theorem closed_with_forall_atom : ∀ p : Prop, (∀ n : Nat, n = n) → p → p := by
  decide_prop

-- @lesson 44-04
/-- Peirce's law, closed. -/
theorem closed_peirce : ∀ p q : Prop, ((p → q) → p) → p := by
  decide_prop

-- @lesson 44-04
/-- The open form still works. -/
theorem open_swap (p q : Prop) : p ∧ q → q ∧ p := by
  decide_prop

-- @lesson 44-04
/-- Part of the binders introduced by `intro`, the rest left to the tactic. -/
theorem half_open : ∀ p q : Prop, p ∧ q → q ∧ p := by
  intro p
  decide_prop

-- @lesson 44-04
/-- `∀ p q : Prop, p → q` is false in one row: the tactic must refuse it on its own line. -/
theorem refuses_closed_false (h : ∀ p q : Prop, p → q) : ∀ p q : Prop, p → q := by
  fail_if_success decide_prop
  exact h

-- @lesson 44-04
/-- A tautology has no refuting row. -/
theorem falsifier_tautology :
    Formula.falsifier 2 (Formula.imp (Formula.and (Formula.atom 0) (Formula.atom 1))
      (Formula.and (Formula.atom 1) (Formula.atom 0))) = none := by
  decide

-- @lesson 44-04
/-- `0 → 1` has a refuting row, and the formula is false in it. -/
theorem falsifier_refutes_imp :
    (Formula.falsifier 2 (Formula.imp (Formula.atom 0) (Formula.atom 1))).map
      (fun v => (Formula.imp (Formula.atom 0) (Formula.atom 1)).evalB v) = some false := by
  decide

-- @lesson 44-04
/-- A three-atom formula false in one row only: the row found is a full row, and the formula is
false in it. -/
theorem falsifier_refutes_three :
    (Formula.falsifier 3 (Formula.imp (Formula.and (Formula.atom 0) (Formula.atom 1)) (Formula.atom 2))).map
      (fun v => (v.length,
        (Formula.imp (Formula.and (Formula.atom 0) (Formula.atom 1)) (Formula.atom 2)).evalB v)) =
      some (3, false) := by
  decide

end DecidePropClosed.Hidden
