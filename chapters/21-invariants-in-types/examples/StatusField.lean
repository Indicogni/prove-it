-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StatusField
Lesson 21-01, the lab model. The edge service reads the status field of an access-log line and
falls back to `"-"` when the line is too short. Two theorems say what `statusOr` returns in each
case. After `split`, what does each branch know that the other does not, and which branch can the
proof rule out? Nothing here says how the raw line was split into fields.
-/
namespace StatusField

/-- The status field of an access-log line that was split on spaces (method, path, status at
indices 0, 1, 2), or `"-"` when the line has at most two fields. It models the read only: how the
line was split, and whether index 2 holds a status in the real log format, are outside this file. -/
def statusOr (fields : Array String) : String :=
  if h : 2 < fields.size then fields[2] else "-"

/-- A line with at most two fields gets the fallback. Which branch of the `if` can happen? -/
theorem statusOr_short (fields : Array String) (hs : fields.size ≤ 2) :
    statusOr fields = "-" := by
  unfold statusOr -- @at s1
  split -- @at s2
  · omega -- @at s3
  · rfl -- @at s4

/-- A line with more than two fields gets its field at index 2. Why does the statement itself
need `hs`? -/
theorem statusOr_full (fields : Array String) (hs : 2 < fields.size) :
    statusOr fields = fields[2] := by
  unfold statusOr -- @at f1
  simp [hs] -- @at f2

end StatusField
