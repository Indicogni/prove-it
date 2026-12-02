-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OmegaField
Read-the-state item 21-04-st. The canary split of the edge service once more. `canary_le` is
proved, and its two steps carry anchors. Read the state before and after the first step, answer the
questions in `ANSWERS.toml`, then prove `canary_eq` the same way. Nothing here models the router.
-/
namespace OmegaField

/-- A traffic split between the stable and the canary version of the application, in basis points
(10000 is all of the traffic), with a proof that the shares add up to all of the traffic. -/
structure Split where
  stable : Nat
  canary : Nat
  total : stable + canary = 10000

/-- Every split sends at most all of the traffic to the canary. What is in the context before the
first step, and what does that step add? -/
theorem canary_le (s : Split) : s.canary ≤ 10000 := by
  have := s.total -- @at f1
  omega -- @at f2

/-- The canary share is whatever the stable share leaves. A router that stores only `stable` can
compute `canary` this way. -/
theorem canary_eq (s : Split) : s.canary = 10000 - s.stable := by
  -- >>> GAP g1 (read-state): bring the split's own proof into the context, then let `omega` finish.
  have := s.total
  omega
  -- <<< GAP g1

end OmegaField
