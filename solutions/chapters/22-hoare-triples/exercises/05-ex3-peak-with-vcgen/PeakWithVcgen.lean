-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.WP
/-!
# PeakWithVcgen
Stretch for lesson 22-05 (experimental, ungraded on every path). The peak latency of a batch,
written as ordinary Lean code in `Id` with a `for` loop, and two Hoare triples about it in the
`Std.WP` form: no request is slower than the peak, and on a batch that is not empty the peak is
one of the latencies. You prove both with `vcgen`. The triples are about this Lean function, not
about the `Cmd` program of Gate 22 and not about compiled code.
-/
namespace PeakWithVcgen

open Std.WP

set_option experimental.vcgen true

/-- The peak latency of a batch, in milliseconds: the largest entry, or 0 for an empty batch. -/
def peak (xs : List Nat) : Id Nat := do
  let mut m := 0
  for x in xs do
    if m < x then
      m := x
  return m

/-- No request in the batch took longer than the peak. -/
theorem peak_upper (xs : List Nat) :
    ⦃ True ⦄ peak xs ⦃ fun r => ∀ x ∈ xs, x ≤ r ⦄ := by
  -- >>> GAP g1 (stretch): give vcgen a loop invariant, then close the conditions it leaves.
  unfold peak
  vcgen invariants
  · fun pref _ m => ∀ x ∈ pref, x ≤ m
  all_goals grind
  -- <<< GAP g1

/-- On a batch with at least one request, the peak is one of the latencies. -/
theorem peak_attained (xs : List Nat) :
    ⦃ xs ≠ [] ⦄ peak xs ⦃ fun r => r ∈ xs ⦄ := by
  -- >>> GAP g2 (stretch): the same, with an invariant that is true before the first pass.
  unfold peak
  vcgen invariants
  · fun pref _ m => (pref = [] ∧ m = 0) ∨ m ∈ pref
  all_goals grind
  -- <<< GAP g2

end PeakWithVcgen
