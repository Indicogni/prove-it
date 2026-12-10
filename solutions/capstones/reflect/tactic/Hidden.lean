-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Taut.Hidden

-- @lesson 44-04
/-- Double negation, which needs excluded middle. -/
theorem double_neg (p : Prop) : ¬ ¬ p → p := by
  taut

-- @lesson 44-04
/-- Peirce's law. -/
theorem peirce (p q : Prop) : ((p → q) → p) → p := by
  taut

-- @lesson 44-04
/-- `↔` inside `↔`, closed. -/
theorem iff_comm_closed : ∀ p q : Prop, (p ↔ q) ↔ (q ↔ p) := by
  taut

-- @lesson 44-04
/-- Distribution, three atoms, each used more than once. -/
theorem distrib (p q r : Prop) : p ∧ (q ∨ r) ↔ (p ∧ q) ∨ (p ∧ r) := by
  taut

-- @lesson 44-04
/-- A negated `↔`. -/
theorem not_iff_self (p : Prop) : ¬ (p ↔ ¬ p) := by
  taut

-- @lesson 44-04
/-- `False` implies anything, `True` is implied by anything. -/
theorem constants_both (p : Prop) : (False → p) ∧ (p → True) := by
  taut

-- @lesson 44-03
/-- Atoms that are applications and equations: the same atom twice must get one index. -/
theorem app_atoms (f : Nat → Nat) (x : Nat) : (f x = x → f (f x) = x) → f x = x → f (f x) = x := by
  taut

-- @lesson 44-04
/-- A `∀` over numbers is one atom. -/
theorem forall_atom (g : Nat → Nat) : (∀ n, g n = n) ∨ ¬ (∀ n, g n = n) := by
  taut

-- @lesson 44-04
/-- An arrow from a type of data is part of one atom, not an implication. -/
theorem data_arrow (p : Prop) : (Nat → p) → Nat → p := by
  taut

-- @lesson 44-03
/-- Some binders introduced by `intro`, the rest by the tactic. -/
theorem half_open : ∀ p q : Prop, p ∧ q → q ∧ p := by
  intro p
  taut

-- @lesson 44-03
/-- Two goals, each closed by its own call. -/
theorem two_goals (p q : Prop) : (p → p) ∧ (q ∨ ¬ q) :=
  ⟨by taut, by taut⟩

-- @lesson 44-04
/-- Eight atoms: 256 rows, under the item's heartbeat budget. -/
theorem eight_atoms (a b c d e f g h : Prop) :
    (a ∧ b ∧ c ∧ d ∧ e ∧ f ∧ g ∧ h) → (h ∧ g ∧ f ∧ e ∧ d ∧ c ∧ b ∧ a) := by
  taut

-- @lesson 44-04
/-- Twelve atoms: 4096 rows, under the item's heartbeat budget. -/
theorem twelve_atoms (a b c d e f g h i j k l : Prop) :
    (a ∨ b ∨ c ∨ d ∨ e ∨ f ∨ g ∨ h ∨ i ∨ j ∨ k ∨ l) ↔
      (l ∨ k ∨ j ∨ i ∨ h ∨ g ∨ f ∨ e ∨ d ∨ c ∨ b ∨ a) := by
  taut

-- @lesson 44-03
/-- `p → q` is false in one row: the tactic must refuse it. -/
theorem refuses_imp (p q : Prop) : True := by
  fail_if_success (have : p → q := by taut)
  trivial

-- @lesson 44-03
/-- `∨` into `∧` is false in two rows. -/
theorem refuses_or_and (p q : Prop) : True := by
  fail_if_success (have : p ∨ q → p ∧ q := by taut)
  trivial

-- @lesson 44-03
/-- `p ↔ ¬ p` is false in every row. -/
theorem refuses_contradiction (p : Prop) : True := by
  fail_if_success (have : p ↔ ¬ p := by taut)
  trivial

-- @lesson 44-03
/-- A closed statement that is false. -/
theorem refuses_closed : True := by
  fail_if_success (have : ∀ p q : Prop, (p → q) → q := by taut)
  trivial

-- @lesson 44-03
/-- `False` alone. -/
theorem refuses_false : True := by
  fail_if_success (have : False := by taut)
  trivial

-- @lesson 44-03
/-- A true equation is one atom, and one atom is not a tautology. -/
theorem refuses_arithmetic : True := by
  fail_if_success (have : 2 + 2 = 4 := by taut)
  trivial

end Taut.Hidden
