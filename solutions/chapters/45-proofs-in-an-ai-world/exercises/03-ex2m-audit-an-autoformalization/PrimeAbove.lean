-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrimeAbove
Core 45-03-ex2m (math). An English statement, Euclid's theorem in one of its forms, and the Lean
statement an agent wrote for it, copied from `audit/Euclid.lean` and kept here as a definition, so
that this file can talk about the statement without proving it. Does the agent's statement say what
the English says?
-/
namespace PrimeAbove

/-- `p` is prime: it is at least 2, and its only divisors are 1 and `p`. -/
def IsPrime (p : Nat) : Prop := 2 ≤ p ∧ ∀ d, d ∣ p → d = 1 ∨ d = p

/-- The English, as the team wrote it: "for every natural number n there is a prime larger than
n". -/
def EnglishClaim : Prop := ∀ n : Nat, ∃ p : Nat, IsPrime p ∧ n < p

/-- The agent's statement, copied unchanged from its reply. -/
def AgentClaim : Prop := ∃ p : Nat, IsPrime p ∧ ∀ n : Nat, n < p

/-- The kill: the agent's statement is false. -/
theorem agentClaim_false : ¬ AgentClaim := by
  -- >>> GAP g1 (core): take the prime the agent's statement promises, and find an n it fails for.
  intro ⟨p, _, hp⟩
  have h := hp p
  omega
  -- <<< GAP g1

end PrimeAbove
