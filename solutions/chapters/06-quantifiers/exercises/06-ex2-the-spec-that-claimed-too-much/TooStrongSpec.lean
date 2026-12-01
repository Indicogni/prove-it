-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TooStrongSpec
Core exercise (code) for lesson 06-06. A gateway gives each request a timeout from its cost. A
teammate wrote two claims about the rule. For each claim, prove it or refute it: prove exactly
one slot of each pair. The file models the arithmetic only: no clock, no network, no gateway.
-/
namespace TooStrongSpec

/-- The timeout, in milliseconds, for a request that costs `r` milliseconds: the cost plus a
100 ms margin, but never more than 1000 ms. -/
def timeoutFor (r : Nat) : Nat := if r ≤ 900 then r + 100 else 1000

/-- Claim 1: every request is covered, that is, its cost is at most its timeout. -/
theorem always_covered : ∀ r : Nat, r ≤ timeoutFor r := by
  -- >>> GAP g1 (core): prove claim 1, or leave this slot as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g1

/-- Claim 1, negated. -/
theorem always_covered_neg : ¬ ∀ r : Nat, r ≤ timeoutFor r := by
  -- >>> GAP g2 (core): refute claim 1, or leave this slot as shipped and prove it above.
  intro h
  exact absurd (h 2000) (by decide)
  -- <<< GAP g2

/-- Claim 2: some request gets the full 1000 ms. -/
theorem cap_reached : ∃ r : Nat, timeoutFor r = 1000 := by
  -- >>> GAP g3 (core): prove claim 2, or leave this slot as shipped and refute it below.
  exact ⟨900, by decide⟩
  -- <<< GAP g3

/-- Claim 2, negated. -/
theorem cap_reached_neg : ¬ ∃ r : Nat, timeoutFor r = 1000 := by
  -- >>> GAP g4 (core): refute claim 2, or leave this slot as shipped and prove it above.
  sorry -- GAP
  -- <<< GAP g4

end TooStrongSpec
