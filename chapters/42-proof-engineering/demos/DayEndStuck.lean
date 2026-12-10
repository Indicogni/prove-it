-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DayEndStuck
Lesson 42-05, read-the-state item `42-05-st`: a teammate's proof with a long context. Its one
step fails. Before you ask anyone for help: which of the hypotheses does that step need?
-/
namespace DayEndStuck

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

/-- Units left before the limit (0 once the limit is passed). -/
def remaining (q : Quota) : Nat := q.limit - q.used

/-- At the end of the day, the two charges still waiting fit in what remains. -/
theorem day_end (q : Quota) (a b n : Nat) (log : List Nat)
    (hl : q.limit = 100) (hu : q.used = 10) (hw : q.used ≤ q.limit)
    (ha : a ≤ 30) (hb : b ≤ 30) (hn : n ≤ 1000) (hlog : log.length ≤ 5) :
    a + b ≤ remaining q := by
  omega -- @at d1

end DayEndStuck
