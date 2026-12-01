-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RewriteAHypothesis
Warm-up for lesson 07-03: rewrite the statement of a hypothesis with an equation, then use the
rewritten hypothesis. Plain numbers only; nothing here has a type that mentions a number, so no
dagger appears.
-/
namespace RewriteAHypothesis

/-- Worked: `rw [h] at ha` turns `ha : a + 1 = 4` into `ha : b + 1 = 4`, which is the goal. -/
theorem worked (a b : Nat) (h : a = b) (ha : a + 1 = 4) : b + 1 = 4 := by
  rw [h] at ha
  exact ha

/-- Faded: the same two moves, with `n` written as `m + 3`. -/
theorem forward_once (n m : Nat) (hm : n = m + 3) (hn : n + 2 = 10) : m + 3 + 2 = 10 := by
  -- >>> GAP g1 (warm-up): rewrite `hn` with `hm`, then hand it over.
  rw [hm] at hn
  exact hn
  -- <<< GAP g1

/-- Faded: the same statement, in one line. -/
theorem forward_once_rwa (n m : Nat) (hm : n = m + 3) (hn : n + 2 = 10) : m + 3 + 2 = 10 := by
  -- >>> GAP g2 (warm-up): one `rwa` line: rewrite `hn` with `hm`; the rewritten `hn` closes the goal.
  rwa [hm] at hn
  -- <<< GAP g2

/-- Faded: three equations, all used on `h1`, left to right. -/
theorem three_at_once (a b c : Nat) (h : a = b) (h1 : a + 0 = c) (h2 : c = 5) : b = 5 := by
  -- >>> GAP g3 (warm-up): rewrite `h1` until it is the goal, then hand it over.
  rw [Nat.add_zero, h, h2] at h1
  exact h1
  -- <<< GAP g3

/-- Witnesses: each theorem applied at concrete numbers, one `decide` per hypothesis. -/
theorem worked_witness : 3 + 1 = 4 :=
  worked 3 3 (by decide) (by decide)

theorem forward_once_witness : 5 + 3 + 2 = 10 :=
  forward_once 8 5 (by decide) (by decide)

theorem forward_once_rwa_witness : 5 + 3 + 2 = 10 :=
  forward_once_rwa 8 5 (by decide) (by decide)

theorem three_at_once_witness : 5 = 5 :=
  three_at_once 5 5 5 (by decide) (by decide) (by decide)

end RewriteAHypothesis
