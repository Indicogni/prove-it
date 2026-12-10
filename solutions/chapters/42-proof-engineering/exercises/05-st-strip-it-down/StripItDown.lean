-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StripItDown
Read-the-state item for lesson 42-05. The teammate's claim from `demos/DayEndStuck.lean`, with
its long context. Here you prove it. The claim says nothing about the charges in `log`.
-/
namespace StripItDown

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
  -- >>> GAP g1 (read-state): make the step see what `remaining` means, then finish.
  unfold remaining
  omega
  -- <<< GAP g1

/-- The hypotheses can hold together. -/
theorem day_end_witness : 30 + 30 ≤ remaining ⟨10, 100⟩ :=
  day_end ⟨10, 100⟩ 30 30 0 [] rfl rfl (by decide) (by decide) (by decide) (by decide) (by decide)

end StripItDown
