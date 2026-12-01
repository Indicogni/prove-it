-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ConfigParser
A config line such as `port=8080` becomes a key and a port number, or an error that says what
went wrong. The same chain is written twice: once by hand, with a `match` after every step, and
once with `do`. Do the two give the same answer on every line below? Which lines surprise you?
-/
namespace ConfigParser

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

/-- The chain by hand: after each step, look at the result; pass an error on unchanged, and go
on with a success. -/
def parseLineByHand (line : String) : Except String (String × Nat) :=
  match splitKV line with
  | Except.error e => Except.error e
  | Except.ok (k, v) =>
    match parsePort v with
    | Except.error e => Except.error e
    | Except.ok n => Except.ok (k, n)

/-- The same chain with `do`. -/
def parseLine (line : String) : Except String (String × Nat) := do
  let (k, v) ← splitKV line
  let n ← parsePort v
  return (k, n)

-- The first step on its own.
#eval splitKV "port=80x" -- @at splitBadNumber

-- Four lines, each of a different kind.
#eval parseLine "port=8080" -- @at good
#eval parseLine "port8080" -- @at noEquals
#eval parseLine "port=80x" -- @at badNumber
#eval parseLine "port=70000" -- @at tooBig

-- The chain by hand gives the same answers.
#eval parseLineByHand "port=8080" -- @at handGood
#eval parseLineByHand "port=80x" -- @at handBadNumber

-- Three lines worth a second look.
#eval parseLine "=80" -- @at emptyKey
#eval parseLine "port==80" -- @at doubleEquals
#eval parseLine "port = 80" -- @at spaces

end ConfigParser
