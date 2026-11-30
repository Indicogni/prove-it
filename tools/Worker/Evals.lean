-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Worker.Info
import Worker.Anchors
/-!
# Worker.Evals
`#eval` outputs at anchors (AUTHORING §8.4, §9.1 `eval`): one entry per `#eval`/`#eval!`
command, its text the information messages that start inside the command (already normalised),
joined by newlines in log order (printed output first, then the value), and its anchor the first
`-- @at` tag on one of its lines. Errors stay in `messages`. Owner: WORKER builder.
-/

namespace Worker
open Lean Common

/-- Does `r` contain the start of `m` (end inclusive)? -/
private def startsIn (r m : Common.Range) : Bool :=
  posLE r.line r.col m.line m.col && posLE m.line m.col r.endLine r.endCol

def collectEvals (cmds : Array CmdIndex) (messages : Array WMessage) (input : String)
    (fileMap : FileMap) (learnerEnd : Nat) : Array WEval := Id.run do
  let tags := tagsByLine input
  let mut out := #[]
  for idx in cmds do
    let k := idx.stx.getKind
    unless k == ``Lean.Parser.Command.eval || k == ``Lean.Parser.Command.evalBang do continue
    let some sp := spanOf? idx.stx | continue
    let r := sp.range fileMap
    let texts := messages.filter (fun m => m.severity == "information" && startsIn r m.range)
    let anchor := (List.range (r.endLine + 1 - r.line)).findSome? fun i => (tags[r.line + i]?).bind (·.anchor)
    out := out.push { anchor, range := r, text := "\n".intercalate (texts.map (·.text)).toList,
                      part := Part.ofLine learnerEnd r.line }
  return out

end Worker
