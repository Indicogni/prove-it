-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RemainderSplit
Lesson 11-04, a step inside a plan: one of `n`, `n + 1` and `2 * n + 1` is a multiple of 3, for
every `n`. Check a few values of `n` by hand first. Does `omega` prove it in one step, and if
not, what step would you add first?
-/
namespace RemainderSplit

/-- One of `n`, `n + 1`, `2 * n + 1` is a multiple of 3. -/
theorem three_dvd_one_of (n : Nat) : 3 ∣ n ∨ 3 ∣ n + 1 ∨ 3 ∣ 2 * n + 1 := by
  omega

end RemainderSplit
