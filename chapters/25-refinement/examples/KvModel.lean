-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# KvModel
The key-value model of lessons 25-01 and 25-03 as a program you can run: it reads requests of a
line protocol from standard input, one per line, and prints one reply per line. `respond` is the
pure part, and the `#guard` lines test it; `main` only reads and prints. What does the model reply
to a line it cannot parse, and to a value that contains a space?
-/
namespace KvModel

/-- One request of the line protocol. -/
inductive Req where
  | put (k v : String)
  | del (k : String)
  | get (k : String)
  | compact
  deriving Repr

/-- Parse one line: `put k v`, `del k`, `get k` or `compact`. Anything else is `none`. -/
def parseReq (line : String) : Option Req :=
  match (line.splitOn " ").filter (fun w => w ≠ "") with
  | ["put", k, v] => some (.put k v)
  | ["del", k] => some (.del k)
  | ["get", k] => some (.get k)
  | ["compact"] => some .compact
  | _ => none

/-- What every reader of the store should see: for each key, its value, or `none`. -/
def Model : Type := String → Option String

/-- The model with no keys. -/
def Model.empty : Model := fun _ => none

/-- The reply to a read: `found v`, or `missing`. -/
def reply : Option String → String
  | some v => s!"found {v}"
  | none => "missing"

/-- The model answers one request: the new model and the reply line. Compaction changes nothing
the model can see. -/
def Model.handle (m : Model) : Req → Model × String
  | .put k v => (fun k' => if k' = k then some v else m k', "ok")
  | .del k => (fun k' => if k' = k then none else m k', "ok")
  | .get k => (m, reply (m k))
  | .compact => (m, "ok")

/-- The model's replies to the lines, starting from `m`, one reply per line. A line that does not
parse gets the reply `error` and leaves the model as it was. -/
def respondFrom (m : Model) : List String → List String
  | [] => []
  | line :: rest =>
    match parseReq line with
    | some r =>
      let (m', out) := m.handle r
      out :: respondFrom m' rest
    | none => "error" :: respondFrom m rest

/-- The pure part of the program: the replies to every line, starting from the empty store. -/
def respond (lines : List String) : List String :=
  respondFrom Model.empty lines

#guard respond ["put b 2", "del b", "compact", "get b"] == ["ok", "ok", "ok", "missing"] -- @at g1
#guard respond ["put a 1", "PUT a 2", "get  a"] == ["ok", "error", "found 1"] -- @at g2
#guard respond ["put a hello world", "get a"] == ["error", "missing"] -- @at g3

#eval respond ["put b 2", "del b", "compact", "get b"] -- @at shrunk
#eval respond ["put a 1", "PUT a 2", "get  a"] -- @at mixed
#eval respond ["put a hello world", "get a"] -- @at spaced

end KvModel

/-- The shell: read every line of standard input, then print one reply per line. -/
def main : IO Unit := do
  let stdin ← IO.getStdin
  let lines ← stdin.lines
  for out in KvModel.respond lines.toList do
    IO.println out
