-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideBounded
Lesson 41-04: the claim of `DecideNeedsInstance.lean`, "some `k` with `123 = 3 * k`", with one
change: `k` may be at most 123. Does instance search now find a procedure, and can `decide` run it?
-/
namespace DecideBounded

theorem bounded : ∃ k, k ≤ 123 ∧ 123 = 3 * k := by
  decide

end DecideBounded
