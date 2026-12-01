-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpNoProgress
Lesson 10-01. `a ∣ a * b` is true for every `a` and `b`, and the core library proves it, but no
lemma in the default simp set rewrites this goal, so `simp` changes nothing and says so.
`simp` rewrites with the lemmas in its set; it does not search for a proof. The second example
asks whether the default simp set can swap the two sides of a sum.
-/
namespace SimpNoProgress

/-- error: `simp` made no progress -/
#guard_msgs in
example (a b : Nat) : a ∣ a * b := by
  simp

/-- The library lemma, used by name. -/
example (a b : Nat) : a ∣ a * b := Nat.dvd_mul_right a b

-- Is a lemma that swaps the two sides of a sum in the default simp set?
/-- error: `simp` made no progress -/
#guard_msgs in
example (a b : Nat) : a + b = b + a := by
  simp

end SimpNoProgress
