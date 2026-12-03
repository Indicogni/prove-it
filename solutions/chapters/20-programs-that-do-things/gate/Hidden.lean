-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace ConfigCheck.Hidden
open ConfigCheck

/-- One line of text for a result, so each `#guard` below compares two strings. -/
def describe : Except String Config → String
  | .ok c => "ok " ++ toString c.port ++ " " ++ toString c.retries ++ " " ++ toString c.timeoutMs
  | .error e => "error " ++ e

/-- Witness: `parse_render` at the config `8080, 3, 1000`, which is valid and has a retry. -/
-- @lesson 20-04
theorem parse_render_witness : parse (render ⟨8080, 3, 1000⟩) = Except.ok ⟨8080, 3, 1000⟩ :=
  parse_render ⟨8080, 3, 1000⟩ ⟨by decide, by decide, by decide⟩ (by decide)

/-- Witness: `parse_ok_valid` at a one-line file that `parse` accepts. -/
-- @lesson 20-01
theorem parse_ok_valid_witness : Config.Valid ⟨8080, 3, 1000⟩ :=
  parse_ok_valid [⟨.port, 8080⟩] ⟨8080, 3, 1000⟩ rfl

/-- Witness: `parse_render_bad_port` at port 0. -/
-- @lesson 20-04
theorem parse_render_bad_port_witness :
    parse (render ⟨0, 3, 1000⟩) = Except.error "port out of range" :=
  parse_render_bad_port ⟨0, 3, 1000⟩ (Or.inl rfl)

/-- The last line wins, at two concrete files. -/
-- @lesson 20-05
theorem last_line_wins :
    collect ([⟨.port, 80⟩, ⟨.retries, 5⟩] ++ [⟨.port, 443⟩]) =
      (collect [⟨.port, 80⟩, ⟨.retries, 5⟩]).record ⟨.port, 443⟩ :=
  collect_append_single [⟨.port, 80⟩, ⟨.retries, 5⟩] ⟨.port, 443⟩

/-- The loop and the fold agree on a three-line file whose last line is skipped. -/
-- @lesson 20-05
theorem fold_at_file :
    collect [⟨.timeoutMs, 250⟩, ⟨.port, 8080⟩, ⟨.retries, 0⟩] =
      [⟨.timeoutMs, 250⟩, ⟨.port, 8080⟩, ⟨.retries, 0⟩].foldl Fields.record Fields.start :=
  collect_fold [⟨.timeoutMs, 250⟩, ⟨.port, 8080⟩, ⟨.retries, 0⟩]

/-- The port that `collect` records is the last port line's, at a file with three port lines. -/
-- @lesson 20-05
theorem last_port_line :
    (collect [⟨.port, 80⟩, ⟨.retries, 5⟩, ⟨.port, 443⟩, ⟨.timeoutMs, 250⟩]).port =
      lastPort [⟨.port, 80⟩, ⟨.retries, 5⟩, ⟨.port, 443⟩, ⟨.timeoutMs, 250⟩] :=
  collect_port [⟨.port, 80⟩, ⟨.retries, 5⟩, ⟨.port, 443⟩, ⟨.timeoutMs, 250⟩]

-- The specification picks the last port line, and none when there is no port line.
-- @lesson 20-05
#guard lastPort [⟨.port, 80⟩, ⟨.retries, 5⟩, ⟨.port, 443⟩] == some 443
  && lastPort [⟨.retries, 5⟩] == none

/-- A config read back from any accepted file is valid: the soundness theorem applied to a file
with a repeated key. -/
-- @lesson 20-01
theorem repeated_key_valid : Config.Valid ⟨443, 3, 1000⟩ :=
  parse_ok_valid [⟨.port, 80⟩, ⟨.port, 443⟩] ⟨443, 3, 1000⟩ rfl

-- A file with one port line is accepted with the defaults.
-- @lesson 20-01
#guard describe (parse [⟨.port, 8080⟩]) == "ok 8080 3 1000"

-- A file without a port line is refused for its port.
-- @lesson 20-01
#guard describe (parse [⟨.retries, 2⟩, ⟨.timeoutMs, 500⟩]) == "error missing port"

-- The last port line wins, even when an earlier one was out of range.
-- @lesson 20-01
#guard describe (parse [⟨.port, 0⟩, ⟨.port, 443⟩]) == "ok 443 3 1000"

-- Too many retries is refused, and only after the port passed.
-- @lesson 20-01
#guard describe (parse [⟨.port, 80⟩, ⟨.retries, 11⟩]) == "error too many retries"
  && describe (parse [⟨.port, 70000⟩, ⟨.retries, 11⟩]) == "error port out of range"

-- Port 65535 is the last one accepted; 65536 is refused.
-- @lesson 20-01
#guard describe (parse [⟨.port, 65535⟩, ⟨.retries, 10⟩]) == "ok 65535 10 1000"
  && describe (parse [⟨.port, 65536⟩]) == "error port out of range"

-- A `retries=0` line is skipped: the retries line before it stands, and with none the default
-- of 3 does.
-- @lesson 20-01
#guard describe (parse [⟨.port, 80⟩, ⟨.retries, 5⟩, ⟨.retries, 0⟩]) == "ok 80 5 1000"
  && describe (parse [⟨.retries, 0⟩, ⟨.port, 80⟩]) == "ok 80 3 1000"

-- Rendering, then parsing, gives a config with a retry back; with 0 retries, the default comes
-- back instead, which is why `parse_render` asks for `0 < c.retries`.
-- @lesson 20-04
#guard describe (parse (render ⟨443, 7, 30000⟩)) == "ok 443 7 30000"
  && describe (parse (render ⟨443, 0, 30000⟩)) == "ok 443 3 30000"

end ConfigCheck.Hidden
