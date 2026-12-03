-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace LogLineCheck.Hidden
open LogLineCheck

/-- One line of text for a result, so each `#guard` below compares two strings. -/
def describe : Except String LogLine → String
  | .ok l => "ok " ++ toString l.status ++ " " ++ toString l.bytes ++ " " ++ toString l.latencyMs
  | .error e => "error " ++ e

/-- Witness: `parse_render` at the line `200, 512, 38`, which is valid. -/
-- @lesson 20-04
theorem parse_render_witness : parse (render ⟨200, 512, 38⟩) = Except.ok ⟨200, 512, 38⟩ :=
  parse_render ⟨200, 512, 38⟩ ⟨by decide, by decide, by decide⟩

/-- Witness: `parse_ok_valid` at a one-token line that `parse` accepts. -/
-- @lesson 20-01
theorem parse_ok_valid_witness : LogLine.Valid ⟨404, 0, 0⟩ :=
  parse_ok_valid [⟨.status, 404⟩] ⟨404, 0, 0⟩ rfl

/-- Witness: `parse_render_bad_status` at status 99. -/
-- @lesson 20-04
theorem parse_render_bad_status_witness :
    parse (render ⟨99, 0, 5⟩) = Except.error "status out of range" :=
  parse_render_bad_status ⟨99, 0, 5⟩ (Or.inl (by decide))

/-- The last token wins, at two concrete lines. -/
-- @lesson 20-05
theorem last_token_wins :
    collect ([⟨.status, 200⟩, ⟨.bytes, 64⟩] ++ [⟨.status, 503⟩]) =
      (collect [⟨.status, 200⟩, ⟨.bytes, 64⟩]).record ⟨.status, 503⟩ :=
  collect_append_single [⟨.status, 200⟩, ⟨.bytes, 64⟩] ⟨.status, 503⟩

/-- The loop and the fold agree on a three-token line whose last token is skipped. -/
-- @lesson 20-05
theorem fold_at_line :
    collect [⟨.latencyMs, 12⟩, ⟨.status, 301⟩, ⟨.latencyMs, 0⟩] =
      [⟨.latencyMs, 12⟩, ⟨.status, 301⟩, ⟨.latencyMs, 0⟩].foldl Draft.record Draft.start :=
  collect_fold [⟨.latencyMs, 12⟩, ⟨.status, 301⟩, ⟨.latencyMs, 0⟩]

/-- The status that `collect` records is the last status token's, at a line with two. -/
-- @lesson 20-05
theorem last_status_token :
    (collect [⟨.status, 200⟩, ⟨.bytes, 64⟩, ⟨.status, 503⟩, ⟨.latencyMs, 9⟩]).status =
      lastStatus [⟨.status, 200⟩, ⟨.bytes, 64⟩, ⟨.status, 503⟩, ⟨.latencyMs, 9⟩] :=
  collect_status [⟨.status, 200⟩, ⟨.bytes, 64⟩, ⟨.status, 503⟩, ⟨.latencyMs, 9⟩]

-- The specification picks the last status token, and none when there is no status token.
-- @lesson 20-05
#guard lastStatus [⟨.status, 200⟩, ⟨.bytes, 64⟩, ⟨.status, 503⟩] == some 503
  && lastStatus [⟨.bytes, 64⟩] == none

/-- A line read back with a repeated field is valid: the soundness theorem applied. -/
-- @lesson 20-01
theorem repeated_field_valid : LogLine.Valid ⟨500, 0, 0⟩ :=
  parse_ok_valid [⟨.status, 42⟩, ⟨.status, 500⟩] ⟨500, 0, 0⟩ rfl

-- A line with one status token is accepted with the defaults.
-- @lesson 20-01
#guard describe (parse [⟨.status, 200⟩]) == "ok 200 0 0"

-- A line without a status token is refused for its status.
-- @lesson 20-01
#guard describe (parse [⟨.bytes, 512⟩, ⟨.latencyMs, 9⟩]) == "error missing status"

-- The last status token wins, even when an earlier one was out of range.
-- @lesson 20-01
#guard describe (parse [⟨.status, 42⟩, ⟨.status, 204⟩]) == "ok 204 0 0"

-- A slow line is refused, and only after the status passed.
-- @lesson 20-01
#guard describe (parse [⟨.status, 200⟩, ⟨.latencyMs, 60001⟩]) == "error latency out of range"
  && describe (parse [⟨.status, 600⟩, ⟨.latencyMs, 60001⟩]) == "error status out of range"

-- Status 100 and 599 are accepted; 99 and 600 are refused.
-- @lesson 20-01
#guard describe (parse [⟨.status, 100⟩]) == "ok 100 0 0"
  && describe (parse [⟨.status, 599⟩, ⟨.latencyMs, 60000⟩]) == "ok 599 0 60000"
  && describe (parse [⟨.status, 99⟩]) == "error status out of range"
  && describe (parse [⟨.status, 600⟩]) == "error status out of range"

-- A `latency_ms=0` token is skipped: the timing before it stands.
-- @lesson 20-01
#guard describe (parse [⟨.status, 200⟩, ⟨.latencyMs, 38⟩, ⟨.latencyMs, 0⟩]) == "ok 200 0 38"
  && describe (parse [⟨.latencyMs, 0⟩, ⟨.status, 204⟩]) == "ok 204 0 0"

-- Rendering, then parsing, gives the line back, also with latency 0 (the default is 0 too).
-- @lesson 20-04
#guard describe (parse (render ⟨503, 128, 2500⟩)) == "ok 503 128 2500"
  && describe (parse (render ⟨200, 64, 0⟩)) == "ok 200 64 0"

end LogLineCheck.Hidden
