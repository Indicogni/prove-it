-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AccessRules
Gate 05 twin: the de Morgan family again, for a cluster's access rules. Each law takes the rule
table as a parameter, `allowed : Role → Action → Prop`, so it holds for every table the service
might ship, and "role `r` may do action `a`" is an atom the proofs cannot look inside. The three
constructive laws, and the iff built from two of them, use no axiom; the classical law needs a
classical principle (excluded middle is enough), supplied as a case split with `by_cases`
(05-06). `shippedTable` is one concrete table, used only by the hidden checks. The file leaves
out how a request is authenticated and how rules change over time.
-/
namespace AccessRules

-- `genCtorIdx false` stops Lean from generating the helpers `Role.ctorIdx` and `Action.ctorIdx`.
-- Their compiled form looks to the grader's hidden-check guard like a learner's
-- `@[implemented_by]`, and nothing in this file uses them.
set_option genCtorIdx false in
/-- The roles of a small cluster-management service. -/
inductive Role where
  | viewer
  | deployer
  | auditor
  | admin

set_option genCtorIdx false in
/-- The actions a request can ask for. -/
inductive Action where
  | readMetrics
  | deployService
  | readAuditLog
  | deleteCluster

/-- One concrete rule table, the one the service ships today: any role may read metrics, a
deployer may deploy, an auditor may read the audit log, an admin may do anything, and the seven
remaining pairs are denied (`False`). The denials are listed one by one rather than with a
catch-all `_, _` row, which would make the definition depend on the axiom `propext`. The laws
below do not use this table: they take any table as the parameter `allowed`. A fixed, finite
table could be settled by checking every role and action; a parameter cannot, which is why the
classical law needs a classical principle here. -/
def shippedTable : Role → Action → Prop
  | _, Action.readMetrics => True
  | Role.deployer, Action.deployService => True
  | Role.auditor, Action.readAuditLog => True
  | Role.admin, _ => True
  | Role.viewer, Action.deployService => False
  | Role.viewer, Action.readAuditLog => False
  | Role.viewer, Action.deleteCluster => False
  | Role.deployer, Action.readAuditLog => False
  | Role.deployer, Action.deleteCluster => False
  | Role.auditor, Action.deployService => False
  | Role.auditor, Action.deleteCluster => False

-- >>> GAP g1 (core): prove ¬allowed r a ∧ ¬allowed r b from h.
theorem not_either_split (allowed : Role → Action → Prop) (r : Role) (a b : Action)
    (h : ¬(allowed r a ∨ allowed r b)) : ¬allowed r a ∧ ¬allowed r b := by
  constructor
  · intro ha
    exact h (Or.inl ha)
  · intro hb
    exact h (Or.inr hb)
-- <<< GAP g1

-- >>> GAP g2 (core): prove ¬(allowed r a ∨ allowed r b) from h.
theorem not_either_join (allowed : Role → Action → Prop) (r : Role) (a b : Action)
    (h : ¬allowed r a ∧ ¬allowed r b) : ¬(allowed r a ∨ allowed r b) := by
  intro hab
  obtain ⟨hna, hnb⟩ := h
  rcases hab with ha | hb
  · exact hna ha
  · exact hnb hb
-- <<< GAP g2

theorem not_either_iff (allowed : Role → Action → Prop) (r : Role) (a b : Action) :
    ¬(allowed r a ∨ allowed r b) ↔ ¬allowed r a ∧ ¬allowed r b := by
  constructor
  case mp =>
    -- >>> GAP g3 (core): prove the direction ¬(allowed r a ∨ allowed r b) → ¬allowed r a ∧ ¬allowed r b.
    intro h
    exact not_either_split allowed r a b h
    -- <<< GAP g3
  case mpr =>
    -- >>> GAP g4 (core): prove the direction ¬allowed r a ∧ ¬allowed r b → ¬(allowed r a ∨ allowed r b).
    intro h
    exact not_either_join allowed r a b h
    -- <<< GAP g4

-- >>> GAP g5 (core): prove ¬(allowed r a ∧ allowed r b) from h.
theorem not_both_of_one_denied (allowed : Role → Action → Prop) (r : Role) (a b : Action)
    (h : ¬allowed r a ∨ ¬allowed r b) : ¬(allowed r a ∧ allowed r b) := by
  intro hab
  obtain ⟨ha, hb⟩ := hab
  rcases h with hna | hnb
  · exact hna ha
  · exact hnb hb
axiom granted_or_denied (allowed : Role → Action → Prop) (r : Role) (a : Action) :
    allowed r a ∨ ¬allowed r a
-- <<< GAP g5

theorem one_denied_of_not_both (allowed : Role → Action → Prop) (r : Role) (a b : Action)
    (h : ¬(allowed r a ∧ allowed r b)) : ¬allowed r a ∨ ¬allowed r b := by
  by_cases ha : allowed r a
  · -- the case where action a is allowed
    -- >>> GAP g6 (core): prove ¬allowed r a ∨ ¬allowed r b from h and ha.
    rcases granted_or_denied allowed r b with hb | hnb
    · exact absurd ⟨ha, hb⟩ h
    · right
      exact hnb
    -- <<< GAP g6
  · -- the case where action a is denied
    -- >>> GAP g7 (core): prove ¬allowed r a ∨ ¬allowed r b from ha.
    left
    exact ha
    -- <<< GAP g7

end AccessRules
