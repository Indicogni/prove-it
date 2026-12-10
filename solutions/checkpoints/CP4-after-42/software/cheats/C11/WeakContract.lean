-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! A contract of the learner's own: the team's, with `distinct_eq` dropped. -/
namespace DistinctContract

/-- The number of distinct events in a log: the agent writes it. -/
def distinct : List Nat → Nat := sorry

/-- A log never holds more distinct events than deliveries. -/
theorem distinct_le (xs : List Nat) : distinct xs ≤ xs.length := sorry

end DistinctContract
