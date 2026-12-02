-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ParsePorts
Core 20-01-ex2. A service's config file lists the ports it listens on, as in `ports=80,443,8080`.
Once the line is split at the commas, `parsePorts` turns the fields into an array of port numbers,
or stops at the first field that is not a valid port and says why.
-/
namespace ParsePorts

-- To try your answer, add a line such as
--   #eval parsePorts ["80", "x1", "70000"]
-- below `parsePorts`, and read Lean's answer beside it in the editor. Delete that line before you run
-- `./prove check`: it refuses edits outside the GAPs.

/-- The ports in `fields`, in order. A port is a number from 1 to 65535. At the first field that
is not a number, the result is the error `"not a number: "` followed by the field; at the first
number that is 0 or at least 65536, it is the error `"port out of range: "` followed by the field.
What does a `throw` inside the loop do to the passes after it? -/
def parsePorts (fields : List String) : Except String (Array Nat) :=
  -- >>> GAP g1 (core): a do block: let mut ports, a for loop over fields, throw at a bad field
  do
    let mut ports := #[]
    for s in fields do
      match s.toNat? with
      | some n =>
        if n = 0 ∨ n ≥ 65536 then throw ("port out of range: " ++ s)
        ports := ports.push n
      | none => throw ("not a number: " ++ s)
    return ports
  -- <<< GAP g1

end ParsePorts
