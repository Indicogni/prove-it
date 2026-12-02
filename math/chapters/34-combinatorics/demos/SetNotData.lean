-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SetNotData
Three things a `Set` does differently from a `Finset`: printing one with `#eval`, the size lemma
for sets and what it asks for, and the size Mathlib gives an infinite set. Before you read each
message, guess what it says. The file proves one fact about `Set.ncard` and nothing about
`Finset`.
-/
namespace SetNotData

/--
error: Could not synthesize a `ToExpr`, `Repr`, or `ToString` instance for type
  Set ℕ
-/
#guard_msgs in
#eval ({1, 2, 3} : Set ℕ)

/--
info: @Finset.card_le_card : ∀ {α : Type u_1} {s t : Finset α}, s ⊆ t → s.card ≤ t.card
-/
#guard_msgs in
#check @Finset.card_le_card

/--
info: @Set.ncard_le_ncard : ∀ {α : Type u_1} {s t : Set α},
  s ⊆ t → autoParam t.Finite Set.ncard_le_ncard._auto_1 → s.ncard ≤ t.ncard
-/
#guard_msgs (whitespace := lax) in
#check @Set.ncard_le_ncard

/-- info: @Set.Infinite.ncard : ∀ {α : Type u_1} {s : Set α}, s.Infinite → s.ncard = 0 -/
#guard_msgs in
#check @Set.Infinite.ncard

/-- The set of all natural numbers, measured with `Set.ncard`. What number comes out? -/
theorem ncard_univ_nat : (Set.univ : Set ℕ).ncard = 0 :=
  Set.Infinite.ncard Set.infinite_univ

end SetNotData
