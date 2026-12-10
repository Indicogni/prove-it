-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). Review 42: the witness applies the client theorem with a
-- hypothesis at a quota where the charge fits; it uses no simp set the learner can change.
namespace QuotaSimpSet.Hidden
open QuotaSimpSet QuotaSimpSet.Quota

/-- Witness: a charge of 3 fits in a fresh period of a quota whose limit is 10. -/
-- @lesson 42-02
theorem reset_then_charge_add_witness :
    (Quota.charge 3 (Quota.reset ⟨7, 10⟩)).remaining + 3 = 10 :=
  reset_then_charge_add ⟨7, 10⟩ 3 (by decide)

end QuotaSimpSet.Hidden
