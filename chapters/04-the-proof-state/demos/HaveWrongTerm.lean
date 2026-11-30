-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HaveWrongTerm
Lesson 04-04. A divisibility chain, worked forward: first name the fact `a ∣ c`, then finish.
The `have` line states one fact and offers a proof of a different one. Where does Lean complain?
-/
namespace HaveWrongTerm

theorem dvd_chain (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) : a ∣ d := by
  have hac : a ∣ c := hbc
  exact Nat.dvd_trans hac hcd

end HaveWrongTerm
