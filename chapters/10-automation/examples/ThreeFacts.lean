-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ThreeFacts
Lesson 10-04's math example: three facts of three different shapes in one statement. The
statement is split into three goals, then closed twice: once by one line that offers three
closers to every goal, once by one closer per goal. Which closer closes which goal?
-/
namespace ThreeFacts

/-- 7 divides 91; every natural number leaves remainder 0 or 1 when divided by 2; and the gcd of
`a` and 0 is `a`. -/
theorem three_facts (n a : Nat) : 7 ∣ 91 ∧ (n % 2 = 0 ∨ n % 2 = 1) ∧ Nat.gcd a 0 = a := by
  refine ⟨?_, ?_, ?_⟩ -- @at t1
  all_goals first | decide | omega | simp -- @at t2

/-- The same statement, one closer per goal. Does each closer match the shape of its goal? -/
theorem three_facts_by_hand (n a : Nat) :
    7 ∣ 91 ∧ (n % 2 = 0 ∨ n % 2 = 1) ∧ Nat.gcd a 0 = a := by
  refine ⟨?_, ?_, ?_⟩ -- @at h1
  · decide -- @at h2
  · omega -- @at h3
  · simp -- @at h4

end ThreeFacts
