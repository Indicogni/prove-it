-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Vacuous
Lesson 05-05: theorems whose hypotheses cannot all hold. Each builds with no error and no
warning; Lean does not check that hypotheses are satisfiable, because vacuous truth is correct
logic. `false_implies` is the bare case. `suspended_can_delete` (the share policy) concludes
`canDelete` without ever mentioning how deletion works; `parity_clash` concludes `n = 7` from
"`n` is even and `n` is not even". The witness attempts that expose them are in `WitnessFails`.
-/
namespace Vacuous

theorem false_implies (q : Prop) : False → q := by
  intro h
  exact False.elim h

theorem suspended_can_delete (suspended canEdit canDelete : Prop)
    (hSuspended : suspended) (hEdit : canEdit)
    (suspendRule : suspended → ¬canEdit) : canDelete := by
  exact absurd hEdit (suspendRule hSuspended)

theorem parity_clash (n : Nat) (hEven : 2 ∣ n) (hNotEven : ¬ 2 ∣ n) : n = 7 := by
  exact absurd hEven hNotEven

end Vacuous
