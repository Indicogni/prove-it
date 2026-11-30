-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Course
import Prove.Spawn
import Prove.Workspace
import Prove.Check
import Prove.Dev.Registry
/-!
# Prove.Dev.Labs
Lab data the engine generates (AUTHORING §7.13, §10.5). `./prove dev labs [--check] [<key>…]`
reads the lab models under `labs/models/<lab>/<key>.json` and writes
`generated/labs/<lab>/<key>.json`; `--check` compares instead of writing (CI). Proof Theater and
Goal Tree read `generated/states/` (`dev facts`), so they need nothing here.

* **Tactic Predictor** (Tier A). A model names a course file by its key (`chapters/<key>.lean`, or
  `math/chapters/…`) and, per anchor, the candidate tactics. The worker runs every candidate on
  the goals before the file's own step at that anchor (`Worker.Predict`) and the data records
  each outcome: `progress`, `closed`, `error` or `no-change`, the goals after it, and Lean's
  messages. Problems: a missing anchor, fewer than two candidates, a candidate that does not
  parse.
* **Evaluation Stepper** (Tier B, CI-checked frames). A model lists author-written frames; the
  engine elaborates one `example … : frame_i = frame_(i+1) := rfl` per step after the model's
  source file and records which steps hold by `rfl`. A step marked `"stuck": true` must fail, and
  its data carries Lean's real message (the `0 + n` case); any other failing step, a stuck step
  that holds, and a stepped function of the model's source file (`functions`) defined by
  well-founded recursion (§7.5) are problems. The
  first frame's `#eval` value is recorded when the frames mention no variable.

Each data file stays under the §7.13 budget (150 KB; the check is on the uncompressed size).
Owner: engine owner.
-/

namespace Prove
open Common System Lean

def labsModelsDir (c : Ctx) (lab : String) : FilePath := c.layout.root / "labs" / "models" / lab
def labsDataFile (c : Ctx) (lab key : String) : FilePath :=
  c.layout.generatedDir / "labs" / lab / s!"{key}.json"

/-- The §7.13 budget per lab data file. -/
def labBudget : Nat := 150 * 1024

/-- Every `<key>.json` under a folder, as keys (`05-connectives/demos/NotGoalMoves`). -/
partial def modelKeys (dir : FilePath) (pre : String := "") : IO (Array String) := do
  let mut out := #[]
  for n in ← listDir dir do
    if n.startsWith "." then continue
    if ← (dir / n).isDir then out := out ++ (← modelKeys (dir / n) s!"{pre}{n}/")
    else if n.endsWith ".json" then out := out.push s!"{pre}{(n.dropEnd 5).toString}"
  return out

/-- The course file of a key: `chapters/<key>.lean` in either package. -/
def sourceOfKey (c : Ctx) (key : String) : IO (Option (FilePath × Package)) := do
  for p in [Package.core, .math] do
    let f := c.layout.chaptersDir p / s!"{key}.lean"
    if ← f.pathExists then return some (f, p)
  return none

/-- Run the worker on a course file (states on), with optional extra arguments. -/
def runCourseFile (c : Ctx) (pkg : Package) (file : FilePath) (predict : Option FilePath := none) :
    IO (Except String WorkerOutput) := do
  let ws ← Workspace.create c ((file.fileStem.getD "lab"))
  try
    let out := ws.dir / "lab.worker.json"
    let a : WorkerArgs := { file := file.toString, out := out.toString, moduleName := file.fileStem,
                            root := some c.layout.root.toString, predict := predict.map toString }
    let r ← runWorker c pkg a.toArgs maxTimeout
    if r.timedOut then return .error s!"{relOf c file}: timed out"
    if r.exitCode != some 0 then return .error s!"{relOf c file}: the worker failed: {capText r.stderr 2000}"
    WorkerOutput.load out
  finally ws.remove

def msgJson (m : WMessage) : Json := Json.mkObj [("severity", m.severity), ("text", m.text)]

/-! ## Tactic Predictor -/

/-- One Tactic Predictor data file from its model; `(problems, document)`. -/
def predictorData (c : Ctx) (key : String) : IO (Array String × Option Json) := do
  let modelPath := labsModelsDir c "tactic-predictor" / s!"{key}.json"
  let model ← readJson modelPath
  let rel := relOf c modelPath
  let some (src, pkg) ← sourceOfKey c key
    | return (#[s!"{rel}: no course file chapters/{key}.lean"], none)
  let anchors := jArr model "anchors"
  let mut ps := #[]
  if anchors.isEmpty then ps := ps.push s!"{rel}: a model needs `anchors`"
  for a in anchors do
    if (jStrs a "candidates").size < 2 then ps := ps.push s!"{rel}: anchor {jStr a "anchor"} needs at least two candidates"
  let w ← match ← runCourseFile c pkg src (some modelPath) with
    | .ok w => pure w
    | .error e => return (ps.push e, none)
  let mut out := #[]
  for a in anchors do
    let anchor := jStr a "anchor"
    let some p := w.predictions.find? (·.anchor == anchor)
      | ps := ps.push s!"{rel}: {relOf c src} has no tactic step at anchor `{anchor}` (`-- @at {anchor}`)"; continue
    for cand in p.candidates do
      if cand.messages.any (·.text.startsWith "<parse>") then
        ps := ps.push s!"{rel}: candidate `{cand.tactic}` at {anchor} does not parse: {((cand.messages[0]?.map (·.text)).getD "").drop 8}"
    let cands := p.candidates.map fun cand => Json.mkObj [("tactic", cand.tactic), ("result", cand.result),
      ("after", toJson cand.after), ("messages", Json.arr (cand.messages.map msgJson))]
    out := out.push (Json.mkObj [("anchor", anchor), ("prompt", (a.getObjValAs? String "prompt").toOption.getD ""),
      ("decl", p.decl), ("line", p.range.line), ("before", toJson p.before), ("candidates", Json.arr cands)])
    IO.println s!"  {anchor} (line {p.range.line}): {", ".intercalate (p.candidates.toList.map fun c => s!"`{c.tactic}` {c.result}")}"
  let decl := ((w.predictions[0]?).map (·.decl)).getD ""
  return (ps, some (Json.mkObj [("v", 1), ("toolchain", Lean.githash), ("file", key), ("decl", decl),
    ("anchors", Json.arr out)]))

/-! ## Evaluation Stepper -/

/-- The check file of a stepper model: the source file's text (imports first, with `import Lean`
for the well-founded-recursion lint), then one `example` per step and the lint itself. Returns
the text and, per step, the line of its `example`. -/
def stepperFile (srcText : String) (opens binders : String) (frames : Array String)
    (functions : Array String) : String × Array Nat := Id.run do
  let ls := Text.splitLines srcText
  let imports := ls.filter (Text.trim · |>.startsWith "import ")
  let body := ls.filter fun l => !(Text.trim l).startsWith "import "
  let mut out := #["import Lean"] ++ imports ++ body ++ #["", "section ProveItStepper"]
  unless opens.isEmpty do out := out.push s!"open {opens}"
  let mut lines := #[]
  for i in [0:frames.size - 1] do
    out := out.push s!"example {binders} : ({frames[i]!}) = ({frames[i + 1]!}) := rfl"
    lines := lines.push out.size
  if binders.isEmpty && !frames.isEmpty then out := out.push s!"#eval ({frames[0]!})"
  out := out.push "end ProveItStepper"
  for f in functions do
    out := out ++ #["", "open Lean in", "#eval show CoreM Unit from do",
      s!"  match (← getEnv).find? `{f} with",
      s!"  | some (.defnInfo d) => IO.println (if (Lean.Elab.WF.eqnInfoExt.find? (← getEnv) `{f}).isSome || d.value.getUsedConstants.any (Name.isPrefixOf `WellFounded) then \"@stepper wf {f}\" else \"@stepper ok {f}\")",
      s!"  | _ => IO.println \"@stepper missing {f}\""]
  return ("\n".intercalate out.toList ++ "\n", lines)

/-- One Evaluation Stepper data file from its model; `(problems, document)`. -/
def stepperData (c : Ctx) (key : String) : IO (Array String × Option Json) := do
  let modelPath := labsModelsDir c "evaluation-stepper" / s!"{key}.json"
  let model ← readJson modelPath
  let rel := relOf c modelPath
  let frames := jArr model "frames"
  let exprs := frames.map (jStr · "expr")
  let functions := jStrs model "functions"
  let mut ps := #[]
  if frames.size < 2 then ps := ps.push s!"{rel}: a model needs at least two frames"
  if exprs.any (·.isEmpty) then ps := ps.push s!"{rel}: every frame needs `expr`"
  let source := jStr model "source"
  if functions.isEmpty && !source.isEmpty then
    ps := ps.push s!"{rel}: name the functions of {source} that the frames step in `functions` (full names), for the well-founded-recursion lint"
  unless ps.isEmpty do return (ps, none)
  let (srcText, pkg) ← if source.isEmpty then pure ("", Package.core) else
    match ← sourceOfKey c source with
    | some (f, p) => pure (← IO.FS.readFile f, p)
    | none => return (#[s!"{rel}: no course file chapters/{source}.lean"], none)
  let (text, lines) := stepperFile srcText (" ".intercalate (jStrs model "open").toList)
    (jStr model "binders") exprs functions
  let ws ← Workspace.create c "stepper"
  let w ← try
      let file := ws.dir / "Stepper.lean"
      IO.FS.writeFile file text
      runCourseFile c pkg file
    finally ws.remove
  let w ← match w with
    | .ok w => pure w
    | .error e => return (#[s!"{rel}: {e}"], none)
  -- the source file itself must elaborate: a step can only be judged on working definitions
  let srcLines := (Text.splitLines srcText).size
  for m in w.errors .learner do
    if m.range.line ≤ srcLines + 2 then ps := ps.push s!"{rel}: the source does not elaborate (line {m.range.line}: {(m.text.splitOn "\n").headD ""})"
  for f in functions do
    let said := w.messages.filter fun m => (m.text.splitOn s!"@stepper ").length > 1 && (m.text.splitOn s!" {f}").length > 1
    if said.any fun m => (m.text.splitOn "@stepper wf").length > 1 then
      ps := ps.push s!"{rel}: `{f}` is defined by well-founded recursion, so its steps do not reduce by `rfl`; use structural recursion for a Stepper model (§7.5)"
    else if said.isEmpty || said.any fun m => (m.text.splitOn "@stepper missing").length > 1 then
      ps := ps.push s!"{rel}: no definition `{f}` (give its full name)"
  let mut steps := #[]
  for h : i in [0:lines.size] do
    let errs := (w.errors .learner).filter (·.range.line == lines[i])
    let stuck := ((frames[i + 1]!).getObjValAs? Bool "stuck").toOption.getD false
    if stuck && errs.isEmpty then
      ps := ps.push s!"{rel}: step {i + 1} (`{exprs[i]!}` to `{exprs[i + 1]!}`) is marked stuck, but it holds by `rfl`"
    if !stuck && !errs.isEmpty then
      ps := ps.push s!"{rel}: step {i + 1} (`{exprs[i]!}` to `{exprs[i + 1]!}`) does not hold by `rfl`: {(errs[0]!.text.splitOn "\n").headD ""}"
    steps := steps.push (Json.mkObj [("from", exprs[i]!), ("to", exprs[i + 1]!),
      ("by", if errs.isEmpty then "rfl" else "stuck"),
      ("note", (frames[i + 1]!.getObjValAs? String "note").toOption.getD ""),
      ("message", match errs[0]? with | some m => toJson m.text | none => Json.null)])
  let value := (w.evals.find? fun e => (e.text.splitOn "@stepper").length == 1).map (·.text)
  IO.println s!"  {steps.size} steps: {", ".intercalate ((steps.toList.map fun s => (s.getObjValAs? String "by").toOption.getD ""))}"
  return (ps, some (Json.mkObj [("v", 1), ("toolchain", Lean.githash), ("source", source),
    ("frames", Json.arr (exprs.map toJson)), ("steps", Json.arr steps),
    ("value", match value with | some v => toJson v | none => Json.null)]))

/-- `./prove dev labs [--check] [<key>…]`: write or check the generated lab data. -/
def cmdDevLabs (c : Ctx) (args : List String) : IO UInt32 := do
  let check := args.contains "--check"
  let only := args.filter (!·.startsWith "--")
  let mut ok := true
  let mut n := 0
  for (lab, gen) in [("tactic-predictor", predictorData), ("evaluation-stepper", stepperData)] do
    for key in ← modelKeys (labsModelsDir c lab) do
      unless only.isEmpty || only.contains key do continue
      n := n + 1
      IO.println s!"{lab}: {key}"
      let (ps, doc) ← gen c key
      for p in ps do IO.eprintln s!"problem: {p}"
      unless ps.isEmpty do ok := false; continue
      let some doc := doc | continue
      let size := (doc.pretty ++ "\n").utf8ByteSize
      if size > labBudget then
        IO.eprintln s!"problem: generated/labs/{lab}/{key}.json is {size / 1024} KB, over the {labBudget / 1024} KB budget (§7.13); split the model"
        ok := false; continue
      ok := (← writeOrCheck c (labsDataFile c lab key) doc check) && ok
  if n == 0 then IO.println "no lab models under labs/models/{tactic-predictor,evaluation-stepper}/"
  return if ok then exitPass else exitFail

end Prove
