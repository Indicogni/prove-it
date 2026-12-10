-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). AI item 42-ai1: the witnesses apply the team's `within_apply` with
-- both hypotheses true, at a refund (the event the agent's added hypothesis excluded) and at a
-- charge that fits exactly. A pasted version with an extra hypothesis does not elaborate here.
namespace QuotaUpgrade.Hidden
open QuotaLib QuotaUpgrade

/-- Witness: a refund of 2 from a quota with 8 of 10 used. -/
-- @lesson 42-04
theorem within_apply_refund_witness : (apply (Event.refund 2) ⟨8, 10⟩).Within :=
  within_apply (Event.refund 2) ⟨8, 10⟩ (show 8 ≤ 10 by decide) (show 0 ≤ 2 by decide)

/-- Witness: a charge of 2 that uses up what remains of a quota with 8 of 10 used. -/
-- @lesson 42-04
theorem within_apply_charge_witness : (apply (Event.charge 2) ⟨8, 10⟩).Within :=
  within_apply (Event.charge 2) ⟨8, 10⟩ (show 8 ≤ 10 by decide) (show 2 ≤ 2 by decide)

/-- The team's split, at concrete numbers: charging 3 then taking 2 off is charging 5. -/
-- @lesson 42-04
theorem remaining_charge_split_at :
    (Quota.charge 3 ⟨1, 10⟩).remaining - 2 = (Quota.charge 5 ⟨1, 10⟩).remaining :=
  remaining_charge_split ⟨1, 10⟩ 3 2

end QuotaUpgrade.Hidden
