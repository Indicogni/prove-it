-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# DecideLimits
`decide` on finite things, eight times. For each, predict before you read: does `decide` close the
goal, and if not, what stops it? The last two theorems settle one of the failures in two other ways.
-/
namespace DecideLimits

/-- A subset check between two finite sets of numbers. -/
theorem finset_subset : ({1, 2} : Finset ℕ) ⊆ {1, 2, 3} := by
  decide

/--
error: failed to synthesize
  Decidable ({1, 2} ⊆ {1, 2, 3})

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
example : ({1, 2} : Set ℕ) ⊆ {1, 2, 3} := by
  decide

/--
error: Expected type must not contain free variables
  n.choose 1 = n

Hint: Use the `+revert` option to automatically clean up and revert free variables
-/
#guard_msgs in
example (n : ℕ) : n.choose 1 = n := by
  decide

/-- Thirty cases of a closed formula for `n.choose 2`. -/
theorem choose_two_upto_30 : ∀ n ∈ Finset.range 30, n.choose 2 * 2 = n * (n - 1) := by
  decide

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example : (Finset.range 10).powerset.card = 1024 := by
  decide

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example : (Finset.range 12).powerset.card = 4096 := by
  decide

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example : ∑ i ∈ Finset.range 200, i = 19900 := by
  decide

set_option maxRecDepth 20000 in
/-- The ten-element count again, with Lean's recursion limit raised for this one declaration. -/
theorem powerset_ten_raised : (Finset.range 10).powerset.card = 1024 := by
  decide

/-- The same count as the ten-element `decide`, by two lemmas and arithmetic on numerals. -/
theorem powerset_ten : (Finset.range 10).powerset.card = 1024 := by
  rw [Finset.card_powerset, Finset.card_range]
  norm_num

end DecideLimits
