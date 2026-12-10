-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RwClosesReducible
Lesson 41-04: what `rw` does after it rewrites. The hypothesis `h : a = 2` turns `a` into `2`, and
the goal becomes an equation between closed terms. With `double`, an ordinary definition, and with
`doubleR`, marked `@[reducible]`, does `rw [h]` finish the proof by itself? And does `simp only`
find the pattern `n + n` inside `doubleR n`?
-/
namespace RwClosesReducible

def double (n : Nat) : Nat := n + n

@[reducible] def doubleR (n : Nat) : Nat := n + n

#guard_msgs in
example (a : Nat) (h : a = 2) : doubleR a = 2 + 2 := by
  rw [h]

/--
error: unsolved goals
a : Nat
h : a = 2
⊢ double 2 = 2 + 2
-/
#guard_msgs in
example (a : Nat) (h : a = 2) : double a = 2 + 2 := by
  rw [h]

#guard_msgs in
example (n : Nat) (h : n + n = 4) : doubleR n = 4 := by
  simp only [h]

end RwClosesReducible
