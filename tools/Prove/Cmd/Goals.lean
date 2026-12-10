-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Course
import Prove.Check
import Grade.Axioms
/-!
# Prove.Cmd.Goals
Inspection commands (AUTHORING §8.2, §10.4): `goals` runs the worker with states on a file and
prints the real proof state at a line, or every step (`--json` writes `.prove-out/proof-states.json`
in the §9.2 format); `axioms` prints each declaration's axiom closure (the worker's term walk)
against the item's allow-list (the standard one for a file outside an item); `deps` lands before
chapter 36.
Owner: CLI builder.
-/

namespace Prove
open Common System Lean

/-- Position `(l1, c1)` is at or before `(l2, c2)`. -/
def posLe (l1 c1 l2 c2 : Nat) : Bool := l1 < l2 || (l1 == l2 && c1 ≤ c2)

/-- `a` lies inside `b` (and is not `b` itself). -/
def _root_.Common.Range.inside (a b : Range) : Bool :=
  a != b && posLe b.line b.col a.line a.col && posLe a.endLine a.endCol b.endLine b.endCol

/-- The steps a stepper shows (§9.2, §10.4): a `by` block or a `·` bullet that holds other steps
is left out, because its children show the same goals one at a time; its messages (an
"unsolved goals" error sits on the `by`) move to its last child. Steps are renumbered per
declaration, and each message index is replaced by the message (`severity`, `text`, `range`). -/
def stepperSteps (w : WorkerOutput) : Array Json := Id.run do
  let isContainer := fun (s : WStep) => (s.kind == "by" || s.kind == "cdot") &&
    w.steps.any fun t => t.decl == s.decl && t.range.inside s.range
  -- the inner `intro hView` of `intro hVerified hView` is part of its parent's step
  -- (open-04-engine-requests §2, open-CP1-engine-requests §5)
  let isInner := fun (s : WStep) => w.steps.any fun p => p.decl == s.decl && s.range.inside p.range &&
    (p.kind == s.kind || ((s.kind == "ident" || s.kind == "hole") && p.kind != "by" && p.kind != "cdot"))
  let keep := w.steps.filter fun s => !isContainer s && !isInner s
  let moved := fun (s : WStep) => Id.run do
    let mut ms := s.messages
    for p in w.steps.filter isContainer do
      if p.decl == s.decl && s.range.inside p.range &&
          (keep.filter fun t => t.decl == p.decl && t.range.inside p.range).back? == some s then
        ms := ms ++ p.messages.filter (!ms.contains ·)
    return ms
  let mut out := #[]
  let mut n := 0
  let mut decl := ""
  for s in keep do
    if s.decl != decl then decl := s.decl; n := 0
    n := n + 1
    let msgs := (moved s).filterMap fun i => w.messages[i]?.map fun m =>
      Json.mkObj [("severity", m.severity), ("text", m.text), ("range", toJson m.range)]
    out := out.push (((toJson { s with n }).setObjVal! "messages" (Json.arr msgs)))
  return out

/-- The §9.2 document (`generated/states/<key>.json`, `.prove-out/proof-states.json`). -/
def statesDoc (file : String) (w : WorkerOutput) : Json :=
  let steps := stepperSteps w
  Json.mkObj [("v", 1), ("toolchain", Lean.githash), ("mathlib", Json.null), ("file", file),
    ("decl", (w.steps[0]?.map (·.decl)).getD ""), ("steps", Json.arr steps)]

def goalsText (gs : Array WGoal) : String :=
  if gs.isEmpty then "    no goals" else
    "\n\n".intercalate (gs.toList.map fun g => "\n".intercalate ((g.text.splitOn "\n").map ("    " ++ ·)))

/-- "no goals", "1 goal", "3 goals". -/
def goalCount (n : Nat) : String :=
  if n == 0 then "no goals" else if n == 1 then "1 goal" else s!"{n} goals"

/-- One step's states as `goals` prints them. -/
def stepText (s : WStep) : String :=
  s!"line {s.range.line}: {s.tactic}  ({s.decl})\n  before:\n{goalsText s.before}\n" ++
    (if s.failed then "  after: this step failed" else s!"  after:\n{goalsText s.after}")

/-- `./prove goals <file>[:line | @anchor] [--anchors] [--json]`: one step's states, at a line or
at a `-- @at <anchor>` step; with `--anchors`, every anchored step's (open-25-goals-anchor,
open-35-goals-at-anchor: a README needed a grep for the anchor's line first). -/
def cmdGoals (c : Ctx) (args : List String) : IO UInt32 := do
  let usage := "usage: ./prove goals <file>[:line | @anchor] [--anchors] [--json]"
  let [arg] := args.filter (fun a => a != "--json" && a != "--anchors") | throw <| IO.userError usage
  let (arg, anchor?) := match arg.splitOn "@" with
    | [f, a] => if a.isEmpty then (arg, none) else (f, some a)
    | _ => (arg, none)
  let parts := arg.splitOn ":"
  let (file, line?) := match parts.getLast?.bind String.toNat? with
    | some n => (":".intercalate parts.dropLast, some n)
    | none => (arg, none)
  let p ← absPath file
  unless ← p.pathExists do throw <| IO.userError s!"usage: {file} does not exist"
  let (r, w) ← checkPlainFile c p (states := true)
  IO.println (summaryOfErrors r)
  if args.contains "--json" then
    let out := c.layout.outDir / "proof-states.json"
    let doc := statesDoc r.id w
    writeJson out doc
    IO.println s!"wrote {relOf c out} ({(doc.getObjValAs? (Array Json) "steps").toOption.getD #[] |>.size} steps); open it in Proof Theater"
  if let some a := anchor? then
    let some s := w.steps.find? (·.anchor == some a)
      | IO.println s!"no step marked `-- @at {a}` in {file}"; return exitFail
    IO.println (stepText s)
    return exitPass
  if args.contains "--anchors" then
    let anchored := w.steps.filter (·.anchor.isSome)
    if anchored.isEmpty then IO.println s!"no step marked `-- @at …` in {file}"
    for s in anchored do IO.println s!"@{s.anchor.getD ""}  {stepText s}"
    return exitPass
  match line? with
  | some ln =>
    let here := w.steps.filter fun s => s.range.line ≤ ln && ln ≤ s.range.endLine
    let some s := here.back? <|> (w.steps.filter (·.range.line ≤ ln)).back?
      | IO.println s!"no tactic step at or before line {ln}"; return exitPass
    IO.println s!"line {s.range.line}: {s.tactic}  ({s.decl})\n  before:\n{goalsText s.before}"
    IO.println (if s.failed then "  after: this step failed" else s!"  after:\n{goalsText s.after}")
  | none =>
    unless args.contains "--json" do
      -- the steps the stepper shows (no `by` block, no binder of a several-name `intro`), with
      -- the goals after each (open-CP1-engine-requests §5)
      -- each step's goals after it; a step that opens cases says so, and a `| case =>` line shows
      -- the goal it opens, never a bare "0 goals" read as "case closed" (Phase 5)
      for j in stepperSteps w do
        let .ok (s : WStep) := fromJson? (j.setObjVal! "messages" (toJson ([] : List Nat))) | continue
        let tag := (s.anchor.map (s!"  @{·}")).getD "" ++ (s.label.map (s!"  [{·}]")).getD ""
        let first := Text.trim ((s.tactic.splitOn "\n").headD s.tactic)
        let more := if (s.tactic.splitOn "\n").length > 1 then " …" else ""
        let alt := first.startsWith "|"
        let opens := !alt && first.endsWith " with" &&
          ["induction", "cases", "rcases", "match", "obtain", "fun_induction"].any fun (k : String) => first.startsWith k
        let (what, shown) :=
          if s.failed then ("failed", none)
          else if alt then
            let case := ((((first.drop 1).toString.splitOn "=>").headD "").splitOn " ").filter (· != "") |>.headD "?"
            (s!"(opens case {case}: {goalCount s.before.size})", some s.before)
          else if opens then ("(splits the goal into cases; each `|` line below works on one)", none)
          else (s!"->  {goalCount s.after.size}", if s.after.isEmpty then none else some s.after)
        IO.println s!"{s.n}. line {s.range.line}: {first}{more}{tag}  {what}"
        if let some gs := shown then IO.println (goalsText gs)
  return exitPass

/-- The axiom allow-list for a file: its item's (`check.toml` next to it, red-team round 2: a
constructive gate was told `Classical.choice` is "within the allow-list"), else the sidecar's
`<Stem>.check.toml`, else the standard list. -/
def allowListFor (p : FilePath) : IO ((String → Array String) × String) := do
  let item := (p.parent.getD ".") / "check.toml"
  let side := p.withExtension "check.toml"
  for (h, what) in [(item, "this item's allow-list"), (side, "this file's allow-list")] do
    if ← h.pathExists then
      if let .ok cfg ← CheckConfig.load h then return (cfg.allowedAxiomsFor, what)
  return (fun _ => standardAxioms, "the allow-list")

/-- The lines `./prove axioms` prints for these declarations, and whether every one is within its
allow-list. `./prove dev facts` writes them for demos (`generated/out/<key>.axioms.txt`,
open-23-axioms-output-fact). -/
def axiomsLines (decls : Array WDecl) (allowedFor : String → Array String) (listName : String)
    (probe : Bool := false) (recovered : Array String := #[]) : Array String × Bool := Id.run do
  let mut ok := true
  let mut out := #[]
  for d in decls do
    -- a declaration the kernel refused, which Lean kept as an axiom (error recovery): say so,
    -- as `#print axioms` lists it for everything that uses it (open-44-05-hidden-kernel-wording)
    if recovered.contains d.name then
      ok := false
      out := out.push s!"{if probe then "" else d.kind ++ " "}{d.name}: axioms: {d.name} (the kernel refused this declaration{(d.range.map (s!" on line {·.line}")).getD ""}; Lean kept it as an axiom so that the rest of the file could be checked, and every declaration that uses it depends on it)"
      continue
    -- a theorem named in `axioms_by_name` is held to its own list
    let allowed := allowedFor d.name
    let bad := d.axioms.filter fun a => !axiomAllowed allowed d.name a
    let shown := if d.axioms.isEmpty then "none" else ", ".intercalate d.axioms.toList
    let list := Grade.allowedList allowed
    let verdict := if bad.isEmpty then s!"within {listName}" else
      if bad.contains "sorryAx" then "uses sorry" else
        s!"outside {listName} ({list}): {", ".intercalate (bad.map fun a => if recovered.contains a then s!"{a}, a declaration the kernel refused" else a).toList}"
    unless bad.isEmpty do ok := false
    out := out.push s!"{if probe then "" else d.kind ++ " "}{d.name}: axioms: {shown} ({verdict})"
  return (out, ok)

/-- `./prove axioms <file|Name>`: each declaration's axiom closure against the allow-list. -/
def cmdAxioms (c : Ctx) (args : List String) : IO UInt32 := do
  let [arg] := args | throw <| IO.userError "usage: ./prove axioms <file|Name>"
  let p ← absPath arg
  let (allowedFor, listName) ← if ← p.pathExists then allowListFor p
    else pure ((fun _ => standardAxioms), "the allow-list")
  let mut recovered := #[]
  let (decls, probe) ← if ← p.pathExists then do
      let w := (← checkPlainFile c p).2
      -- error recovery's axioms carry the range of the kernel error that names them (`Worker.Decls`)
      let kernelLines := (w.learnerMessages.filter fun m => m.severity == "error" && m.text.startsWith "(kernel)").map (·.range.line)
      recovered := (w.learnerDecls.filter fun d => d.kind == "axiom" && d.range.any (kernelLines.contains ·.line)).map (·.name)
      pure (w.learnerDecls, false)
    else do
      IO.FS.createDirAll c.layout.outDir
      let f := c.layout.outDir / "AxiomsProbe.lean"
      IO.FS.writeFile f s!"set_option linter.defProp false in\nnoncomputable def axiomsProbe := @{arg}\n"
      let (r, w) ← checkPlainFile c f
      unless r.errors.all (·.severity != "error") do throw <| IO.userError s!"usage: no constant {arg} in Init or Std"
      pure (w.learnerDecls.map ({ · with name := arg }), true)
  let (lines, ok) := axiomsLines decls allowedFor listName probe recovered
  for l in lines do IO.println l
  return if ok then exitPass else exitFail

end Prove
