-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OneAddOne
Lesson 04-03. The statement `2 ∣ 1 + 1` is true: 1 + 1 computes to 2, and every number divides
itself. Compare this one-line proof with `demos/SumSplitDeadEnd.lean`, which starts on the same
goal with a different first move.
-/
namespace OneAddOne

theorem two_dvd_one_add_one : 2 ∣ 1 + 1 := by
  exact Nat.dvd_refl 2 -- @at o1 -- @safe

end OneAddOne
