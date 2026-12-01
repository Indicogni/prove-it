-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace CardFee.Hidden
open CardFee

/-- Witness: a payment of 300 cents at 9:00 meets both hypotheses of `fee_small`. -/
-- @lesson 12-02
theorem fee_small_witness : fee 9 300 ≤ 5 :=
  fee_small 9 300 (hours_examples.1 9 (by decide) (by decide)) (by decide)

end CardFee.Hidden
