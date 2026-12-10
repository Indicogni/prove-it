-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ScopedNotation
Lesson 43-05: a notation declared `scoped` inside a namespace. Where can `≺` be used: outside
the namespace, after `open Clock in`, inside a section that opens `Clock`, and after that
section ends? The sidecar `ScopedNotation.check.toml` records what Lean reports.
-/
namespace ScopedNotation

namespace Clock
/-- One hour comes before another. -/
def Before (a b : Nat) : Prop := a < b
scoped infix:50 " ≺ " => Before
end Clock

#check (1 ≺ 2)

/-- info: 1 ≺ 2 : Prop -/
#guard_msgs in
open Clock in
#check (1 ≺ 2)

section
open Clock
/-- info: 1 ≺ 2 : Prop -/
#guard_msgs in
#check (1 ≺ 2)
end

#check (1 ≺ 2)

end ScopedNotation
