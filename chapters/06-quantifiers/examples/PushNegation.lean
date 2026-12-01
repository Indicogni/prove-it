-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PushNegation
Lesson 06-06's lab file. The chapter hook's statement B, `∃ m, ∀ n, m > n`, is false. Here its
negation is written with `¬` moved all the way in, proved, and then used to refute B. The file
is about natural numbers only.
-/
namespace PushNegation

/-- B's negation with `¬` moved in: whatever bound `m` you name, some `n` is not below it.
For a given `m`, which `n` would you pick? -/
theorem every_bound_fails : ∀ m : Nat, ∃ n : Nat, ¬ m > n := by
  intro m -- @at s1 -- @safe
  exact ⟨m, Nat.lt_irrefl m⟩ -- @at s2 -- @safe

/-- B refuted again, this time from the moved-in form. After B's box is open, what does
`every_bound_fails` say about the `m` inside it? -/
theorem no_largest_from_push : ¬ ∃ m : Nat, ∀ n : Nat, m > n := by
  rintro ⟨m, hm⟩ -- @at s3 -- @safe
  obtain ⟨n, hn⟩ := every_bound_fails m -- @at s4 -- @safe
  exact hn (hm n) -- @at s5 -- @safe

end PushNegation
