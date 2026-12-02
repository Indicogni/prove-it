-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MutualEqual
Two natural numbers that divide each other are equal, stated two ways: with the two hypotheses
packed into one conjunction (`eq_of_mutual`), and as two arrows (`eq_of_mutual_curried`). Both rest
on the core lemma `Nat.dvd_antisymm` of lesson 04-03. Same shape as `examples/EditCheck.lean`. On
`Int` the claim fails: 2 and -2 divide each other.
-/
namespace MutualEqual

theorem eq_of_mutual (a b : Nat) : a ∣ b ∧ b ∣ a → a = b := by
  intro h -- @at d1 -- @safe
  obtain ⟨hab, hba⟩ := h -- @at d2 -- @safe
  exact Nat.dvd_antisymm hab hba -- @at d3 -- @safe

theorem eq_of_mutual_curried (a b : Nat) : a ∣ b → b ∣ a → a = b :=
  fun hab hba => Nat.dvd_antisymm hab hba

end MutualEqual
