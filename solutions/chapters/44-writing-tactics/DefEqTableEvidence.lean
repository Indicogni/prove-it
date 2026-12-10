-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DefEqTableEvidence
Maintainer evidence for the protected answers of 44-02-st (`exercises/02-st-what-rfl-would-say/ANSWERS.toml` and its `EXPLAIN.md`).
Not a learner file. `rfl` agrees with the first two lines of `demos/DefEqTable.lean`: it proves
the list length and refuses `2 * n = n + n`, which `omega` proves.
-/
namespace DefEqTableEvidence

example : [1, 2].length = 2 := rfl

/--
error: Type mismatch
  rfl
has type
  ?m.13 = ?m.13
but is expected to have type
  2 * n = n + n
-/
#guard_msgs in
example (n : Nat) : 2 * n = n + n := rfl

example (n : Nat) : 2 * n = n + n := by omega

end DefEqTableEvidence
