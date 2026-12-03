-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ParsePorts
Core 20-01-ex2. A service's config file lists the ports it listens on, as in `ports=80,443,8080`.
Once the line is split at the commas, `parsePorts` turns the fields into an array of port numbers,
or, when some fields are not valid ports, reports every one of them at once.
-/
namespace ParsePorts

-- To try your answer, add a line such as
--   #eval parsePorts ["80", "x1", "70000"]
-- below `parsePorts`, and read Lean's answer beside it in the editor. Delete that line before you run
-- `./prove check`: it refuses edits outside the GAPs.

/-- The ports in `fields`, in order, when every field is a port. A port is a number from 1 to
65535. When some field is not, the result is an error: the array of one message per bad field, in
the order of the fields, `"not a number: "` followed by the field for a field that is not a
number, `"port out of range: "` followed by the field for a number that is 0 or at least 65536.
Why can the loop not `throw` at the first bad field? -/
def parsePorts (fields : List String) : Except (Array String) (Array Nat) :=
  -- >>> GAP g1 (core): a do block: two let mut arrays, a for loop over fields, a throw after it
  do
    let mut ports := #[]
    let mut bad := #[]
    for s in fields do
      match s.toNat? with
      | some n =>
        if n = 0 ∨ n ≥ 65536 then
          bad := bad.push ("port out of range: " ++ s)
        else
          ports := ports.push n
      | none => bad := bad.push ("not a number: " ++ s)
    if bad.size > 0 then throw bad
    return ports
  -- <<< GAP g1

end ParsePorts
