-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Divides
Core 98-01-ex2m. Fixture for the site generator: a starter whose browser version the site links.
-/
namespace Divides

theorem either_divides (a b c : Nat) : a ∣ c ∨ b ∣ c → b ∣ c ∨ a ∣ c := by
  -- >>> GAP g1 (core): split the hypothesis and pick a side in each case.
  sorry -- GAP
  -- <<< GAP g1

end Divides
