-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# FirstTerms
The first terms of the chapter's sequences, computed exactly. Lean cannot run arithmetic on real
numbers (lesson 31-01), so these copies use the rationals `ℚ`, where `1 / 3` is computed as the
fraction itself. Lesson 35-00 reads the tables and asks, for a tolerance `ε`, from which index on
the terms stay within `ε` of the limit.
-/
namespace FirstTerms

/-- The reciprocal sequence: `1, 1/2, 1/3, …`. -/
def recip (n : ℕ) : ℚ := 1 / ((n : ℚ) + 1)

/-- The alternating sequence: `1, -1, 1, -1, …`. -/
def alt (n : ℕ) : ℚ := if n % 2 = 0 then 1 else -1

/-- The running mean of response times after one slow request: the first reading is 1000 ms and
every later one is 120 ms, so after `n + 1` readings the mean is `(1000 + 120 * n) / (n + 1)`. -/
def spikeMean (n : ℕ) : ℚ := (1000 + 120 * (n : ℚ)) / ((n : ℚ) + 1)

/-- The climbing sequence: `0, 1/2, 2/3, 3/4, …`, always below 1. -/
def climb (n : ℕ) : ℚ := 1 - 1 / ((n : ℚ) + 1)

#eval (List.range 8).map recip -- @at recip
#eval (List.range 8).map alt -- @at alt
#eval (List.range 8).map spikeMean -- @at spike
#eval (List.range 8).map climb -- @at climb

/-- The sequence `2, 3/2, 4/3, …`: the term with index `n` is `1 + 1 / (n + 1)`. -/
def onePlus (n : ℕ) : ℚ := 1 + 1 / ((n : ℚ) + 1)

#eval (List.range 8).map onePlus -- @at onePlus
#eval (List.range 8).map (fun n => |onePlus n - 0|) -- @at onePlusTo0
#eval (List.range 8).map (fun n => |onePlus n - 1|) -- @at onePlusTo1

/-- The first index `N` below 10001 at which the reciprocal sequence is below `ε`. -/
def firstBelow (ε : ℚ) : ℕ := ((List.range 10001).find? (fun N => recip N < ε)).getD 0

#eval firstBelow (1 / 10) -- @at tenth
#eval firstBelow (1 / 100) -- @at hundredth
#eval firstBelow (1 / 1000) -- @at thousandth

/-- The first index `N` below 10001 at which the running mean is within `ε` ms of 120 ms. -/
def spikeSettles (ε : ℚ) : ℕ := ((List.range 10001).find? (fun N => spikeMean N - 120 < ε)).getD 0

#eval spikeSettles 10 -- @at spike10
#eval spikeSettles 1 -- @at spike1

end FirstTerms
