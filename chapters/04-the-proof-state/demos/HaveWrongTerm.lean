-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HaveWrongTerm
Lesson 04-04. A common divisor of `a` and `b`, bounded by `a + b`, worked forward: first name the
fact `d ∣ a + b`, then finish. The `have` line states one fact and offers a proof of a different
one. Where does Lean complain?
-/
namespace HaveWrongTerm

theorem sum_bound (d a b : Nat) (hpos : 0 < a + b) (hda : d ∣ a) (hdb : d ∣ b) : d ≤ a + b := by
  have hsum : d ∣ a + b := hda
  exact Nat.le_of_dvd hpos hsum

end HaveWrongTerm
