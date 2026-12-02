-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.Do
import Std.WP
/-!
# MvcgenLegacy
Lesson 22-05 (experimental), the "legacy you will meet" box. Older Lean code states loop triples
in the `Std.Do` form and proves them with `mvcgen`. On this pin `mvcgen` still proves the same
loop, with a warning. What does the warning say, and what does `vcgen` say about a `Std.Do`
triple?
-/
namespace MvcgenLegacy

open Std.Do

/-- The total latency of a batch of requests, in milliseconds. -/
def totalLatency (xs : List Nat) : Id Nat := do
  let mut s := 0
  for x in xs do
    s := s + x
  return s

/--
warning: syntax 'Lean.Parser.Tactic.mvcgen' has been deprecated: use `vcgen` instead

Note: This linter can be disabled with `set_option linter.deprecated.syntax false`
-/
#guard_msgs in
theorem totalLatency_spec (xs : List Nat) :
    ⦃⌜True⌝⦄ totalLatency xs ⦃⇓ r => ⌜r = xs.sum⌝⦄ := by
  mvcgen [totalLatency] invariants
  · ⇓⟨cur, s⟩ => ⌜s = cur.prefix.sum⌝
  all_goals grind

/-- error: vcgen: could not determine the program type of the goal -/
#guard_msgs in
set_option experimental.vcgen true in
theorem totalLatency_spec_vcgen (xs : List Nat) :
    ⦃⌜True⌝⦄ totalLatency xs ⦃⇓ r => ⌜r = xs.sum⌝⦄ := by
  unfold totalLatency
  vcgen

end MvcgenLegacy
