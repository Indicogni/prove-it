-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisibilityLinks
Core 03-04-ex2m (math variant). Divisibility on `Nat` with the two library facts of lesson
03-04: a chain of three links, and a number that divides itself and one more number.
Nothing here is about `Int`.
-/
namespace DivisibilityLinks

/-- A chain of three links: if `a ∣ b`, `b ∣ c` and `c ∣ d`, then `a ∣ d`. The three links
arrive as arrows, so the proof is a function of three proofs. -/
theorem three_links (a b c d : Nat) : a ∣ b → b ∣ c → c ∣ d → a ∣ d := by
  -- >>> GAP g1 (core): exact fun with three names, then chain the links twice.
  exact fun h1 h2 h3 => Nat.dvd_trans (Nat.dvd_trans h1 h2) h3
  -- <<< GAP g1

/-- If `a` divides `b`, then `a` divides itself and `a` divides `b`. -/
theorem self_and_link (a b : Nat) (hab : a ∣ b) : a ∣ a ∧ a ∣ b := by
  -- >>> GAP g2 (core): exact and the pair of both facts, in one step.
  exact ⟨Nat.dvd_refl a, hab⟩
  -- <<< GAP g2

/-- Witness for `three_links`: the theorem itself at `3`, `6`, `12` and `24`. -/
theorem three_links_witness : 3 ∣ 24 :=
  three_links 3 6 12 24 (by decide) (by decide) (by decide)

/-- Witness for `self_and_link`: the theorem itself at `a := 7`, `b := 21`. -/
theorem self_and_link_witness : 7 ∣ 7 ∧ 7 ∣ 21 :=
  self_and_link 7 21 (by decide)

end DivisibilityLinks
