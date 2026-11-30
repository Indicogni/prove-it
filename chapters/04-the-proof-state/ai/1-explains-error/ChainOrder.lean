-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ChainOrder
AI item 04-ai1. A teammate's proof of a divisibility chain on `Nat` that fails, and an
assistant's summary of its error in `output/MESSAGE.md`. The only library fact used is
`Nat.dvd_trans`: from `a ∣ b` and `b ∣ c` it gives `a ∣ c`. Nothing here is about `Int`.
-/
namespace ChainOrder

theorem dvd_end (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) : a ∣ d := by
  -- >>> GAP g1 (ai): the attempt the assistant explained, as it was run. Fix it, then delete the GAP marker. -- @shipped
  have hbd : b ∣ d := Nat.dvd_trans hbc hcd
  exact Nat.dvd_trans hbd hab -- GAP
  -- <<< GAP g1

/-- Witness: `dvd_end` applied to `a := 2`, `b := 4`, `c := 8`, `d := 16`. Each `decide` proves
one link at those values, so the three hypotheses can hold together. -/
theorem dvd_end_witness : 2 ∣ 16 :=
  dvd_end 2 4 8 16 (by decide) (by decide) (by decide)

end ChainOrder
