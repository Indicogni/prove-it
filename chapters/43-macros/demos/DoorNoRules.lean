-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DoorNoRules
Lesson 43-04: a syntax category `formula` with one production, numerals, and a door
`[prop| …]` from `term` into it, and no `macro_rules` at all. What does `#check [prop| 0]`
report? Output pinned with `#guard_msgs`.
-/
namespace DoorNoRules

declare_syntax_cat formula
syntax:max num : formula
syntax "[prop| " formula "]" : term

/--
error: elaboration function for `DoorNoRules.«term[prop|_]»` has not been implemented
  [prop| 0]
-/
#guard_msgs in
#check [prop| 0]

end DoorNoRules
