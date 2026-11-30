-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ChainAsTerm
Core 04-05-ex2m (math variant): divisibility on `Nat`, proved by terms with no `by`. The library
facts are `Nat.dvd_refl` and `Nat.dvd_trans` (lesson 03-04). A chain of five numbers in one
nested term, a pair of two divisibility facts, and a chain of four numbers built with `have` and
`show … from`.
-/
namespace ChainAsTerm

/-- Four links, `a ∣ b`, `b ∣ c`, `c ∣ d` and `d ∣ e`, give `a ∣ e`. -/
theorem dvd_five (a b c d e : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) (hde : d ∣ e) :
    a ∣ e :=
  -- >>> GAP g1 (core): one nested term, with no by.
  Nat.dvd_trans (Nat.dvd_trans (Nat.dvd_trans hab hbc) hcd) hde
  -- <<< GAP g1

/-- Two facts at once: `a` divides itself, and `a` divides `c`. -/
theorem dvd_self_and_chain (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) : a ∣ a ∧ a ∣ c :=
  -- >>> GAP g2 (core): one pair, with no by.
  ⟨Nat.dvd_refl a, Nat.dvd_trans hab hbc⟩
  -- <<< GAP g2

/-- A chain of four numbers, joined from the far end. The term names `b ∣ d` with `have`; its
proof is yours. Then `show` restates the goal, and the last step is supplied. -/
theorem dvd_four (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) : a ∣ d :=
  have hbd : b ∣ d :=
    -- >>> GAP g3 (core): a term of type b ∣ d.
    Nat.dvd_trans hbc hcd
    -- <<< GAP g3
  show a ∣ d from Nat.dvd_trans hab hbd

/-- Witness: `dvd_five` at `a := 2`, `b := 4`, `c := 8`, `d := 16`, `e := 32`; `decide` proves
each link. -/
theorem dvd_five_witness : 2 ∣ 32 :=
  dvd_five 2 4 8 16 32 (by decide) (by decide) (by decide) (by decide)

/-- Witness: `dvd_self_and_chain` at `a := 2`, `b := 4`, `c := 8`. -/
theorem dvd_self_and_chain_witness : 2 ∣ 2 ∧ 2 ∣ 8 :=
  dvd_self_and_chain 2 4 8 (by decide) (by decide)

/-- Witness: `dvd_four` at `a := 2`, `b := 4`, `c := 8`, `d := 16`. -/
theorem dvd_four_witness : 2 ∣ 16 :=
  dvd_four 2 4 8 16 (by decide) (by decide) (by decide)

end ChainAsTerm
