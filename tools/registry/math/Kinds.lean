-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Tauto
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Linter.Lint
/-!
# Kinds (math package)
Probe file for the math package's message kinds in `generated/lean-kinds.json` (AUTHORING §9.3),
read by `./prove dev facts` in the math package, as `tools/registry/core/Kinds.lean` is for core.
Each `-- @kind <name> | <text prefix>` line starts the region that must produce that message.
-/
namespace KindsMath

-- @kind linarith-failed | linarith failed
example (a b : ℚ) (h : a ≤ b) : b ≤ a := by linarith

-- @kind positivity-failed | failed to prove positivity
example (a : ℤ) : 0 < a - 1 := by positivity

-- @kind ring-failed | ring failed
example (x y : ℚ) (h1 : x + y = 5) (h2 : x - y = 1) : x = 3 := by
  linear_combination h1 + h2

-- @kind tauto-failed | Tactic `tauto` failed
example (p q : Prop) (hp : p) : q := by tauto

-- @kind interval-cases-failed | interval_cases failed
example (n : ℕ) : n < 3 := by interval_cases n

def undocumented : Nat := 0

-- @kind lint-failed | -- Found
#lint only docBlame in KindsMath

end KindsMath
