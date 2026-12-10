-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.Push
/-!
# PushNegRetired
Lesson 42-04, math lens: `push_neg`, the tactic most Mathlib tutorials and many AI answers use to
move a `¬` inward. On the course's pinned Mathlib it still works. What does Lean add, and what
does it suggest?
-/
namespace PushNegRetired

/--
warning: `push_neg` has been deprecated. Prefer using `push Not` instead.
If you'd rather continue using `push_neg` in your project, you can implement it as follows:
```
open Lean.Parser.Tactic in
macro "push_neg" cfg:optConfig loc:(location)? : tactic =>
  `(tactic| push $cfg:optConfig Not $[$loc]?)
```
-/
#guard_msgs in
example (p : Nat → Prop) (h : ¬ ∀ n, p n) : ∃ n, ¬ p n := by
  push_neg at h
  exact h

/-- The current spelling: no message. -/
example (p : Nat → Prop) (h : ¬ ∀ n, p n) : ∃ n, ¬ p n := by
  push Not at h
  exact h

end PushNegRetired
