-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EitherSlots
Planted `either` item (AUTHORING §7.8): two pairs, each a statement and its negation, and one
ordinary locked theorem. The learner proves one slot of each pair and leaves the other as shipped.
-/
namespace EitherSlots

theorem swap_holds : ∀ p q : Prop, p ∧ q → q ∧ p := by
  -- >>> GAP g1 (core): prove it, or leave it as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g1

theorem swap_holds_neg : ¬ ∀ p q : Prop, p ∧ q → q ∧ p := by
  -- >>> GAP g2 (core): refute it, or leave it as shipped and prove the statement above.
  intro h
  exact absurd h (fun hn => hn (fun p q hpq => ⟨hpq.2, hpq.1⟩))
  -- <<< GAP g2

theorem left_of_or : ∀ p q : Prop, p ∨ q → p := by
  -- >>> GAP g3 (core): prove it, or leave it as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g3

theorem left_of_or_neg : ¬ ∀ p q : Prop, p ∨ q → p := by
  -- >>> GAP g4 (core): refute it, or leave it as shipped and prove the statement above.
  intro h
  exact h False (False → False) (Or.inr (fun hf => hf))
  -- <<< GAP g4

theorem and_self_of (p : Prop) (hp : p) : p ∧ p := by
  -- >>> GAP g5 (core): build the pair.
  exact ⟨hp, hp⟩
  -- <<< GAP g5

end EitherSlots
