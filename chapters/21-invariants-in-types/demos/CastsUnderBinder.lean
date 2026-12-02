-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CastsUnderBinder
Lesson 21-03. A monitoring API reports every queue's length as a signed `Int`, and `h` says each
reported length is below the capacity. The goal says the same about the lengths as natural
numbers. `omega` reads casts between `Nat` and `Int`. Does it reach inside a `∀`? Does
`exact_mod_cast`?
-/
namespace CastsUnderBinder

/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  b ≥ 0
  a ≥ 0
  a - b ≥ 0
where
 a := ↑x
 b := ↑cap
-/
#guard_msgs in
theorem lengths_below_omega (lengths : List Nat) (cap : Nat)
    (h : ∀ x ∈ lengths, (x : Int) < (cap : Int)) : ∀ x ∈ lengths, x < cap := by
  omega

theorem lengths_below (lengths : List Nat) (cap : Nat)
    (h : ∀ x ∈ lengths, (x : Int) < (cap : Int)) : ∀ x ∈ lengths, x < cap := by
  exact_mod_cast h

end CastsUnderBinder
