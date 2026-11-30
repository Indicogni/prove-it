-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OrSwap
Selftest worked example: swap the sides of a disjunction, with an anchor and a SAFE/CHOICE label
on every step, so `./prove dev facts` writes its proof states. It shows `∨` and nothing more.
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
