-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Mathlib
/-!
# PushNegRetired
Lesson 30-01: a tactic name that most web pages and many assistants still write, run on this
course's Mathlib. Does it work, fail, or do something in between? Read-only: the course writes
the other spelling.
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
example (x : ℝ) (h : ¬(x ≤ 0)) : 0 < x := by
  push_neg at h
  exact h

example (x : ℝ) (h : ¬(x ≤ 0)) : 0 < x := by
  push Not at h
  exact h

end PushNegRetired
