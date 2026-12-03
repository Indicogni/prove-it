-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace ParsePorts.Hidden

/-- One line of text for a result, so each check below compares two strings:
`ok [<ports>]` for a success, `error [<messages>]` for a failure. -/
def describe : Except (Array String) (Array Nat) → String
  | Except.ok ports => "ok " ++ toString ports.toList
  | Except.error bad => "error " ++ toString bad.toList

-- Three good fields give three ports, in the order of the fields.
-- @lesson 20-01
#guard describe (parsePorts ["80", "443", "8080"]) == "ok [80, 443, 8080]"

-- No fields give no ports, and no error.
-- @lesson 20-01
#guard describe (parsePorts []) == "ok []"

-- Every bad field is reported, in the order of the fields: here the one that is not a number
-- comes first.
-- @lesson 20-01
#guard describe (parsePorts ["80", "x1", "70000"])
  == "error [not a number: x1, port out of range: 70000]"

-- Every bad field is reported, in the order of the fields: here the number out of range comes
-- first.
-- @lesson 20-01
#guard describe (parsePorts ["80", "70000", "x1"])
  == "error [port out of range: 70000, not a number: x1]"

-- A bad field makes the whole result an error, even when a good field follows it.
-- @lesson 20-01
#guard describe (parsePorts ["x1", "443"]) == "error [not a number: x1]"

-- Port 0 is refused.
-- @lesson 20-01
#guard describe (parsePorts ["0"]) == "error [port out of range: 0]"

-- 65535 is the largest port, and it is kept.
-- @lesson 20-01
#guard describe (parsePorts ["65535"]) == "ok [65535]"

-- 65536 is one past the largest port, and it is refused.
-- @lesson 20-01
#guard describe (parsePorts ["65536"]) == "error [port out of range: 65536]"

end ParsePorts.Hidden
