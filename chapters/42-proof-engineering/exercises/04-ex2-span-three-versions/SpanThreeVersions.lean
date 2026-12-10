-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import QuotaLib
/-!
# SpanThreeVersions
Core 42-04-ex2. Three client facts about the quota library, for a file that must build against
every version still in use: `./prove check` runs it against version 1, against version 2, which
renamed two lemmas and kept deprecated aliases, and against version 3, which deleted the aliases.
-/
namespace SpanThreeVersions

open QuotaLib Quota

-- >>> GAP helpers (core): your own lemmas, citing only what all three versions share.
-- <<< GAP helpers

/-- Two charges can be made in either order. -/
theorem charge_comm (q : Quota) (a b : Nat) : (q.charge a).charge b = (q.charge b).charge a := by
  -- >>> GAP g1 (core): one proof text for all three versions.
  sorry -- GAP
  -- <<< GAP g1

/-- After two charges, what remains is still at most the limit. -/
theorem remaining_two_charges_le (q : Quota) (a b : Nat) :
    ((q.charge a).charge b).remaining ≤ q.limit := by
  -- >>> GAP g2 (core): one proof text for all three versions.
  sorry -- GAP
  -- <<< GAP g2

/-- Two charges take their sum off what remains. -/
theorem remaining_two_charges (q : Quota) (a b : Nat) :
    ((q.charge a).charge b).remaining = q.remaining - (a + b) := by
  -- >>> GAP g3 (core): one proof text for all three versions.
  sorry -- GAP
  -- <<< GAP g3

end SpanThreeVersions
