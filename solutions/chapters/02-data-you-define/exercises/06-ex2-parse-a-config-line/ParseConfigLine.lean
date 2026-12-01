-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ParseConfigLine
A config line such as `port=8080` becomes a pair of a key and a port number, or an error that
says what went wrong. Two steps are supplied; you chain them, and add one check of your own.
-/
namespace ParseConfigLine

/-- Read a port number, or say why it is not one. -/
def parsePort (s : String) : Except String Nat :=
  match s.toNat? with
  | some n => if n < 65536 then Except.ok n else Except.error s!"port {n} is out of range"
  | none => Except.error s!"not a number: {s}"

/-- Split `key=value` into its two sides, or say why the line has another shape. -/
def splitKV (line : String) : Except String (String × String) :=
  match line.splitOn "=" with
  | [k, v] => Except.ok (k, v)
  | _ => Except.error s!"expected key=value: {line}"

-- To try your answer, add a line such as
--   #eval parseLine "=80"
-- in the playground or in a scratch copy of this file, and read Lean's answer beside it. Delete every
-- line you added outside the GAPs before you run `./prove check`: it refuses edits outside them.

/-- Split the line, refuse an empty key with the message "empty key", read the port, and
return the key with the port. Every failure is an `Except.error` with its message. -/
def parseLine (line : String) : Except String (String × Nat) :=
  -- >>> GAP g1 (core): a do block: split, check the key is not "", read the port, return the pair
  do
    let (k, v) ← splitKV line
    if k == "" then throw "empty key"
    let n ← parsePort v
    return (k, n)
  -- <<< GAP g1

end ParseConfigLine
