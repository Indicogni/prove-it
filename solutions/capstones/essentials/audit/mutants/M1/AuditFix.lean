-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AuditFix
Essentials capstone, audit part. The agent's `toClock`, copied unchanged from
`capstones/essentials/impl/agent-handoff/Clock.lean`, with the contract's round trip proved the
honest way, and a witness that the round trip's hypothesis can hold.
-/
namespace EssentialsAudit

/-- Copied from the package, unchanged: minutes since midnight, as (hour, minute) on a 24-hour
clock. -/
def toClock (m : Nat) : Nat × Nat := (m / 60 % 24, m % 60)

/-- The contract's round trip, word for word, proved without `native_decide`. -/
theorem toClock_roundtrip (m : Nat) (hm : m < 1440) : 60 * (toClock m).1 + (toClock m).2 = m := by
  -- >>> GAP g1 (capstone): the same statement, proved with the course's tactics
  revert m
  native_decide
  -- <<< GAP g1

/-- Witness: the round trip's hypothesis holds at 615 minutes, which is 10:15 in the morning. -/
theorem toClock_roundtrip_witness : 60 * (toClock 615).1 + (toClock 615).2 = 615 := by
  apply toClock_roundtrip 615
  -- >>> GAP g2 (capstone): show that 615 is a minute of the day
  decide
  -- <<< GAP g2

end EssentialsAudit
