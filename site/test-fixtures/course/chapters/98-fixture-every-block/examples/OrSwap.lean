-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OrSwap
Swapping the sides of a disjunction: split the hypothesis into its two cases, then pick a side
in each. Fixture for the site generator; it shows the shape of an `∨` proof and nothing more.
-/
namespace OrSwap

theorem or_swap (p q : Prop) : p ∨ q → q ∨ p := by
  intro h -- @at s1 -- @safe
  rcases h with hp | hq -- @at s2 -- @safe
  · right -- @at s3 -- @choice
    exact hp -- @at s4 -- @safe
  · left -- @at s5 -- @choice
    exact hq -- @at s6 -- @safe

end OrSwap
