-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.Coset.Card

/-!
# FintypeCardLagrange
Lesson 36-04: a teammate states Lagrange's theorem for a finite group with `Fintype.card`, the
size of a type that carries a list of its elements, and hands the proof to Mathlib's
`Subgroup.card_subgroup_dvd_card`. Where does Lean stop, and what is it missing?
-/
namespace FintypeCardLagrange

theorem lagrange {G : Type} [Group G] [Fintype G] (H : Subgroup G) :
    Fintype.card H ∣ Fintype.card G :=
  Subgroup.card_subgroup_dvd_card H

end FintypeCardLagrange
