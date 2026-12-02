-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SizeLemmas
The `#check` cards of lesson 34-01: the size of `Finset.range n`, membership in it, the size of a
subset, and the number of subsets. Then one size computed with two of them. How many goals are
left after the rewrite, and what do they ask?
-/
namespace SizeLemmas

/-- info: Finset.card_range (n : ℕ) : (Finset.range n).card = n -/
#guard_msgs in
#check Finset.card_range

/-- info: @Finset.mem_range : ∀ {n m : ℕ}, m ∈ Finset.range n ↔ m < n -/
#guard_msgs in
#check @Finset.mem_range

/-- info: @Finset.card_powerset : ∀ {α : Type u_1} (s : Finset α), s.powerset.card = 2 ^ s.card -/
#guard_msgs in
#check @Finset.card_powerset

/--
error: unsolved goals
⊢ 2 ^ 4 = 16
-/
#guard_msgs in
example : (Finset.range 4).powerset.card = 16 := by
  rw [Finset.card_powerset, Finset.card_range]

end SizeLemmas
