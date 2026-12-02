-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NoMathlibNoUse
Lesson 30-01: two proofs copied from a forum post into a file that does not import Mathlib, like
every file of chapters 00 to 12. Both proofs work in a Mathlib file. What does Lean say here, and
on which line?
-/
namespace NoMathlibNoUse

example : ∃ n : Nat, 3 < n := by
  use 4

example (p : Prop) (hp : p) : ¬¬p := by
  by_contra h
  exact h hp

end NoMathlibNoUse
