-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.Coset.Card
import Mathlib.Algebra.Group.Subgroup.ZPowers.Basic
import Mathlib.Algebra.Group.Subgroup.Finite
import Mathlib.Data.Nat.Prime.Defs

/-!
# OnlyTwoSubgroups
Core exercise for lesson 36-05: a group of prime size has exactly two subgroups, the trivial one
and the whole group. The main statement is written; the middle statement of its blueprint is
yours. What does Lagrange's theorem say about the size of a subgroup here, and which numbers
divide a prime? Mathlib's own version of this theorem is not imported: the argument is yours.
-/
namespace OnlyTwoSubgroups

-- >>> GAP helpers (core): state and prove `card_one_or_p` here (the README describes it).
/-- The middle node: a subgroup of a group of prime size `p` has size 1 or `p`. -/
theorem card_one_or_p {G : Type} [Group G] {p : ℕ} (hp : p.Prime) (h : Nat.card G = p)
    (H : Subgroup G) : Nat.card H = 1 ∨ Nat.card H = p :=
  hp.eq_one_or_self_of_dvd _ (h ▸ Subgroup.card_subgroup_dvd_card H)
-- <<< GAP helpers

/-- In a group of prime size, every subgroup is the trivial subgroup or the whole group. -/
theorem eq_bot_or_eq_top {G : Type} [Group G] {p : ℕ} (hp : p.Prime) (h : Nat.card G = p)
    (H : Subgroup G) : H = ⊥ ∨ H = ⊤ := by
  -- >>> GAP g1 (core): use card_one_or_p, then turn each size into a subgroup.
  have : Finite G := Nat.finite_of_card_ne_zero (by rw [h]; exact hp.ne_zero)
  rcases card_one_or_p hp h H with h1 | hp'
  · left
    exact Subgroup.eq_bot_of_card_eq H h1
  · right
    exact Subgroup.eq_top_of_card_eq H (by rw [hp', h])
  -- <<< GAP g1

/-- `eq_bot_or_eq_top` applied to the remainders modulo 3, written as a group with `*`: a group
of prime size exists, so the hypotheses can hold together. -/
theorem eq_bot_or_eq_top_witness (H : Subgroup (Multiplicative (ZMod 3))) : H = ⊥ ∨ H = ⊤ :=
  eq_bot_or_eq_top (G := Multiplicative (ZMod 3)) Nat.prime_three (Nat.card_zmod 3) H

end OnlyTwoSubgroups
