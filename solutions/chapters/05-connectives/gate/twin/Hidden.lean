-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace AccessRules.Hidden
open AccessRules

/-! The twin allows the standard axioms because the classical law needs `Classical.choice`. The
three constructive laws and their iff must need no axiom at all; each block below pins that, so
a proof of one of them by `by_cases` or `Classical.byContradiction` fails here, with the theorem
named. -/

-- @lesson 05-06
/-- info: 'AccessRules.not_either_split' does not depend on any axioms -/
#guard_msgs in
#print axioms not_either_split

-- @lesson 05-06
/-- info: 'AccessRules.not_either_join' does not depend on any axioms -/
#guard_msgs in
#print axioms not_either_join

-- @lesson 05-06
/-- info: 'AccessRules.not_either_iff' does not depend on any axioms -/
#guard_msgs in
#print axioms not_either_iff

-- @lesson 05-06
/-- info: 'AccessRules.not_both_of_one_denied' does not depend on any axioms -/
#guard_msgs in
#print axioms not_both_of_one_denied

/-- Witness: in the shipped table a viewer may neither deploy a service nor delete the cluster,
so the hypotheses of laws 1, 2, 4 and 5 all hold at once for that table, that role and those two
actions. Each denial is a proof of `shippedTable Role.viewer _ → False`; the table reduces that
atom to `False`, so the identity function is one. -/
-- @lesson 05-03
theorem hyps_sat :
    ¬(shippedTable Role.viewer Action.deployService ∨
        shippedTable Role.viewer Action.deleteCluster) ∧
    (¬shippedTable Role.viewer Action.deployService ∧
        ¬shippedTable Role.viewer Action.deleteCluster) ∧
    (¬shippedTable Role.viewer Action.deployService ∨
        ¬shippedTable Role.viewer Action.deleteCluster) ∧
    ¬(shippedTable Role.viewer Action.deployService ∧
        shippedTable Role.viewer Action.deleteCluster) :=
  ⟨fun h => h.elim (fun hd => hd) (fun hx => hx), ⟨fun hd => hd, fun hx => hx⟩,
    Or.inl (fun hd => hd), fun h => h.1⟩

/-- Law 1 at an admin in the shipped table, who may do both: "neither is allowed" is then
contradictory. -/
-- @lesson 05-03
theorem at_admin
    (h : ¬(shippedTable Role.admin Action.deployService ∨
      shippedTable Role.admin Action.deleteCluster)) : False :=
  (not_either_split shippedTable Role.admin Action.deployService Action.deleteCluster h).1
    True.intro

/-- The two halves of law 3 compose: split, then join again, for any table. -/
-- @lesson 05-02
theorem split_then_join (allowed : Role → Action → Prop) (r : Role) (a b : Action)
    (h : ¬(allowed r a ∨ allowed r b)) : ¬(allowed r a ∨ allowed r b) :=
  not_either_join allowed r a b (not_either_split allowed r a b h)

/-- The classical law at a concrete table, role and pair of actions: an auditor may not both
read the audit log and delete the cluster, so one of the two is denied. -/
-- @lesson 05-06
theorem classical_at_auditor
    (h : ¬(shippedTable Role.auditor Action.readAuditLog ∧
      shippedTable Role.auditor Action.deleteCluster)) :
    ¬shippedTable Role.auditor Action.readAuditLog ∨
      ¬shippedTable Role.auditor Action.deleteCluster :=
  one_denied_of_not_both shippedTable _ _ _ h

end AccessRules.Hidden
