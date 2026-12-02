-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SubsetsBySize
The subsets of `Finset.range 4` that have exactly two elements, listed and counted, and the
library fact that counts them in general. Before you run the count, say which entry of Pascal's
triangle it should match.
-/
namespace SubsetsBySize

/--
info: @Finset.card_powersetCard : ∀ {α : Type u_1} (n : ℕ) (s : Finset α),
  (Finset.powersetCard n s).card = s.card.choose n
-/
#guard_msgs (whitespace := lax) in
#check @Finset.card_powersetCard

/-- info: {{2, 3}, {1, 3}, {1, 2}, {0, 3}, {0, 2}, {0, 1}} -/
#guard_msgs in
#eval Finset.powersetCard 2 (Finset.range 4)

/-- info: 6 -/
#guard_msgs in
#eval (Finset.powersetCard 2 (Finset.range 4)).card

-- The same evaluations once more, with anchors, for the lesson's predictions.
#eval Finset.powersetCard 2 (Finset.range 4) -- @at twoOfFour
#eval (Finset.powersetCard 2 (Finset.range 4)).card -- @at twoOfFourCard

end SubsetsBySize
