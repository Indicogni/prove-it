-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LimiterWitnessFails
A witness for the rate limiter's rules: one rate and one burst that satisfy all three at once.
The attempt picks the smallest rate the rules allow and twice that as the burst. What does Lean
say about it?
-/
namespace LimiterWitnessFails

theorem limiter_witness :
    ∃ rate burst : Nat, 50 ≤ rate ∧ 2 * rate ≤ burst ∧ burst ≤ 80 :=
  ⟨50, 100, by decide⟩

end LimiterWitnessFails
