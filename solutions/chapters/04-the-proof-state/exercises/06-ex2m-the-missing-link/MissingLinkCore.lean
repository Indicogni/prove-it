-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MissingLinkCore
Core 04-06-ex2m (math variant). A chain of divisors from `a` to `d` through `b` and `c`; the
context also knows that `a` divides `e`. A teammate's proof, `demos/DivisorWrongLink.lean`, fails
two lines below its cause. Here you prove the same statement. The only library fact needed is
`Nat.dvd_trans`.
-/
namespace MissingLinkCore

theorem dvd_chain (a b c d e : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) (hae : a ∣ e) :
    a ∣ d := by
  have hbd : b ∣ d := Nat.dvd_trans hbc hcd
  -- >>> GAP g1 (core): finish the chain from a to d with the link that starts at a and fits.
  exact Nat.dvd_trans hab hbd
  -- <<< GAP g1

/-- Witness: `dvd_chain` at `a := 2`, `b := 4`, `c := 8`, `d := 16`, `e := 6`; one `decide` per
hypothesis, in order. -/
theorem dvd_chain_witness : 2 ∣ 16 :=
  dvd_chain 2 4 8 16 6 (by decide) (by decide) (by decide) (by decide)

end MissingLinkCore
