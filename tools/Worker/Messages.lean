-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
/-!
# Worker.Messages
Every message of the file as a `WMessage` (AUTHORING §8.4): severity, Lean's raw tag (the
course kind is assigned later from `generated/lean-kinds.json`), range, normalised text and part.
Owner: WORKER builder.
-/

namespace Worker
open Lean Common

def severityString : MessageSeverity → String
  | .error => "error"
  | .warning => "warning"
  | .information => "information"

def rangeOf (pos : Position) (endPos? : Option Position) : Common.Range :=
  let e := endPos?.getD pos
  { line := pos.line, col := pos.column, endLine := e.line, endCol := e.column }

/-- At most `n` characters of a message, with a note on what was cut (red-team round 2: one
`#eval` of a 150-million-character string made a 150 MB raw log and 4.6 GB of memory). -/
def capMessage (s : String) (n : Nat) : String :=
  if s.length ≤ n then s else (s.take n).toString ++ s!"\n… ({s.length - n} characters cut)"

#guard capMessage "abcdef" 3 == "abc\n… (3 characters cut)" && capMessage "ab" 3 == "ab"

/-- Convert the message log. Silent messages are dropped. Each message keeps at most 20,000
characters, and all of them together at most 1,000,000. -/
def collectMessages (log : MessageLog) (learnerEnd : Nat) (norm : Normalize.Context) :
    IO (Array WMessage) := do
  let mut out := #[]
  let mut total := 0
  for m in log.toList do
    if m.isSilent then continue
    let sm ← m.serialize
    let tag := if sm.kind.isAnonymous then "" else sm.kind.toString
    let room := if total ≥ 1000000 then 200 else min 20000 (1000000 - total)
    let text := Normalize.normalize norm (capMessage (Text.trimRight sm.data) room)
    total := total + text.length
    out := out.push { severity := severityString m.severity, tag, range := rangeOf m.pos m.endPos,
                      text, part := Part.ofLine learnerEnd m.pos.line }
  return out

end Worker
