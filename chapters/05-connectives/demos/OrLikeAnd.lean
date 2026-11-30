-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OrLikeAnd
The hook's failing half: the last line of the conjunction swap, reused for a disjunction. Lean
refuses the anonymous constructor `⟨…⟩` because `q ∨ p` has two constructors, so there is no
single way to build it. The message is pinned with `#guard_msgs`, so a change of wording on a
new toolchain fails `./prove dev facts --check`. Uses only constructs from 03-02 and 05-01.
-/
namespace OrLikeAnd

/--
error: Invalid `⟨...⟩` notation: The expected type `q ∨ p` has more than one constructor

Note: This notation can only be used when the expected type is an inductive type with a single constructor
-/
#guard_msgs in
theorem or_swap (p q : Prop) : p ∨ q → q ∨ p := by
  intro h
  exact ⟨h.2, h.1⟩

end OrLikeAnd
