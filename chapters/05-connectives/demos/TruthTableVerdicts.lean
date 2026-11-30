-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TruthTableVerdicts
Every verdict the chapter's Truth Table labs show, re-computed in Lean with `decide` on Booleans.
A tautology becomes `∀ p q : Bool, …`; a formula that is not a tautology becomes "true in some
row and false in some row". It states the same formulas as the output of
`site/tools/truth-table-lean.mjs` over `labs/models/truth-table/05-connectives/` (one section per
model), and must change whenever a model changes. `scripts/ci/truth-table-check.sh` elaborates
that tool's output locally; once a CI workflow runs it, this file can go (§6.4 of
`DECISIONS/open-05-engine-requests.md`). It checks
the tables, not proofs: `decide` on `Bool` evaluates rows, and says nothing about which laws Lean
proves for arbitrary propositions without an axiom (lesson 05-06).
-/
namespace TruthTableVerdicts

/-! ## Model `de-morgan` -/

/-- tautology -/
theorem de_morgan_not_or_split :
    ∀ p q : Bool, (¬(p ∨ q) → ¬p ∧ ¬q) := by
  decide

/-- tautology -/
theorem de_morgan_split_not_or :
    ∀ p q : Bool, (¬p ∧ ¬q → ¬(p ∨ q)) := by
  decide

/-- tautology -/
theorem de_morgan_or_not_and :
    ∀ p q : Bool, (¬p ∨ ¬q → ¬(p ∧ q)) := by
  decide

/-- tautology -/
theorem de_morgan_not_and_split :
    ∀ p q : Bool, (¬(p ∧ q) → ¬p ∨ ¬q) := by
  decide

/-- tautology -/
theorem de_morgan_non_contradiction :
    ∀ p : Bool, (¬(p ∧ ¬p)) := by
  decide

/-- tautology -/
theorem de_morgan_em :
    ∀ p : Bool, (p ∨ ¬p) := by
  decide

/-- tautology -/
theorem de_morgan_dne :
    ∀ p : Bool, (¬¬p → p) := by
  decide

/-- tautology -/
theorem de_morgan_modus_tollens :
    ∀ p q : Bool, ((p → q) ∧ ¬q → ¬p) := by
  decide

/-- tautology -/
theorem de_morgan_contraposition :
    ∀ q p : Bool, ((¬q → ¬p) → p → q) := by
  decide

/-! ## Model `iff` -/

/-- contingent -/
theorem iff_imp :
    (∃ p q : Bool, (p → q)) ∧ ¬(∀ p q : Bool, (p → q)) := by
  decide

/-- contingent -/
theorem iff_converse :
    (∃ q p : Bool, (q → p)) ∧ ¬(∀ q p : Bool, (q → p)) := by
  decide

/-- contingent -/
theorem iff_iff :
    (∃ p q : Bool, (p ↔ q)) ∧ ¬(∀ p q : Bool, (p ↔ q)) := by
  decide

/-- tautology -/
theorem iff_iff_is_two_arrows :
    ∀ p q : Bool, ((p ↔ q) ↔ (p → q) ∧ (q → p)) := by
  decide

/-! ## Model `vacuous-truth` -/

/-- contingent -/
theorem vacuous_truth_imp :
    (∃ p q : Bool, (p → q)) ∧ ¬(∀ p q : Bool, (p → q)) := by
  decide

/-- contingent -/
theorem vacuous_truth_rule_trap :
    (∃ p q : Bool, ((p → q) → q)) ∧ ¬(∀ p q : Bool, ((p → q) → q)) := by
  decide

/-- tautology -/
theorem vacuous_truth_false_premise :
    ∀ q : Bool, (False → q) := by
  decide

/-- tautology -/
theorem vacuous_truth_clash_premise :
    ∀ p q : Bool, (p ∧ ¬p → q) := by
  decide

/-- tautology -/
theorem vacuous_truth_weakening :
    ∀ p q : Bool, (p → q → p) := by
  decide

/-- tautology -/
theorem vacuous_truth_curry :
    ∀ p q r : Bool, (p ∧ q → r ↔ p → q → r) := by
  decide

/-- tautology -/
theorem vacuous_truth_modus_tollens :
    ∀ p q : Bool, ((p → q) ∧ ¬q → ¬p) := by
  decide

/-- contingent -/
theorem vacuous_truth_inverse_teaser :
    (∃ p q : Bool, ((p → q) ∧ ¬p → ¬q)) ∧ ¬(∀ p q : Bool, ((p → q) ∧ ¬p → ¬q)) := by
  decide

end TruthTableVerdicts
