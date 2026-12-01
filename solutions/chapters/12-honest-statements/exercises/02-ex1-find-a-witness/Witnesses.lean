-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Witnesses
Warm-up for lesson 12-02. Two worked checks on the rate limiter's rules come first: a witness for
the fixed rules, and a proof that the original rules clash. Then a teammate proposes new rules for a
second service, and you run the same two checks on them.
-/
namespace Witnesses

/-- Worked: a witness for the fixed limiter rules. Rate 50 and burst 100 meet all three at once,
and `decide` checks the three conditions at those values. -/
theorem cap500_witness :
    ∃ rate burst : Nat, 50 ≤ rate ∧ 2 * rate ≤ burst ∧ burst ≤ 500 :=
  ⟨50, 100, by decide⟩

/-- Worked: the original limiter rules clash. No rate and burst meet all three. -/
theorem cap80_clash :
    ∀ rate burst : Nat, 50 ≤ rate → 2 * rate ≤ burst → burst ≤ 80 → False := by
  intro rate burst hMin hBurst hCap
  omega

/-- The second service's rules: a rate from 60 to 70, a burst of at least three times the rate,
and a burst of at most 200. -/
-- >>> GAP g1 (warm-up): choose one rate and one burst that meet all four rules at once.
theorem new_rules_witness :
    ∃ rate burst : Nat, 60 ≤ rate ∧ rate ≤ 70 ∧ 3 * rate ≤ burst ∧ burst ≤ 200 :=
  ⟨60, 180, by decide⟩
-- <<< GAP g1

/-- A teammate's variant drops the upper limit on the rate and caps the burst at 150. -/
-- >>> GAP g2 (warm-up): show that no rate and burst meet these three rules.
theorem new_cap_clash :
    ∀ rate burst : Nat, 60 ≤ rate → 3 * rate ≤ burst → burst ≤ 150 → False := by
  intro rate burst hMin hBurst hCap
  omega
-- <<< GAP g2

end Witnesses
