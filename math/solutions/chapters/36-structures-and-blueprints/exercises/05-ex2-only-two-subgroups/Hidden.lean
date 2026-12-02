-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace OnlyTwoSubgroups.Hidden
open OnlyTwoSubgroups

/-- Your `card_one_or_p`, applied with the main statement's hypotheses, in their order. -/
-- @lesson 36-05
theorem card_one_or_p_check {G : Type} [Group G] {p : ℕ} (hp : p.Prime) (h : Nat.card G = p)
    (H : Subgroup G) : Nat.card H = 1 ∨ Nat.card H = p :=
  card_one_or_p hp h H

end OnlyTwoSubgroups.Hidden
