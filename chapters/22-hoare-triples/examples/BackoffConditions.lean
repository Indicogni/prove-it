-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.WP
/-!
# BackoffConditions
Lesson 22-05 (experimental). A retry loop in `Id` that waits 100 ms before each retry, its Hoare
triple in the `Std.WP` form, and a proof by `vcgen`. You name the invariant; which conditions
does `vcgen` hand back, and which obligation of `loop_rule` is each one? It says nothing about
clocks: the wait is a number the function returns.
-/
namespace BackoffConditions

open Std.WP

set_option experimental.vcgen true

/-- The total time a client waits over `n` retries, with 100 ms before each retry. -/
def totalBackoff (n : Nat) : Id Nat := do
  let mut wait := 0
  for _ in List.range n do
    wait := wait + 100
  return wait

/-- `n` retries wait `100 * n` milliseconds in all. -/
theorem totalBackoff_spec (n : Nat) :
    ⦃ True ⦄ totalBackoff n ⦃ fun r => r = 100 * n ⦄ := by
  unfold totalBackoff -- @at b1
  vcgen invariants -- @at b2
  · fun pref _ w => w = 100 * pref.length
  all_goals grind -- @at b3

/-- The same triple, with an invariant about the part of the list still to read. -/
theorem totalBackoff_spec_rest (n : Nat) :
    ⦃ True ⦄ totalBackoff n ⦃ fun r => r = 100 * n ⦄ := by
  unfold totalBackoff
  vcgen invariants -- @at r2
  · fun _ rest w => w + 100 * rest.length = 100 * n
  all_goals grind

#eval totalBackoff 3 -- @at run3

end BackoffConditions
