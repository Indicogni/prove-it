-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DefaultLevel
Lesson 43-04: four productions in a small category `shape`, three of them written without a
level, used in a slot that asks for level `max` (after `!`) and in one that asks for less (after
`?`). Which ones fit where? The sidecar `DefaultLevel.check.toml` records what Lean reports.
-/
namespace DefaultLevel

declare_syntax_cat shape
syntax num : shape
syntax "<" num ">" : shape
syntax:lead "#" num : shape
syntax:max "@" num : shape
syntax:max "!" shape:max : shape
syntax:max "?" shape:lead : shape
syntax "[shape| " shape "]" : term

macro_rules
  | `([shape| $n:num]) => `($n)
  | `([shape| < $n:num >]) => `($n)
  | `([shape| # $n:num]) => `($n)
  | `([shape| @ $n:num]) => `($n)
  | `([shape| ! $s]) => `([shape| $s] + 1)
  | `([shape| ? $s]) => `([shape| $s] + 2)

/-- info: 5 + 2 : Nat -/
#guard_msgs in
#check [shape| ? 5]
/-- info: 5 + 2 : Nat -/
#guard_msgs in
#check [shape| ? # 5]
/-- info: 5 + 1 : Nat -/
#guard_msgs in
#check [shape| ! < 5 >]
/-- info: 5 + 1 : Nat -/
#guard_msgs in
#check [shape| ! @ 5]
#check [shape| ! 5]
#check [shape| ! # 5]

end DefaultLevel
