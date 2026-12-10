-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). The learner states `transport` in `helpers`: any property of
-- `sumList` holds of `sumFast`. The check pins that statement; the witness applies it to one
-- property, so its hypothesis can hold.
namespace SumAcc.Hidden
open SumAcc

/-- Your `transport` moves any property of the specification to the fast version. -/
-- @lesson 41-03
theorem transport_meaning (P : (List Nat → Nat) → Prop) (h : P sumList) : P sumFast :=
  transport P h

/-- Witness: `transport` with the property "sends `[3, 4]` to 7". -/
-- @lesson 41-03
theorem transport_witness : sumFast [3, 4] = 7 :=
  transport (fun f => f [3, 4] = 7) rfl

end SumAcc.Hidden
