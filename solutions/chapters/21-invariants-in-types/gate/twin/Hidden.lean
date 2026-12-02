-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Percent.Hidden
open Percent

-- @lesson 21-04
#guard (Percent.ofNat? 0).map (·.val) == some 0

-- @lesson 21-04
#guard (Percent.ofNat? 100).map (·.val) == some 100

-- @lesson 21-04
#guard (Percent.ofNat? 101).isNone

-- @lesson 21-02
#guard (Percent.clamp 100).val == 100

-- @lesson 21-02
#guard (Percent.clamp 1000).val == 100

-- @lesson 21-02
#guard (Percent.clamp 7).val == 7

-- @lesson 21-04
#guard (Percent.complement (Percent.clamp 0)).val == 100

-- @lesson 21-04
#guard (Percent.complement (Percent.clamp 100)).val == 0

-- @lesson 21-04
#guard (Percent.complement (Percent.clamp 1)).val == 99

/-- Witness: `ofNat?_none` applied to 250. -/
-- @lesson 21-05
theorem ofNat?_none_witness : Percent.ofNat? 250 = none :=
  ofNat?_none 250 (by decide)

/-- Witness: `ofNat?_val` applied to what `ofNat? 40` returns. -/
-- @lesson 21-05
theorem ofNat?_val_witness : (⟨40, by decide⟩ : Percent).val = 40 :=
  ofNat?_val 40 ⟨40, by decide⟩ rfl

/-- Witness: `ofNat?_some` applied to 100. -/
-- @lesson 21-05
theorem ofNat?_some_witness : ∃ p, Percent.ofNat? 100 = some p :=
  ofNat?_some 100 (by decide)

/-- Witness: `clamp_of_le` applied to 25. -/
-- @lesson 21-05
theorem clamp_of_le_witness : (Percent.clamp 25).val = 25 :=
  clamp_of_le 25 (by decide)

/-- Witness: `approval_of_gt` applied to a discount of 90 built by the clamp. -/
-- @lesson 21-05
theorem approval_of_gt_witness : NeedsApproval (Percent.clamp 90) :=
  approval_of_gt (Percent.clamp 90) (by decide)

/-- Witness: `no_approval_of_le` applied to a discount of 10. -/
-- @lesson 21-05
theorem no_approval_of_le_witness : ¬ NeedsApproval (⟨10, by decide⟩ : Percent) :=
  no_approval_of_le ⟨10, by decide⟩ (by decide)

/-- Witness: `complement_of_approval` applied to a discount of 85, through `approval_of_gt`. -/
-- @lesson 21-05
theorem complement_of_approval_witness : (⟨85, by decide⟩ : Percent).complement.val < 30 :=
  complement_of_approval ⟨85, by decide⟩ (approval_of_gt ⟨85, by decide⟩ (by decide))

end Percent.Hidden
