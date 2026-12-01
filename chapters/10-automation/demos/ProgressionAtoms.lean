-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ProgressionAtoms
Lesson 10-03. Each step of `f` adds 2, so three steps add 6. Specialising the rule three times
gives three equations, but they mention `f (0 + 1)` where the goal mentions `f 1`. `omega` does
not compute inside the argument of `f`, so to it those are different atoms, and it fails (pinned
with `#guard_msgs`). `simp at h1 h2 h3` rewrites `0 + 1` to `1` first, and then `omega` closes
the goal. `grind` knows that `0 + 1` and `1` are equal, so `f (0 + 1)` and `f 1` land in the
same bucket, and it closes the goal from the rule alone.
-/
namespace ProgressionAtoms

/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  d ≥ 0
  c ≥ 0
  b ≥ 0
  a ≥ 0
  a - d ≥ -5
where
 a := ↑(f 0)
 b := ↑(f 1)
 c := ↑(f 2)
 d := ↑(f 3)
-/
#guard_msgs in
example (f : Nat → Nat) (hf : ∀ n, f (n + 1) = f n + 2) : f 3 = f 0 + 6 := by
  have h1 := hf 0
  have h2 := hf 1
  have h3 := hf 2
  omega

theorem three_steps_simp (f : Nat → Nat) (hf : ∀ n, f (n + 1) = f n + 2) : f 3 = f 0 + 6 := by
  have h1 := hf 0
  have h2 := hf 1
  have h3 := hf 2
  simp at h1 h2 h3 -- @at p1
  omega

theorem three_steps (f : Nat → Nat) (hf : ∀ n, f (n + 1) = f n + 2) : f 3 = f 0 + 6 := by
  grind

end ProgressionAtoms
