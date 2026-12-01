-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpTrace
Lesson 10-01. `simp?` runs `simp` and prints the `simp only` call that repeats it: every lemma
`simp` used, by name. Each suggestion below is pinned with `#guard_msgs`, so a lesson can quote
it and a toolchain change that alters it fails `./prove dev facts --check`.
-/
namespace SimpTrace

/-! ## A retry log: one more entry -/

/--
info: Try this:
  [apply] simp only [List.length_append, List.length_cons, List.length_nil, Nat.zero_add, Nat.add_left_cancel_iff]
-/
#guard_msgs in
example (log : List Nat) (e : Nat) : (log ++ [e]).length = log.length + 1 := by
  simp?

/-- The same goal by hand: two rewrites, each with a lemma you name. -/
example (log : List Nat) (e : Nat) : (log ++ [e]).length = log.length + 1 := by
  rw [List.length_append, List.length_singleton]

/-! ## Two logs joined -/

/--
info: Try this:
  [apply] simp only [List.length_append, Nat.add_left_cancel_iff]
-/
#guard_msgs in
example (xs ys : List Nat) : (xs ++ ys).length = xs.length + ys.length := by
  simp?

/-- The suggestion shrunk by one lemma still closes the goal. -/
example (xs ys : List Nat) : (xs ++ ys).length = xs.length + ys.length := by
  simp only [List.length_append]

/-! ## gcd with 0, and gcd with a multiple -/

/--
info: Try this:
  [apply] simp only [Nat.gcd_zero_right, Nat.gcd_zero_left, and_self]
-/
#guard_msgs in
example (a : Nat) : Nat.gcd a 0 = a ∧ Nat.gcd 0 a = a := by
  simp?

/--
info: Try this:
  [apply] simp only [Nat.gcd_mul_right_right]
-/
#guard_msgs in
example (a b : Nat) : Nat.gcd a (a * b) = a := by
  simp?

end SimpTrace
