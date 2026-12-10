-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PredBelow
An English claim about integers, and the Lean statement an agent wrote for it over the natural
numbers. Both are kept as definitions, so that this file can test each statement instead of
taking it on trust. Is the English claim true? Is the agent's statement true at every value?
-/
namespace PredBelow

/-- The English: "every integer is larger than the integer before it", that is, `x - 1 < x`. -/
def EnglishClaim : Prop := ∀ x : Int, x - 1 < x

/-- The agent's statement, as it wrote it. -/
def AgentClaim : Prop := ∀ x : Nat, x - 1 < x

/-- The English claim holds for every integer. -/
theorem englishClaim_holds : EnglishClaim := by
  intro x
  omega

/-- The kill: the agent's statement is false at 0. -/
theorem agentClaim_false : ¬ AgentClaim := by
  intro h
  have h0 := h 0
  revert h0
  decide

end PredBelow
