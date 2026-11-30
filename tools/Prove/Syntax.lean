-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
/-!
# Prove.Syntax
Parsing course-controlled files (registry demos and probe files, never learner files) with the
pinned toolchain's own parser, to confirm which syntax kinds a region really produces. The
header's imports are loaded with initializers enabled, which is what makes the toolchain's
parser extensions available; only `tools/registry/**` files are parsed this way.
Owner: CLI builder.
-/

namespace Prove
open Lean Elab System

/-- One parsed command: its first line and every syntax kind inside it (`ident` for identifiers). -/
structure ParsedCmd where
  line : Nat
  kinds : Array String

partial def kindsOf (stx : Syntax) (acc : Array String) : Array String :=
  match stx with
  | .node _ k args =>
    args.foldl (fun a s => kindsOf s a) (if acc.contains k.toString then acc else acc.push k.toString)
  | .ident .. => if acc.contains "ident" then acc else acc.push "ident"
  | _ => acc

unsafe def parseFileImpl (path : FilePath) : IO (Array ParsedCmd × Environment) := do
  initSearchPath (← findSysroot)
  enableInitializersExecution
  let input ← IO.FS.readFile path
  let ictx := Parser.mkInputContext input path.toString
  let (header, pst, msgs) ← Parser.parseHeader ictx
  let (env, msgs) ← processHeader header {} msgs ictx
  if msgs.hasErrors then throw <| IO.userError s!"setup problem: the header of {path} did not load"
  let mut pst := pst
  let mut out := #[]
  repeat
    let (cmd, pst', _) := Parser.parseCommand ictx { env, options := {} } pst {}
    pst := pst'
    if Parser.isTerminalCommand cmd then break
    out := out.push { line := (ictx.fileMap.toPosition (cmd.getPos?.getD 0)).line, kinds := kindsOf cmd #[] }
  return (out, env)

/-- Parse a registry or probe file; return its commands and the environment of its header. -/
@[implemented_by parseFileImpl]
opaque parseFile (path : FilePath) : IO (Array ParsedCmd × Environment)

/-- `-- @entry <id>` regions of a file: `(id, first line, line after the region)`. -/
def entryRegions (text : String) (marker := "-- @entry ") : Array (String × Nat × Nat) := Id.run do
  let ls := Common.Text.splitLines text
  let marks := (ls.zipIdx.filterMap fun (l, i) =>
    (Common.Text.dropPrefix? (Common.Text.trim l) marker).map (Common.Text.trim ·, i + 1))
  return marks.zipIdx.map fun ((id, ln), j) => (id, ln, (marks[j + 1]?.map (·.2)).getD (ls.size + 1))

#guard entryRegions "x\n-- @entry a\nfoo\n-- @entry b\nbar\n" == #[("a", 2, 4), ("b", 4, 7)]

/-- The kinds of the commands that start inside a region. -/
def regionKinds (cmds : Array ParsedCmd) (lo hi : Nat) : Array String :=
  cmds.foldl (fun acc c => if lo ≤ c.line && c.line < hi then acc ++ c.kinds.filter (!acc.contains ·) else acc) #[]

end Prove
