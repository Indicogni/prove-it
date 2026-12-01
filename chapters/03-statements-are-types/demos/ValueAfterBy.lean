-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ValueAfterBy
Lesson 03-02. `fun h => h` proves `p → p` as a term. Here the same value is written after `by`,
on a line of its own, with nothing in front of it. Check the file and read both messages: what
did Lean expect on that line?
-/
namespace ValueAfterBy

theorem same (p : Prop) : p → p := by
  fun h => h

end ValueAfterBy
