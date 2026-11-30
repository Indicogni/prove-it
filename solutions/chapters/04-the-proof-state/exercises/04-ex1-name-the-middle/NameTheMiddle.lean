-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NameTheMiddle
Warm-up 04-04-ex1. A worked proof reaches `a ∣ d` from three links by naming the
middle fact `a ∣ c` with `have` first; the faded proof (`dvd_chain_four`) has four links and
needs one more named fact. The only library fact is `Nat.dvd_trans`. Nothing here is about `Int`.
-/
namespace NameTheMiddle

/-- Worked proof: name `a ∣ c`, then join it to the last link. Read it before the next theorem.
It is an `example`, a proof without a name. -/
example (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) : a ∣ d := by
  have hac : a ∣ c := Nat.dvd_trans hab hbc
  exact Nat.dvd_trans hac hcd

/-- Four links. The first named fact is supplied; the second, `a ∣ d`, is yours. -/
theorem dvd_chain_four (a b c d e : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d)
    (hde : d ∣ e) : a ∣ e := by
  have hac : a ∣ c := Nat.dvd_trans hab hbc
  -- >>> GAP g1 (warm-up): name the fact had : a ∣ d, then join it to the last link.
  have had : a ∣ d := Nat.dvd_trans hac hcd
  exact Nat.dvd_trans had hde
  -- <<< GAP g1

/-- Witness for `dvd_chain_four`: the theorem itself at `2, 4, 8, 16, 32`; one `decide` per
hypothesis, in order. -/
theorem dvd_chain_four_witness : 2 ∣ 32 :=
  dvd_chain_four 2 4 8 16 32 (by decide) (by decide) (by decide) (by decide)

end NameTheMiddle
