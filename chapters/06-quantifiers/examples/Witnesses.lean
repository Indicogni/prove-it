-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Witnesses
Lesson 06-04's worked example: three ways to prove that some number is above 3, then the
chapter's opening statement A, that above every number there is another. Which steps choose a
witness, which leave it open, and what fills a witness that nobody typed? The last theorem asks
whether the three hypotheses of the edit rule (05-02), checked in 05-05, can hold at once,
written as an `∃`.
-/
namespace Witnesses

/-- Some number is above 3. Name one. -/
theorem above_three : ∃ n : Nat, 3 < n := by
  exists 4 -- @at s1 -- @choice

/-- The same statement, proved by one pair: a witness and a proof about it. -/
theorem above_three_pair : ∃ n : Nat, 3 < n := ⟨4, by decide⟩

/-- The same statement again, with the witness left as a hole. What fills the hole? -/
theorem above_three_hole : ∃ n : Nat, 3 < n := by
  refine ⟨?_, ?_⟩ -- @at h1 -- @safe
  case refine_2 => exact Nat.lt_add_one 3 -- @at h2 -- @safe

/-- Statement A of the chapter: every number has a number above it. Which `m`, for which `n`? -/
theorem above_every : ∀ n : Nat, ∃ m, m > n := by
  intro n -- @at a1 -- @safe
  exact ⟨n + 1, Nat.lt_add_one n⟩ -- @at a2 -- @safe

/-- The edit rule of 05-02 has three hypotheses. Can all three hold at once? Name the roles. -/
theorem edit_rule_can_apply : ∃ owner editor canEdit : Prop,
    (owner → canEdit) ∧ (editor → canEdit) ∧ (owner ∨ editor) :=
  ⟨True, False, True, by decide⟩

end Witnesses
