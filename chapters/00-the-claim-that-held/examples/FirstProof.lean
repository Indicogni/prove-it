-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# FirstProof
Lesson 00-03: a three-step proof that "p and q" gives "q and p", for any two statements `p` and
`q`. Step through it to watch what you may assume and what you must show change at each line.
Read-only: the three tactics are taught in 04-03, 05-01 and 03-02; here you read them.
-/
namespace FirstProof

/-- If `p` and `q` both hold, then `q` and `p` both hold. -/
theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by
  intro h -- @at s1
  obtain ⟨hp, hq⟩ := h -- @at s2
  exact ⟨hq, hp⟩ -- @at s3

end FirstProof
