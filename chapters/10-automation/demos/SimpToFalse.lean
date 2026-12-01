-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpToFalse
Lesson 10-05. The claim `n = n + 1` is false for every `n`. `simp` rewrites it as far as it can,
and what is left is `False`: a residue of `False` with no hypothesis to contradict means the
statement cannot be proved as written. The sidecar expects the unsolved goal.
-/
namespace SimpToFalse

theorem self_eq_succ (n : Nat) : n = n + 1 := by
  simp

end SimpToFalse
