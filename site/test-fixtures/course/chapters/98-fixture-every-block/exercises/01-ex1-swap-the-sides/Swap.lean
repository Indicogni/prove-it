-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Swap
Warm-up 98-01-ex1. Fixture for the site generator: a starter whose browser version the site links.
-/
namespace Swap

theorem or_swap (p q : Prop) : p ∨ q → q ∨ p := by
  intro h
  rcases h with hp | hq
  · right
    exact hp
  -- >>> GAP g1 (warm-up): the second case.
  · sorry -- GAP
  -- <<< GAP g1

end Swap
