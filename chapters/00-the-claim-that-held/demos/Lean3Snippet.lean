-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# Lean3Snippet
Lesson 00-05: a proof of the swap from lesson 00-03, written for Lean 3, the version before the
one this course uses. Proofs like it are still common in old web pages and in some assistants'
answers. Does Lean 4 accept it? If not, what do its messages complain about? Read-only.
-/
namespace Lean3Snippet

theorem and_swap (p q : Prop) : p ∧ q → q ∧ p :=
begin
  intro h,
  cases h with hp hq,
  exact ⟨hq, hp⟩
end

end Lean3Snippet
