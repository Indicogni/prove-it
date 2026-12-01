-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ListMaximum
Stretch item for chapter 06 (lesson 06-05): every list of natural numbers is empty or has a
largest member. The statement has no hypotheses, so there is nothing to witness. The proof goes
through the library function `List.max?` and two facts about it.
-/
namespace ListMaximum

/-- Every list is empty, or some member `m` is at least as big as every member. -/
theorem empty_or_max : ∀ xs : List Nat, xs = [] ∨ ∃ m ∈ xs, ∀ x ∈ xs, x ≤ m := by
  -- >>> GAP g1 (stretch): split on what xs.max? returns, and turn each answer into one side of the ∨.
  sorry -- GAP
  -- <<< GAP g1

end ListMaximum
