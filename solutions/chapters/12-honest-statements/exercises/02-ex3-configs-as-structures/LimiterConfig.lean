-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LimiterConfig
Stretch exercise for lesson 12-02. The rate limiter's rules move into the type: a configuration is
a structure whose fields are the two numbers and a proof of each rule. A value of the structure
must carry all three proofs, so the question "can the rules all hold?" becomes "does the structure
have any value at all?"
-/
namespace LimiterConfig

/-- The original rules as a structure: a rate, a burst, and a proof of each rule, with the cap
at 80. -/
structure BadLimiterConfig where
  rate : Nat
  burst : Nat
  hMin : 50 ≤ rate
  hBurst : 2 * rate ≤ burst
  hCap : burst ≤ 80

/-- The fixed rules: the same fields, with the cap at 500. -/
structure GoodLimiterConfig where
  rate : Nat
  burst : Nat
  hMin : 50 ≤ rate
  hBurst : 2 * rate ≤ burst
  hCap : burst ≤ 500

-- >>> GAP g1 (stretch): take the three proof fields out of `cfg`, then find the clash.
theorem bad_config_empty (cfg : BadLimiterConfig) : False := by
  have hMin := cfg.hMin
  have hBurst := cfg.hBurst
  have hCap := cfg.hCap
  omega
-- <<< GAP g1

-- >>> GAP g2 (stretch): build one configuration, with room to spare between twice the rate and the burst.
theorem good_config_exists : ∃ cfg : GoodLimiterConfig, 2 * cfg.rate < cfg.burst := by
  exact ⟨⟨50, 120, by decide, by decide, by decide⟩, by decide⟩
-- <<< GAP g2

end LimiterConfig
