-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StatusCheck
AI item 21-ai2. An assistant wrote `statusOf` for the edge service's access log and said it can
never read out of range, because it compiles. Its code is copied unchanged from
`output/Status.lean.txt` and locked. What does it answer for a line with fewer than three fields?
Prove what you find. The fix is the `if h :` of lesson 21-01; this item asks for the evidence.
-/
namespace StatusCheck

/-- The assistant's code, as delivered. -/
def statusOf (fields : Array String) : String :=
  fields[2]!

/-- Evidence: what the assistant's `statusOf` answers for a log line with only a method. -/
theorem statusOf_short : statusOf #["GET"] = "" := by
  -- >>> GAP g1 (ai): compute.
  sorry -- GAP
  -- <<< GAP g1

end StatusCheck
