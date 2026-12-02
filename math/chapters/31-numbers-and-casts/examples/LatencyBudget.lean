-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Zify
import Mathlib.Tactic.Qify
import Mathlib.Tactic.Lift
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NthRewrite

/-!
# LatencyBudget
Lesson 31-05: the latency budget. Each request of a service takes at most `b` milliseconds. How
long can two requests take together, and how long can `n` requests of `t` milliseconds each take?
Times are real numbers here, so a request may take 2.5 ms, and the count `n` is a natural number
cast into ℝ. What does multiplying by it ask for? The file says nothing about clocks,
queues or requests that run at the same time.
-/
namespace LatencyBudget

/-- Two requests, each within the latency budget `b`, take at most `2 * b` together. -/
theorem two_requests (t u b : ℝ) (ht : t ≤ b) (hu : u ≤ b) : t + u ≤ 2 * b := by
  calc t + u -- @at c0
      ≤ b + b := by
        gcongr -- @at c1
    _ = 2 * b := by
        ring -- @at c2

/-- `n` requests of `t` milliseconds each, when `t` is within the budget; `n` is a count. -/
theorem n_requests (n : ℕ) (t b : ℝ) (h : t ≤ b) : (n : ℝ) * t ≤ n * b := by
  gcongr -- @at n1

end LatencyBudget
