-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SplitNames
Read-the-state item 21-01-st. The status read of the edge service once more. `statusOr_full` is
proved except for one case, and every supplied step carries an anchor. Read the state after
`split`, answer the questions in `ANSWERS.toml`, then close the last case. Nothing here says how
the raw log line was split into fields.
-/
namespace SplitNames

/-- The status field of an access-log line split on spaces (index 2), or `"-"` when the line has
at most two fields. It models the read only, not the parser that produced the fields. -/
def statusOr (fields : Array String) : String :=
  if h : 2 < fields.size then fields[2] else "-"

/-- A line with at least three fields has an index 2. Supplied: use it as a proof of
`2 < fields.size`. -/
theorem has_index_two {fields : Array String} (hs : 3 ≤ fields.size) : 2 < fields.size := by
  omega

/-- A line with at least three fields gets its field at index 2. What does `split` add to each
case, and what name does it give it? -/
theorem statusOr_full (fields : Array String) (hs : 3 ≤ fields.size) :
    statusOr fields = fields[2] := by
  unfold statusOr -- @at r1
  split -- @at r2
  · rfl -- @at r3
  -- >>> GAP g1 (read-state): name the hypothesis of the second case, then close the case with it.
  next h =>
    exact absurd (has_index_two hs) h
  -- <<< GAP g1

/-- Witness: `statusOr_full` applied to a real line of three fields. -/
theorem statusOr_full_witness : statusOr #["GET", "/health", "200"] = "200" :=
  statusOr_full #["GET", "/health", "200"] (by decide)

end SplitNames
