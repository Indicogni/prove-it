-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ChainWrongOrder
Lesson 03-04. The divisibility chain, with the two links handed to `Nat.dvd_trans` in the other
order. Check the file and read the message: which argument does Lean reject, and what did it
expect there?
-/
namespace ChainWrongOrder

theorem chain (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) : a ∣ c :=
  Nat.dvd_trans hbc hab

end ChainWrongOrder
