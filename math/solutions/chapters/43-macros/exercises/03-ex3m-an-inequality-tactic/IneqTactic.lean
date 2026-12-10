-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# IneqTactic
Stretch (math, Mathlib) for lesson 43-03: one tactic, `ineq`, for inequalities over `ℝ` of three
kinds: linear consequences of the hypotheses, expressions that are visibly positive or
nonnegative, and consequences that need products of the hypotheses. Each kind gets its own rule. The
course's hidden checks use `ineq` on inequalities you have not seen.
-/
namespace IneqTactic

-- >>> GAP s1 (stretch): the tactic `ineq`, declared with `syntax`, with one `macro_rules` rule per kind of inequality.
syntax "ineq" : tactic

macro_rules
  | `(tactic| ineq) => `(tactic| nlinarith)
macro_rules
  | `(tactic| ineq) => `(tactic| positivity)
macro_rules
  | `(tactic| ineq) => `(tactic| linarith)
-- <<< GAP s1

/-- A linear consequence of two hypotheses. -/
theorem add_lt_add_of (a b c d : ℝ) (h1 : a < b) (h2 : c ≤ d) : a + c < b + d := by
  -- >>> GAP g1 (stretch): one step, your tactic.
  ineq
  -- <<< GAP g1

/-- A square plus one is positive. -/
theorem sq_add_one_pos (x : ℝ) : 0 < x ^ 2 + 1 := by
  -- >>> GAP g2 (stretch): one step, your tactic.
  ineq
  -- <<< GAP g2

/-- A number above one is below its square. -/
theorem lt_sq_of_one_lt (x : ℝ) (h : 1 < x) : x < x ^ 2 := by
  -- >>> GAP g3 (stretch): one step, your tactic.
  ineq
  -- <<< GAP g3

/-- `add_lt_add_of` applies: its hypotheses can be met. -/
theorem add_lt_add_of_witness : (0 : ℝ) + 0 < 1 + 0 :=
  add_lt_add_of 0 1 0 0 (by linarith) (by linarith)

/-- `lt_sq_of_one_lt` applies: its hypothesis can be met. -/
theorem lt_sq_of_one_lt_witness : (2 : ℝ) < 2 ^ 2 := lt_sq_of_one_lt 2 (by linarith)

end IneqTactic
