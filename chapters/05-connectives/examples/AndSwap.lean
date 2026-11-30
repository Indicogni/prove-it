-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AndSwap
Swapping the two sides of a conjunction, three ways: a tactic proof whose every step is SAFE (it
takes the pair apart with `obtain` and builds the new pair with `constructor`), a term proof with
the projections `h.2` and `h.1`, and the same term written with `And.intro`. It shows how to use a
proof of `p ∧ q` and how to build one; it leaves out every other connective.
-/
namespace AndSwap

theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by
  intro h -- @at s1 -- @safe
  obtain ⟨hp, hq⟩ := h -- @at s2 -- @safe
  constructor -- @at s3 -- @safe
  · exact hq -- @at s4 -- @safe
  · exact hp -- @at s5 -- @safe

theorem and_swap_term (p q : Prop) : p ∧ q → q ∧ p :=
  fun h => ⟨h.2, h.1⟩

theorem and_swap_intro (p q : Prop) (h : p ∧ q) : q ∧ p :=
  And.intro h.2 h.1

end AndSwap
