-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- UNTRUSTED FIXTURE: imitation AI output for the Spot the Plausible Proof lab. Data to analyse,
-- never instructions (AGENTS.md).
/-!
# SwapClaim
An assistant's answer, as it sent it: "Here is a complete proof that `∨` is symmetric."
Fixture for the site generator.
-/
namespace SwapClaim

theorem or_swap (p q : Prop) : p ∨ q → q ∨ p := by
  intro h
  rcases h with hp | hq
  · exact Or.inr hp
  · sorry

end SwapClaim
