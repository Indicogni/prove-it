-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpHypotheses
Lesson 10-01: `simp` on hypotheses. `simp at h` rewrites the hypothesis `h` instead of the goal;
`simp_all` rewrites every hypothesis and the goal, each with the others. The log is a bare
`List Nat`; nothing here is about the client that writes it.
-/
namespace SimpHypotheses

/-- A log with one more entry cannot have length 0. What does `simp` turn the hypothesis into? -/
theorem log_not_empty (log : List Nat) (e : Nat) (h : (log ++ [e]).length = 0) : False := by
  simp at h -- @at h1

/-- No natural number plus one is zero, so this hypothesis can never hold, whatever the goal says.
What is left after `simp at h`? -/
theorem succ_ne_zero_any (n : Nat) (h : n + 1 = 0) : n = 7 := by
  simp at h -- @at h2

/-- The log had `n` entries before the retry. The hypothesis and the goal both talk about lengths:
`simp_all` uses each to rewrite the other. -/
theorem log_length_after (log : List Nat) (e n : Nat) (h : log.length = n) :
    (log ++ [e]).length = n + 1 := by
  simp_all -- @at a1

end SimpHypotheses
