-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RecordAddressCore
Core 07-05-ex2 (code variant). A table stores records of `size` bytes one after another from
address `base`, so record `i` starts at `base + i * size`. Two facts about it: where the record
two places further on starts, and a count of records after one is removed. Addresses and counts
are natural numbers with no upper limit; nothing here is about overflow or a real memory.
-/
namespace RecordAddressCore

/-- Record `i + 2` starts two sizes after record `i`. The link terms are written for you. -/
theorem addr_two (base i size : Nat) :
    base + (i + 2) * size = base + i * size + 2 * size := by
  calc base + (i + 2) * size
      = base + (i * size + 2 * size) := by
        -- >>> GAP g1 (core): multiply out `(i + 2) * size` with one library equation.
        sorry -- GAP
        -- <<< GAP g1
    _ = base + i * size + 2 * size := by
        -- >>> GAP g2 (core): this link is linear; close it with the arithmetic tactic.
        sorry -- GAP
        -- <<< GAP g2

/-- A queue holds `len` records, two more than the `done` records already sent. After one more
is sent, `len - 1` are left, which is one more than `done`. -/
theorem one_sent (len done : Nat) (hlen : len = done + 2) : len - 1 = done + 1 := by
  -- >>> GAP g3 (core): close the goal with one tactic that uses `hlen`.
  sorry -- GAP
  -- <<< GAP g3

/-- Witness for `one_sent`: the theorem itself with `len := 7`, `done := 5`; `rfl` proves the
hypothesis `7 = 5 + 2`. -/
theorem one_sent_witness : 7 - 1 = 5 + 1 :=
  one_sent 7 5 (by rfl)

end RecordAddressCore
