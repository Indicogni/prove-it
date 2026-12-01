-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LimitShadow
Core item for lesson 06-02, code lens. A teammate meant "every request within the limit is
within 100 ms" and wrote a statement whose `∀` reused the name of the parameter `limit`
(`demos/LimitHid.lean`). Refute what the inner statement says, then prove what was meant. A
request is its cost in milliseconds, a `Nat`; nothing here runs a request.
-/
namespace LimitShadow

/-- The teammate's inner statement, read on its own: every number is at most 100. It is false. -/
theorem every_number_under_100_false : ¬ ∀ limit : Nat, limit ≤ 100 := by
  intro hall
  -- >>> GAP g1 (core): reach False from hall.
  exact absurd (hall 101) (by decide)
  -- <<< GAP g1

/-- What the teammate meant: under a limit of at most 100, every request `r` within the limit is
within 100. -/
theorem requests_under_limit (limit : Nat) (h : limit ≤ 100) :
    ∀ r : Nat, r ≤ limit → r ≤ 100 := by
  -- >>> GAP g2 (core): introduce the request and its bound under fresh names, then chain the bounds.
  intro r hr
  exact Nat.le_trans hr h
  -- <<< GAP g2

/-- Witness: `requests_under_limit` at a limit of 50, with one `decide` for its hypothesis. -/
theorem requests_under_limit_witness : ∀ r : Nat, r ≤ 50 → r ≤ 100 :=
  requests_under_limit 50 (by decide)

end LimitShadow
