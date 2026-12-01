-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DividesCandidates
Three candidate definitions of "`a` divides `b`", each written without `∣`, and each tested
against a case whose answer you know. Which known case does each candidate get wrong?
-/
namespace DividesCandidates

/-- Candidate: `b` is a positive multiple of `a`. -/
def DividesPos (a b : Nat) : Prop := ∃ k, 0 < k ∧ b = a * k

/-- Candidate: `a` is a multiple of `b`. -/
def DividesRev (a b : Nat) : Prop := ∃ k, a = b * k

/-- Candidate: the test cases, listed. -/
def DividesListed (a b : Nat) : Prop := (a = 3 ∧ b = 12) ∨ b = 0

/-- 3 divides 0, and `DividesPos` says it does not. -/
theorem pos_rejects_zero : ¬ DividesPos 3 0 := by
  unfold DividesPos
  intro h
  obtain ⟨k, hk0, hk⟩ := h
  omega

/-- 12 does not divide 3, and `DividesRev` says it does. -/
theorem rev_accepts_reversed : DividesRev 12 3 := by
  unfold DividesRev
  exists 4

/-- 2 divides 2 * 1, and `DividesListed` says it does not: no list covers a family. -/
theorem listed_misses_family : ¬ ∀ a k : Nat, DividesListed a (a * k) := by
  intro h
  have h21 := h 2 1
  unfold DividesListed at h21
  omega

/-- Lean's own divisibility: does 0 divide 0? -/
theorem zero_dvd_zero : (0 : Nat) ∣ 0 := by
  decide

end DividesCandidates
