-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# OmegaNeedsTheFact
Lesson 32-01: the seniors inside the adults, with `omega` called right after `intro a ha`. The
hypothesis `ha` is a membership and the goal is a membership. What does `omega` find to work with?
-/
namespace OmegaNeedsTheFact

/-- An account record: a numeric id and an age in years. -/
structure Account where
  id : ℕ
  age : ℕ

/--
error: omega could not prove the goal:
No usable constraints found. You may need to unfold definitions so `omega` can see linear arithmetic facts about `Nat` and `Int`, which may also involve multiplication, division, and modular remainder by constants.
-/
#guard_msgs in
example : {a : Account | 65 ≤ a.age} ⊆ {a | 18 ≤ a.age} := by
  intro a ha
  omega

end OmegaNeedsTheFact
