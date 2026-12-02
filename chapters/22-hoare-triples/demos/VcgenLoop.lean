-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.WP
/-!
# VcgenLoop
Lesson 22-05 (experimental). A `for` loop in `Id`, its Hoare triple in the `Std.WP` form, and a
proof by `vcgen`: you name the loop invariant, `vcgen` writes the verification conditions, and
`grind` closes them. What does `vcgen` print the first time, and does a weak postcondition pass?
-/
namespace VcgenLoop

open Std.WP

/-- The total latency of a batch of requests, in milliseconds. -/
def totalLatency (xs : List Nat) : Id Nat := do
  let mut s := 0
  for x in xs do
    s := s + x
  return s

/--
warning: The `vcgen` tactic is an experimental drop-in replacement for `mvcgen` that will eventually replace it; `set_option experimental.vcgen true` acknowledges its experimental status and silences this warning.
-/
#guard_msgs in
theorem totalLatency_spec_first (xs : List Nat) :
    ⦃ True ⦄ totalLatency xs ⦃ fun r => r = xs.sum ⦄ := by
  unfold totalLatency
  vcgen invariants
  · fun pref _ s => s = pref.sum
  all_goals grind

set_option experimental.vcgen true

/-- The same proof, with the warning acknowledged. -/
theorem totalLatency_spec (xs : List Nat) :
    ⦃ True ⦄ totalLatency xs ⦃ fun r => r = xs.sum ⦄ := by
  unfold totalLatency
  vcgen invariants
  · fun pref _ s => s = pref.sum
  all_goals grind

/-- info: 'VcgenLoop.totalLatency_spec' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms totalLatency_spec

/-- A postcondition that every natural number meets, with an invariant that says nothing. -/
theorem totalLatency_weak (xs : List Nat) :
    ⦃ True ⦄ totalLatency xs ⦃ fun r => r ≥ 0 ⦄ := by
  unfold totalLatency
  vcgen invariants
  · fun _ _ _ => True
  all_goals grind

end VcgenLoop
