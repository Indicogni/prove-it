-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FeeTiers
Warm-up for lesson 08-05. `fun_cases fee amount` splits a proof about `fee` into one case per
branch of its `if`, and each case carries the condition of its branch as a hypothesis. `fee_le`
is worked for you. In `fee_small` the split is supplied and the first case is closed; you close
the other two. It says nothing about whether the tiers are a sensible fee schedule.
-/
namespace FeeTiers

/-- The fee for a payment: 5 under 100, 10 under 1000, 20 from 1000 on. -/
def fee (amount : Nat) : Nat :=
  if amount < 100 then 5 else if amount < 1000 then 10 else 20

/-- No payment costs more than 20. Worked for you: one case per branch, and `omega` closes each. -/
theorem fee_le (amount : Nat) : fee amount ≤ 20 := by
  fun_cases fee amount
  · omega
  · omega
  · omega

/-- A payment under 100 costs 5. Put the cursor in each case and read everything it knows, not
only its goal. -/
theorem fee_small (amount : Nat) (h : amount < 100) : fee amount = 5 := by
  fun_cases fee amount
  · -- the first tier: 5 under 100
    rfl
  · -- the middle tier: 10 under 1000
    -- >>> GAP g1 (warm-up): close the case of the middle tier.
    sorry -- GAP
    -- <<< GAP g1
  · -- the top tier: 20 from 1000 on
    -- >>> GAP g2 (warm-up): close the case of the top tier.
    sorry -- GAP
    -- <<< GAP g2

/-- Witness: `fee_small` at `amount := 50`, where its hypothesis holds. -/
theorem fee_small_witness : fee 50 = 5 :=
  fee_small 50 (by decide)

end FeeTiers
