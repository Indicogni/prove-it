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
/-- Two charges are one charge of the sum, from the definition of `charge`, which no version
changed. -/
theorem merge_charges (a b : Nat) (q : Quota) : (q.charge a).charge b = q.charge (a + b) := by
  simp only [charge, Nat.add_assoc]

/-- What remains is at most the limit, from the characterizing lemma `remaining_eq`. -/
theorem remaining_le_limit' (q : Quota) : q.remaining ≤ q.limit := by
  rw [remaining_eq]
  omega
-- <<< GAP helpers

/-- Two charges can be made in either order. -/
theorem charge_comm (q : Quota) (a b : Nat) : (q.charge a).charge b = (q.charge b).charge a := by
  -- >>> GAP g1 (core): one proof text for all three versions.
  rw [merge_charges, merge_charges, Nat.add_comm]
  -- <<< GAP g1

/-- After two charges, what remains is still at most the limit. -/
theorem remaining_two_charges_le (q : Quota) (a b : Nat) :
    ((q.charge a).charge b).remaining ≤ q.limit := by
  -- >>> GAP g2 (core): one proof text for all three versions.
  exact remaining_le_limit' ((q.charge a).charge b)
  -- <<< GAP g2

/-- Two charges take their sum off what remains. -/
theorem remaining_two_charges (q : Quota) (a b : Nat) :
    ((q.charge a).charge b).remaining = q.remaining - (a + b) := by
  -- >>> GAP g3 (core): one proof text for all three versions.
  rw [remaining_charge, remaining_charge]
  omega
  -- <<< GAP g3

end SpanThreeVersions
