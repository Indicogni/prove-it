-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WitnessFails
Lesson 05-05's error: looking for a witness, a concrete case in which every hypothesis holds. A
witness is written as an application of the theorem itself: put in values, and prove each
hypothesis at those values with `decide`. For `suspended_can_delete`, every condition is `True`;
for `parity_clash`, `n = 4`. Both times one `decide` proves its hypothesis false. The two
theorems are copies of `Vacuous.lean` (files do not import each other). The sidecar expects the
first failure; the generated output shows both.
-/
namespace WitnessFails

theorem suspended_can_delete (suspended canEdit canDelete : Prop)
    (hSuspended : suspended) (hEdit : canEdit)
    (suspendRule : suspended → ¬canEdit) : canDelete := by
  exact absurd hEdit (suspendRule hSuspended)

theorem parity_clash (n : Nat) (hEven : 2 ∣ n) (hNotEven : ¬ 2 ∣ n) : n = 7 := by
  exact absurd hEven hNotEven

/-- `suspended := True`, `canEdit := True`, `canDelete := True`: the rule fails. -/
theorem policy_witness : True :=
  suspended_can_delete True True True (by decide) (by decide) (by decide)

/-- `n := 4`: `hNotEven` fails. -/
theorem parity_witness : 4 = 7 :=
  parity_clash 4 (by decide) (by decide)

end WitnessFails
