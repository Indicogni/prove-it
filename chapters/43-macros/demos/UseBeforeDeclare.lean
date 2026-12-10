-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# UseBeforeDeclare
Lesson 43-01: a notation `≡₅` ("congruent mod 5") used inside a `#check` on one line and declared
on the next, then used in the same `#check` after its declaration. The sidecar `UseBeforeDeclare.check.toml` records what
Lean reports, and on which line.
-/
namespace UseBeforeDeclare

#check (8 ≡₅ 3)

notation:50 a " ≡₅ " b => a % 5 = b % 5

/-- info: 8 % 5 = 3 % 5 : Prop -/
#guard_msgs in
#check (8 ≡₅ 3)

end UseBeforeDeclare
