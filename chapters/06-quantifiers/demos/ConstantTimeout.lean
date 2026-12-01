-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ConstantTimeout
Every request, whatever its cost `r` in milliseconds, should get a timeout `t` at least as large
as its cost. This attempt introduces the request, then offers the same timeout, 300, to every
request. The proof stops at `sorry`. Read the step list: after which step could no tactic finish
the proof?
-/
namespace ConstantTimeout

theorem every_request_has_a_timeout : ∀ r : Nat, ∃ t : Nat, r ≤ t := by
  intro r -- @at s1 -- @safe
  exists 300 -- @at s2 -- @choice
  sorry

end ConstantTimeout
