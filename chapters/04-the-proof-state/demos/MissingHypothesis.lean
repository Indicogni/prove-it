-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MissingHypothesis
Lesson 04-06. A divisibility chain from `a` to `d`, worked forward. Lean underlines a name in the
first `have` line. Is the mistake on that line?
-/
namespace MissingHypothesis

theorem dvd_chain (a b c d : Nat) (hab : a ∣ b) (hcd : c ∣ d) : a ∣ d := by
  have hac : a ∣ c := Nat.dvd_trans hab hbc
  exact Nat.dvd_trans hac hcd

end MissingHypothesis
