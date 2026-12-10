-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Check
import Prove.Mutation
/-!
# Prove.Cmd.Deps
`./prove deps <file> [--json]` (AUTHORING §8.2, §7.13; 36-05, the `blueprint` capstone): the
declaration graph of one file with its `sorry` status, the data of the Blueprint Viewer. Nodes are
the file's declarations (constructors, fields and recursors fold into their type); an edge `a → b`
says that `a`'s statement or proof names `b` (an identifier written in the source, resolved by
Lean). A node is `sorry` when Lean reports "declaration uses `sorry`" inside it, `blocked` when
its axioms hold `sorryAx` only through another node, else `proved` (or `defined`). `--json` writes
`.prove-out/deps.json`; `./prove dev labs` writes `generated/deps/<key>.json` for each model
`labs/models/blueprint-viewer/<key>.json` (`stages`: repository paths, one graph each, so the
viewer shows the `sorry` count fall). Format: tools/ARCHITECTURE.md, "Generated data".
Owner: engine owner.
-/

namespace Prove
open Common System Lean

/-- Is the declaration that starts on line `line` (1-based) of `src` written with `instance`?
Attributes and modifiers before the keyword are skipped. -/
def startsInstance (src : Array String) (line : Nat) : Bool :=
  let toks := (Mutation.tokens (src[line - 1]?.getD "")).map (·.text) |>.toList
  let toks := toks.dropWhile fun t => t.startsWith "@" || t == "[" || t == "]" ||
    ["private", "protected", "noncomputable", "scoped", "local", "partial", "unsafe", "nonrec"].contains t
  toks.head? == some "instance"

/-- The graph of one elaborated file (`rel` is its course-relative path; `src`, its lines, names
the declarations written with `instance`). An identifier names its own declaration when one has
exactly its name (`Bill.even` is its own node, never folded into the structure `Bill`); otherwise
the longest declaration it extends (a field `Bill.shares`, a `where` helper `f.aux`). -/
def depsGraph (w : WorkerOutput) (rel : String) (src : Array String := #[]) : Json := Id.run do
  let decls := w.learnerDecls.filter fun d => !["constructor", "recursor"].contains d.kind && d.range.isSome
  -- a declaration inside another's range (a structure's field, an inductive's constructor) folds in
  let inside := fun (d : WDecl) => decls.any fun e => e.name != d.name &&
    (match e.range, d.range with
     | some a, some b => a.line ≤ b.line && b.endLine ≤ a.endLine && (a.line, a.col) != (b.line, b.col)
     | _, _ => false)
  let nodes := (decls.filter (!inside ·)).qsort fun a b => (a.range.map (·.line)).getD 0 < (b.range.map (·.line)).getD 0
  let own := fun (d : WDecl) => w.messages.any fun m => m.severity == "warning" &&
    (m.text.startsWith "declaration uses `sorry`" || m.text.startsWith "declaration uses 'sorry'") &&
    (d.range.any fun r => r.line ≤ m.range.line && m.range.line ≤ r.endLine)
  let owner := fun (n : String) =>
    if nodes.any (·.name == n) then some n
    else (nodes.filter fun d => n.startsWith (d.name ++ ".")).foldl (init := none) fun acc d =>
      match acc with
      | some a => if d.name.length > a.length then some d.name else acc
      | none => some d.name
  let mut edges : Array (String × String) := #[]
  for k in w.constants.filter (·.inFile) do
    if let (some a, some b) := (owner k.decl, owner k.name) then
      unless a == b || edges.contains (a, b) do edges := edges.push (a, b)
  let status := fun (d : WDecl) =>
    if own d then "sorry" else if d.usesSorry then "blocked"
    else if d.kind == "theorem" then "proved" else "defined"
  let kindOf := fun (d : WDecl) =>
    if (d.range.map fun r => startsInstance src r.line).getD false then "instance" else d.kind
  let nodeJson := nodes.map fun d => Json.mkObj [("name", d.name), ("kind", kindOf d),
    ("line", (d.range.map (·.line)).getD 0), ("statement", d.type), ("status", status d),
    ("axioms", toJson (d.axioms.filter (· != "sorryAx"))),
    ("uses", toJson ((edges.filter (·.1 == d.name)).map (·.2)))]
  let count := fun (s : String) => (nodes.filter (status · == s)).size
  return Json.mkObj [("v", 1), ("file", rel), ("nodes", Json.arr nodeJson),
    ("edges", Json.arr (edges.map fun (a, b) => Json.mkObj [("from", a), ("to", b)])),
    ("sorry", count "sorry"), ("blocked", count "blocked"), ("errors", (w.errors .learner).size)]

/-- Elaborate a file (its `IO` skipped, states off) and return its graph. -/
def depsOf (c : Ctx) (p : FilePath) : IO Json := do
  let rel := relOf c p
  let text ← IO.FS.readFile p
  let pkg := if rel.startsWith "math/" || (Text.splitLines text).any (fun l => (Text.trim l).startsWith "import Mathlib") then Package.math else .core
  let ws ← Workspace.create c "deps"
  try
    let out := ws.dir / "deps.worker.json"
    let a : WorkerArgs := { file := p.toString, out := out.toString, root := some c.layout.root.toString,
                            states := false, skipIO := true }
    let r ← runWorker c pkg a.toArgs maxTimeout
    if r.exitCode != some 0 then throw <| IO.userError s!"setup problem: {rel} could not be elaborated: {capText r.stderr 2000}"
    return depsGraph (← liftExceptStr "worker" (← WorkerOutput.load out)) rel (Text.splitLines text)
  finally ws.remove

/-- `./prove deps <file> [--json]`. -/
def cmdDeps (c : Ctx) (args : List String) : IO UInt32 := do
  let [file] := args.filter (!·.startsWith "--") | throw <| IO.userError "usage: ./prove deps <file> [--json]"
  let p ← absPath file
  unless ← p.pathExists do throw <| IO.userError s!"usage: {file} does not exist"
  let g ← depsOf c p
  let nodes := (g.getObjValAs? (Array Json) "nodes").toOption.getD #[]
  let n := fun (k : String) => (g.getObjValAs? Nat k).toOption.getD 0
  IO.println s!"{relOf c p}: {nodes.size} declarations, {n "sorry"} with `sorry`, {n "blocked"} blocked (they use one that has){if n "errors" > 0 then s!", {n "errors"} errors (run ./prove check on it)" else ""}"
  -- names relative to the file's namespace: `Bill.even`, never `even`
  let ns := Mutation.fileNamespace (← IO.FS.readFile p)
  let short := fun (s : String) => if !ns.isEmpty && s.startsWith (ns ++ ".") then (s.drop (ns.length + 1)).toString else s
  let usesOf := fun (x : Json) => (x.getObjValAs? (Array String) "uses").toOption.getD #[]
  let statusOf := fun (name : String) => ((nodes.find? (jStr · "name" == name)).map (jStr · "status")).getD ""
  -- the nodes a node reaches through its arrows
  let reach := fun (x : Json) => Id.run do
    let mut seen : Array String := #[]
    let mut todo := (usesOf x).toList
    while !todo.isEmpty do
      let m := todo.head!
      todo := todo.tail!
      if seen.contains m then continue
      seen := seen.push m
      if let some y := nodes.find? (jStr · "name" == m) then todo := todo ++ (usesOf y).toList
    return seen
  for x in nodes do
    let uses := usesOf x
    -- a `blocked` node whose arrows reach no `sorry`: the `sorry` sits in something its source
    -- does not name, such as an instance found by type class search
    let hidden := if jStr x "status" != "blocked" || (reach x).any (statusOf · == "sorry") then "" else
      let insts := nodes.filter fun y => jStr y "kind" == "instance" && ["sorry", "blocked"].contains (jStr y "status")
      let names := insts.toList.map fun y => s!"`{short (jStr y "name")}`"
      s!"; its `sorry` comes through a declaration its source does not name{if names.isEmpty then "" else s!" (perhaps the instance {", ".intercalate names})"}"
    IO.println s!"  {short (jStr x "name")} ({jStr x "kind"}, line {(x.getObjValAs? Nat "line").toOption.getD 0}): {jStr x "status"}{if uses.isEmpty then "" else s!"; uses {", ".intercalate (uses.toList.map short)}"}{hidden}"
  if args.contains "--json" then
    let out := c.layout.outDir / "deps.json"
    writeJson out g
    IO.println s!"wrote {relOf c out}"
  return exitPass

end Prove
