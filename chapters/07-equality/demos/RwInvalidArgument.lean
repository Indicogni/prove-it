-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RwInvalidArgument
`rw` replaces one side of an equation by the other. Here it is handed `h : a ≤ b`, which says
that `a` is at most `b`. What does Lean answer?

The second attempt hands `rw` a true equation, `Nat.one_mul : 1 * n = n`, used from right to left
with `←`. With the arrow, the pattern is the rule's right side. What is that pattern here, and
what would it match?
-/
namespace RwInvalidArgument

/--
error: Invalid rewrite argument: Expected an equality or iff proof or definition name, but `h` is a proof of
  a ≤ b
-/
#guard_msgs in
example (a b : Nat) (h : a ≤ b) : a + 0 ≤ b := by
  rw [h]

/--
error: Invalid rewrite argument: The pattern to be substituted is a metavariable (`?n`) in this equality
  ?n = 1 * ?n
-/
#guard_msgs in
example (k : Nat) : k * 1 = 1 * k := by
  rw [← Nat.one_mul]

end RwInvalidArgument
