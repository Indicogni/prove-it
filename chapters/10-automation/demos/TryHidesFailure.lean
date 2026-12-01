-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TryHidesFailure
Lesson 10-04. `try t` runs `t` and carries on even when `t` fails. Here the `simp only` line
names a lemma that matches nothing in the goal, so it fails, and `try` hides that failure. The
next line, `omega`, then fails on a goal the `simp only` line was meant to change. The sidecar
expects omega's error.
-/
namespace TryHidesFailure

theorem length_append_comm (xs ys : List Nat) : (xs ++ ys).length = ys.length + xs.length := by
  try simp only [List.length_cons]
  omega

end TryHidesFailure
