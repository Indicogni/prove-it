-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OrSwap
Swapping the sides of a disjunction, twice: once with `rcases` and `left`/`right`, once with
`cases … with` and the constructors written out. Both split the hypothesis into one goal per
constructor of `Or`, then pick a side of the goal in each case. Every step carries its SAFE or
CHOICE label for Proof Theater (lesson 05-02). It says nothing about Booleans or programs.
-/
namespace OrSwap

/-- `p ∨ q` implies `q ∨ p`: split the hypothesis, then choose the side you can prove. -/
theorem or_swap (p q : Prop) : p ∨ q → q ∨ p := by
  intro h -- @at s1 -- @safe
  rcases h with hp | hq -- @at s2 -- @safe
  · right -- @at s3 -- @choice
    exact hp -- @at s4 -- @safe
  · left -- @at s5 -- @choice
    exact hq -- @at s6 -- @safe

/-- The same statement with `cases`: each alternative is named after a constructor of `Or`. -/
theorem or_swap_cases (p q : Prop) : p ∨ q → q ∨ p := by
  intro h -- @at c1 -- @safe
  cases h with -- @at c2 -- @safe
  | inl hp => exact Or.inr hp -- @at c3 -- @safe
  | inr hq => exact Or.inl hq -- @at c4 -- @safe

end OrSwap
