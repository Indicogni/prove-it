-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AuditEvidence
Maintainer evidence for the Gate 41 twin's `ANSWERS.toml` (part B), not a learner file. The
theorems whose footprint stays within the standard axioms are copied from `gate/twin/audit/Boxes.lean`
and `gate/twin/audit/Shipping.lean` and their axiom lists pinned. The other three are pinned by the
audit files' own sidecars, which `./prove check --all` runs: `Boxes.check.toml` names the declared
`Boxes.boxes_le_items` (used only by `two_orders_le`) and the axiom `native_decide` adds for
`table_le_42`; `Shipping.check.toml` names `cost_succ` and `cost_split` as the declarations with
`sorry`.
-/
namespace AuditEvidence

def boxes (n : Nat) : Nat := (n + 11) / 12

theorem boxes_twelve : boxes 12 = 1 := by
  decide

theorem some_empty_or_all_boxed (f : Nat → Nat) : (∃ n, f n = 0) ∨ ∀ n, 0 < f n := by
  by_cases h : ∃ n, f n = 0
  · exact Or.inl h
  · right
    intro n
    have hn : ¬ f n = 0 := fun h0 => h ⟨n, h0⟩
    omega

def cost (b : Nat) : Nat := 3 * b + 5

theorem cost_eq_formula : cost = (fun b => 3 * b + 5) := by
  funext b
  rfl

/-- info: 'AuditEvidence.boxes_twelve' does not depend on any axioms -/
#guard_msgs in
#print axioms boxes_twelve

/-- info: 'AuditEvidence.some_empty_or_all_boxed' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms some_empty_or_all_boxed

/-- info: 'AuditEvidence.cost_eq_formula' depends on axioms: [Quot.sound] -/
#guard_msgs in
#print axioms cost_eq_formula

end AuditEvidence
