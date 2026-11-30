-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorChain
Transitivity of divisibility on `Nat`, stated two ways: with the two hypotheses packed into one
conjunction (`dvd_chain`), and as two arrows (`dvd_chain_curried`). Both rest on the core lemma
`Nat.dvd_trans`, the divisibility chain of lesson 04-04. Same shape as `examples/EditCheck.lean`. Nothing here is about
`Int` or any other number type.
-/
namespace DivisorChain

theorem dvd_chain (a b c : Nat) : a ∣ b ∧ b ∣ c → a ∣ c := by
  intro h -- @at d1 -- @safe
  obtain ⟨hab, hbc⟩ := h -- @at d2 -- @safe
  exact Nat.dvd_trans hab hbc -- @at d3 -- @safe

theorem dvd_chain_curried (a b c : Nat) : a ∣ b → b ∣ c → a ∣ c :=
  fun hab hbc => Nat.dvd_trans hab hbc

end DivisorChain
