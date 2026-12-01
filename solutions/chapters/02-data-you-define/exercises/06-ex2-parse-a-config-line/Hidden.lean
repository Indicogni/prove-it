-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace ParseConfigLine.Hidden

/-- One line of text for a result, so each check below compares two strings:
`ok <key> <port>` for a success, `error <message>` for a failure. -/
def describe : Except String (String × Nat) → String
  | Except.ok (k, n) => "ok " ++ k ++ " " ++ toString n
  | Except.error e => "error " ++ e

-- A good line gives the key and the port.
-- @lesson 02-06
#guard describe (parseLine "port=8080") == "ok port 8080"

-- A line with no `=` is refused with the message from splitKV.
-- @lesson 02-06
#guard describe (parseLine "port8080") == "error expected key=value: port8080"

-- A value that is not a number is refused with the message from parsePort.
-- @lesson 02-06
#guard describe (parseLine "port=80x") == "error not a number: 80x"

-- A number of 65536 or more is refused with the message from parsePort.
-- @lesson 02-06
#guard describe (parseLine "port=70000") == "error port 70000 is out of range"

-- A line whose key is empty is refused with the message "empty key".
-- @lesson 02-06
#guard describe (parseLine "=80") == "error empty key"

-- The key is checked before the port is read: an empty key with a bad port is refused for the key.
-- @lesson 02-06
#guard describe (parseLine "=80x") == "error empty key"

end ParseConfigLine.Hidden
