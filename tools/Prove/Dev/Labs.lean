-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Course
import Prove.Spawn
import Prove.Workspace
import Prove.Check
import Prove.Dev.Registry
import Grade.Mutation
import Prove.Cmd.Deps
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
* **Evaluation Stepper** (Tier B, CI-checked frames). One model format for the engine and the
  site (DECISIONS/open-01-stepper-model-format.md): `source` (a repository path), `defs`, `open`
  and `traces`. The engine elaborates one `example … : frame_i = frame_(i+1) := rfl` per
  neighbouring pair after the model's source file, and one `example … : claim := rfl` per stuck
  trace, which must fail (its data carries Lean's real message, the `0 + n` case). A failing
  pair, a stuck claim that holds, and a def defined by well-founded recursion (§7.5) are
  problems.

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
      -- a message no learner meets in the editor (open-20-requests §7)
      if cand.messages.any fun m => (m.text.splitOn "internal exception").length > 1 then
        ps := ps.push s!"{rel}: candidate `{cand.tactic}` at {anchor} recorded an internal exception, which the editor never shows; choose another candidate"
    let cands := p.candidates.map fun cand => Json.mkObj [("tactic", cand.tactic), ("result", cand.result),
      ("after", toJson cand.after), ("messages", Json.arr (cand.messages.map msgJson))]
    out := out.push (Json.mkObj [("anchor", anchor), ("prompt", (a.getObjValAs? String "prompt").toOption.getD ""),
      ("decl", p.decl), ("line", p.range.line), ("before", toJson p.before), ("candidates", Json.arr cands)])
    IO.println s!"  {anchor} (line {p.range.line}): {", ".intercalate (p.candidates.toList.map fun c => s!"`{c.tactic}` {c.result}")}"
  let decl := ((w.predictions[0]?).map (·.decl)).getD ""
  -- `mode` (§10.5): `tactic` (default), `rewrite` (candidates are rewrites; the learner predicts
  -- the goal) or `territory` (the learner picks the tactic that closes the goal)
  let mode := (model.getObjValAs? String "mode").toOption.getD "tactic"
  unless ["tactic", "rewrite", "territory"].contains mode do ps := ps.push s!"{rel}: `mode` is tactic, rewrite or territory"
  if mode == "territory" then
    for a in out do
      unless (jArr a "candidates").any (jStr · "result" == "closed") do
        ps := ps.push s!"{rel}: anchor {jStr a "anchor"}: territory mode needs a candidate that closes the goal"
  return (ps, some (Json.mkObj ([("v", toJson (1 : Nat)), ("toolchain", toJson Lean.githash), ("file", toJson key), ("decl", toJson decl)] ++
    (if mode == "tactic" then [] else [("mode", toJson mode)]) ++ [("anchors", Json.arr out)])))

/-! ## Evaluation Stepper -/

/-- One trace of a Stepper model (the format the site reads, `site/lib/labdata.mjs`). -/
structure StepTrace where
  id : String
  binders : String
  type : String
  frames : Array String
  /-- The claim a stuck trace says `rfl` cannot prove. -/
  stuck : Option String

/-- The check file of a stepper model: the source file's text (imports first, with `import Lean`
for the well-founded-recursion lint), then one `example` per neighbouring pair of frames and one
per stuck claim, then the lint. Returns the text and, per trace, the lines of its pair examples
and of its stuck example. -/
def stepperFile (srcText : String) (opens : String) (traces : Array StepTrace)
    (functions : Array (String × Array String)) : String × Array (Array Nat × Option Nat) := Id.run do
  let ls := Text.splitLines srcText
  let imports := ls.filter (Text.trim · |>.startsWith "import ")
  let body := ls.filter fun l => !(Text.trim l).startsWith "import "
  let mut out := #["import Lean"] ++ imports ++ body ++ #["", "section ProveItStepper"]
  unless opens.isEmpty do out := out.push s!"open {opens}"
  let mut lines := #[]
  for t in traces do
    let ty := if t.type.isEmpty then "" else s!" : {t.type}"
    let b := if t.binders.isEmpty then "" else s!" {t.binders}"
    let mut ps := #[]
    for i in [0:t.frames.size - 1] do
      out := out.push s!"example{b} : (({t.frames[i]!}){ty}) = (({t.frames[i + 1]!}){ty}) := rfl"
      ps := ps.push out.size
    let st ← match t.stuck with
      | some claim => out := out.push s!"example{b} : {claim} := rfl"; pure (some out.size)
      | none => pure none
    lines := lines.push (ps, st)
  out := out.push "end ProveItStepper"
  for (short, names) in functions do
    let tries := " <|> ".intercalate (names.toList.map fun n => s!"(← getEnv).find? `{n}")
    out := out ++ #["", "open Lean in", "#eval show CoreM Unit from do",
      s!"  match ({tries}) with",
      s!"  | some (.defnInfo d) => IO.println (if (Lean.Elab.WF.eqnInfoExt.find? (← getEnv) d.name).isSome || d.value.getUsedConstants.any (Name.isPrefixOf `WellFounded) then \"@stepper wf {short}\" else \"@stepper ok {short}\")",
      s!"  | _ => IO.println \"@stepper missing {short}\""]
  return ("\n".intercalate out.toList ++ "\n", lines)

/-- One Evaluation Stepper data file from its model; `(problems, document)`. The model is the one
format the site reads too (`site/lib/labdata.mjs`, `checkStepperModel`): `source` (a repository
path), `defs` (the functions the frames unfold, short names under `open`), `open` (one namespace)
and `traces` (`id`, `title`, `binders?`, `type?`, `frames: [{ expr, why? }]`, and for a stuck trace
`stuck: { claim, why, out }`). Every neighbouring pair of frames must hold by `rfl`, every stuck
claim must fail `rfl`, and no def may be defined by well-founded recursion (§7.5). -/
def stepperData (c : Ctx) (key : String) : IO (Array String × Option Json) := do
  let modelPath := labsModelsDir c "evaluation-stepper" / s!"{key}.json"
  let model ← readJson modelPath
  let rel := relOf c modelPath
  let source := jStr model "source"
  let opens := jStr model "open"
  let defs := jStrs model "defs"
  let traces : Array StepTrace := (jArr model "traces").map fun t =>
    { id := jStr t "id", binders := jStr t "binders", type := jStr t "type",
      frames := (jArr t "frames").map (jStr · "expr"),
      stuck := match t.getObjVal? "stuck" with
        | .ok st => some (jStr st "claim")
        | .error _ => none }
  let mut ps := #[]
  if traces.isEmpty then ps := ps.push s!"{rel}: a model needs `traces` (the site's format: id, title, frames, stuck)"
  if source.isEmpty then ps := ps.push s!"{rel}: a model needs `source`, the repository path of the file that defines its functions"
  if defs.isEmpty then ps := ps.push s!"{rel}: name the functions the frames unfold in `defs`, for the well-founded-recursion lint"
  for t in traces do
    if t.frames.any (·.isEmpty) then ps := ps.push s!"{rel}: trace {t.id}: every frame needs `expr`"
    if t.frames.size < 2 && t.stuck.isNone then ps := ps.push s!"{rel}: trace {t.id}: a trace that is not stuck needs at least two frames"
    if t.stuck.any (·.isEmpty) then ps := ps.push s!"{rel}: trace {t.id}: a stuck trace needs `stuck.claim`"
  unless ps.isEmpty do return (ps, none)
  let srcPath := c.layout.root / source
  unless ← srcPath.pathExists do return (#[s!"{rel}: source {source} is not a file in the repository"], none)
  let srcText ← IO.FS.readFile srcPath
  let pkg := if source.startsWith "math/" then Package.math else .core
  let functions := defs.map fun d => (d, if opens.isEmpty then #[d] else #[s!"{opens}.{d}", d])
  let (text, lines) := stepperFile srcText opens traces functions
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
  for (f, _) in functions do
    let said := w.messages.filter fun m => (m.text.splitOn s!"@stepper ").length > 1 && (m.text.splitOn s!" {f}").length > 1
    if said.any fun m => (m.text.splitOn "@stepper wf").length > 1 then
      ps := ps.push s!"{rel}: `{f}` is defined by well-founded recursion, so its steps do not reduce by `rfl`; use structural recursion for a Stepper model (§7.5)"
    else if said.isEmpty || said.any fun m => (m.text.splitOn "@stepper missing").length > 1 then
      ps := ps.push s!"{rel}: {source} defines no function `{f}`{if opens.isEmpty then "" else s!" (looked for `{opens}.{f}` and `{f}`)"}"
  let firstErr := fun (ln : Nat) => ((w.errors .learner).filter (·.range.line == ln))[0]?
  let mut out := #[]
  let mut summary := #[]
  for (t, (pairLines, stuckLine)) in traces.zip lines do
    let mut steps := #[]
    for h : i in [0:pairLines.size] do
      let err := firstErr pairLines[i]
      if let some m := err then
        ps := ps.push s!"{rel}: trace {t.id}, step {i + 1} (`{t.frames[i]!}` to `{t.frames[i + 1]!}`) does not hold by `rfl`: {(m.text.splitOn "\n").headD ""}"
      steps := steps.push (Json.mkObj [("from", t.frames[i]!), ("to", t.frames[i + 1]!), ("by", if err.isNone then "rfl" else "fails")])
    let stuck ← match t.stuck, stuckLine with
      | some claim, some ln =>
        match firstErr ln with
        | some m => pure (Json.mkObj [("claim", claim), ("message", m.text)])
        | none =>
          ps := ps.push s!"{rel}: trace {t.id} is marked stuck, but `{claim}` holds by `rfl`"
          pure Json.null
      | _, _ => pure Json.null
    summary := summary.push s!"{t.id} {steps.size} step{if steps.size == 1 then "" else "s"}{if t.stuck.isSome then ", stuck" else ""}"
    out := out.push (Json.mkObj [("id", t.id), ("steps", Json.arr steps), ("stuck", stuck)])
  IO.println s!"  {", ".intercalate summary.toList}"
  return (ps, some (Json.mkObj [("v", 1), ("toolchain", Lean.githash), ("source", source), ("traces", Json.arr out)]))

/-! ## Spot the Plausible Proof -/

/-- The fixture of a plausible-proof key: `file` in the model (a repository path), else the first
`.lean.txt` or `.lean` under `chapters/<key>/output/` (an AI item), else `chapters/<key>.lean`. -/
def plausibleFixture (c : Ctx) (key file : String) : IO (Option FilePath) := do
  if !file.isEmpty then
    let p := c.layout.root / file
    return if ← p.pathExists then some p else none
  for pkg in [Package.core, .math] do
    let out := c.layout.chaptersDir pkg / key / "output"
    if ← out.isDir then
      let fs : Array String := (← listDir out).filter fun n => n.endsWith ".lean.txt" || n.endsWith ".lean"
      if let some (n : String) := fs[0]? then return some (out / n)
  return (← sourceOfKey c key).map (·.1)

/-- One Spot the Plausible Proof data file (`site/lib/labdata.mjs`, `checkPlausible`) from its
model `labs/models/plausible-proof/<key>.json`: `{ v: 1, file?, claim?, lines?: [from, to], tags,
tag?, suspect: [{ lines, why }], probes?: [{ tool, code }] }`. The claim defaults to the first bold
line of the item's `output/MESSAGE.md`, the tag to the first of its README's `tags`. The verdicts
come from real runs on a copy of the fixture: Lean's messages, `./prove axioms` on each theorem,
and each probe (Lean lines appended after the fixture, such as an `#eval` of a claim); a probe
flags when it errs or prints `false`. -/
def plausibleData (c : Ctx) (key : String) : IO (Array String × Option Json) := do
  let modelPath := labsModelsDir c "plausible-proof" / s!"{key}.json"
  let model ← readJson modelPath
  let rel := relOf c modelPath
  let some fx ← plausibleFixture c key (jStr model "file")
    | return (#[s!"{rel}: no fixture: set `file`, or put it under chapters/{key}/output/"], none)
  let text ← IO.FS.readFile fx
  let all := Text.splitLines text
  let itemDir := fx.parent.bind (·.parent) |>.getD c.layout.root
  let readme := itemDir / "README.md"
  let fm ← if (fx.parent.bind (·.fileName)) == some "output" && (← readme.pathExists) then
      pure (FrontMatter.parse (← IO.FS.readFile readme)).toOption else pure none
  let msgFile := itemDir / "output" / "MESSAGE.md"
  let bold ← if ← msgFile.pathExists then
      pure ((Text.splitLines (← IO.FS.readFile msgFile)).findSome? fun l =>
        let t := Text.trim l
        if t.startsWith "**" && t.endsWith "**" && t.length > 4 then some ((t.drop 2).dropEnd 2).toString else none)
    else pure none
  let claim := (if (jStr model "claim").isEmpty then bold else some (jStr model "claim")).getD ""
  let tags := jStrs model "tags"
  let tag := if (jStr model "tag").isEmpty then ((fm.bind (·.list? "tags")).bind (·[0]?)).getD "" else jStr model "tag"
  let mut ps := #[]
  if claim.isEmpty then ps := ps.push s!"{rel}: no claim: set `claim`, or give output/MESSAGE.md a bold first claim"
  if tag.isEmpty then ps := ps.push s!"{rel}: no answer tag: set `tag`, or the item README's `tags`"
  if tags.size < 2 || !tags.contains tag then ps := ps.push s!"{rel}: `tags` offers at least two tags, one of them the answer `{tag}`"
  -- the lines shown: `lines: [from, to]`, else from the first line that is not a comment or blank
  let range := ((model.getObjValAs? (Array Nat) "lines").toOption).getD #[]
  let start := match range[0]? with
    | some a => a
    | none => ((all.toList.zipIdx.find? fun (l, _) => let t := Text.trim l; !t.isEmpty && !t.startsWith "--" && !t.startsWith "<!--").map (·.2 + 1)).getD 1
  let stop := (range[1]?).getD all.size
  let shown := ((all.toList.zipIdx.filter fun (_, i) => start ≤ i + 1 && i + 1 ≤ stop).map fun (l, i) => (i + 1, l)).toArray
  let shown := shown.reverse.toList.dropWhile (Text.isBlank ·.2) |>.reverse.toArray
  let suspect := jArr model "suspect"
  for sx in suspect do
    let ls := (sx.getObjValAs? (Array Nat) "lines").toOption.getD #[]
    if ls.isEmpty || ls.any (fun n => !shown.any (·.1 == n)) then ps := ps.push s!"{rel}: each `suspect` entry names shown line numbers ({(shown[0]?.map (·.1)).getD start} to {(shown.back?.map (·.1)).getD stop})"
  unless ps.isEmpty do return (ps, none)
  -- real runs on a copy of the fixture, with the probes appended
  let probes := jArr model "probes"
  let src := text ++ (if text.endsWith "\n" then "" else "\n")
  let mut full := src
  let mut probeAt : Array Nat := #[]
  for pr in probes do
    full := full ++ "\n"
    probeAt := probeAt.push ((full.toList.count '\n') + 1)
    full := full ++ jStr pr "code" ++ "\n"
  let pkg := if (relOf c fx).startsWith "math/" then Package.math else .core
  let ws ← Workspace.create c "plausible"
  let w ← try
      let file := ws.dir / "Fixture.lean"
      IO.FS.writeFile file full
      let out := ws.dir / "fixture.worker.json"
      let a : WorkerArgs := { file := file.toString, out := out.toString, moduleName := some "Fixture",
                              learnerEnd := (src.toList.count '\n'), root := some c.layout.root.toString, states := false, denyIO := true }
      let r ← runWorker c pkg a.toArgs maxTimeout
      if r.timedOut then pure (.error s!"{relOf c fx}: timed out") else WorkerOutput.load out
    finally ws.remove
  let w ← match w with
    | .ok w => pure w
    | .error e => return (#[s!"{rel}: {e}"], none)
  let fxRel := relOf c fx
  let firstLine := fun (t : String) => (t.splitOn "\n").headD ""
  let built := w.learnerMessages.filter (·.severity != "information")
  let buildSays := if built.isEmpty then "no errors, no warnings" else
    "\n".intercalate (built.toList.map fun m => s!"{fxRel}:{m.range.line}: {m.severity}: {firstLine m.text}")
  let thms := w.learnerDecls.filter (·.kind == "theorem")
  let axSays := "\n".intercalate (thms.toList.map fun d =>
    s!"theorem {d.name}: axioms: {if d.axioms.isEmpty then "none" else ", ".intercalate d.axioms.toList}")
  let mut verdicts := #[
    Json.mkObj [("tool", "Lean (the build)"), ("says", buildSays),
                ("flag", built.any fun m => m.severity == "error" || (m.text.splitOn "sorry").length > 1)],
    Json.mkObj [("tool", "./prove axioms"), ("says", if thms.isEmpty then "no theorem in the file" else axSays),
                ("flag", thms.any fun d => d.axioms.any (!standardAxioms.contains ·))]]
  for (pr, ln) in probes.zip probeAt do
    let inProbe := fun (r : Range) => r.line ≥ ln && r.line < ln + (Text.splitLines (jStr pr "code")).size
    -- an `#eval`'s value, and the reply of `#print axioms`, `#check` and `#print` (information
    -- messages that are no `#eval`'s: open-12-05-print-axioms-probe §1)
    let evs := w.evals.filter fun e => inProbe e.range
    let ms := w.messages.filter fun m => m.part == .appended && inProbe m.range &&
      (m.severity != "information" || !evs.any fun e => e.range.line ≤ m.range.line && m.range.line ≤ e.range.endLine)
    let says := "\n".intercalate ((ms.map (Text.trim ·.text)) ++ evs.map (Text.trim ·.text)).toList
    if says.isEmpty then ps := ps.push s!"{rel}: probe `{jStr pr "code"}` printed nothing"
    -- a `#print axioms` reply that names an axiom outside the standard three flags
    let extra := ms.any fun m => m.severity == "information" && (m.text.splitOn "depends on axioms").length > 1 &&
      ((m.text.splitOn "sorryAx").length > 1 || (m.text.splitOn "_native").length > 1 ||
        ((m.text.splitOn "[").getD 1 "" |>.splitOn "]" |>.headD "" |>.splitOn ", ").any fun a =>
          !a.isEmpty && !standardAxioms.contains (Text.trim a))
    verdicts := verdicts.push (Json.mkObj [("tool", jStr pr "tool"), ("says", says),
      ("flag", ms.any (·.severity == "error") || evs.any (Text.trim ·.text == "false") || extra)])
  IO.println s!"  {shown.size} lines; {", ".intercalate (verdicts.toList.map fun v => s!"{jStr v "tool"}{if (v.getObjValAs? Bool "flag").toOption.getD false then " flags" else " clear"}")}"
  return (ps, some (Json.mkObj [("v", 1), ("toolchain", Lean.githash),
    ("item", match fm.bind (·.str? "id") with | some i => toJson i | none => Json.null),
    ("file", fxRel), ("claim", claim),
    ("lines", Json.arr (shown.map fun (n, t) => Json.mkObj [("n", n), ("text", t)])),
    ("suspect", Json.arr suspect), ("tags", toJson tags), ("tag", tag), ("verdicts", Json.arr verdicts)]))

/-! ## Mutation Arena -/

/-- One Mutation Arena data file from its model `labs/models/mutation-arena/<key>.json`:
`{ v: 1, source, impl, statements: [{ name, label? }], inputs?, mutants?, max? }`. `source` is the
repository path of a file that defines the implementation and each candidate statement
(`def name (f : …) : Prop := ∀ x, …`, decidable); `mutants` is a folder of hand mutants laid out
as an item's (`M<k>/<File>.lean` and `WHAT.md`). The engine makes the systematic mutants (§8.8,
the first `max` that elaborate, default 12) and decides each statement on the implementation and
on every mutant, over `inputs` when given (the same probes as `./prove mutate`). A statement that
rejects the implementation itself, or that `decide` cannot evaluate, is a problem. -/
def arenaData (c : Ctx) (key : String) : IO (Array String × Option Json) := do
  let modelPath := labsModelsDir c "mutation-arena" / s!"{key}.json"
  let model ← readJson modelPath
  let rel := relOf c modelPath
  let source := jStr model "source"
  let impl := jStr model "impl"
  let inputs := jStr model "inputs"
  let maxN := ((model.getObjValAs? Nat "max").toOption).getD 12
  let stmts := jArr model "statements"
  let mut ps := #[]
  if source.isEmpty || impl.isEmpty then ps := ps.push s!"{rel}: a model needs `source` (a repository path) and `impl`"
  if stmts.size < 2 then ps := ps.push s!"{rel}: a model needs at least two candidate `statements`"
  unless ps.isEmpty do return (ps, none)
  let srcPath := c.layout.root / source
  unless ← srcPath.pathExists do return (#[s!"{rel}: source {source} is not a file in the repository"], none)
  let text ← IO.FS.readFile srcPath
  let lines := Text.splitLines text
  let some (a, b) := Mutation.implBlock? lines impl
    | return (#[s!"{rel}: {source} has no `def {impl}`"], none)
  let block := "\n".intercalate (lines.extract a (b + 1)).toList
  let ns := Mutation.fileNamespace text
  let cands := Mutation.candidates block
  let (hand, hp) ← if (jStr model "mutants").isEmpty then pure (#[], #[]) else
    loadHandMutantsIn (c.layout.root / jStr model "mutants") impl
  ps := ps ++ hp.map (s!"{rel}: " ++ ·)
  let sys := cands.mapIdx fun i k => (s!"sm{i + 1}", k.text)
  let hm := hand.mapIdx fun i h => (s!"hm{i + 1}", h.block)
  let muts := #[("orig", block)] ++ sys ++ hm
  let pkg := if source.startsWith "math/" then Package.math else .core
  -- one reference run per statement: which mutants it rejects
  let mut verdicts : Array (Array ProbeResult) := #[]
  let mut stmtJson := #[]
  for st in stmts do
    let name := jStr st "name"
    let some (sa, sb) := Mutation.implBlock? lines name
      | ps := ps.push s!"{rel}: {source} has no `def {name}`"; continue
    match ← runProbes c pkg "arena" text ns impl muts name inputs heartbeatCap maxTimeout with
    | .error e => ps := ps.push s!"{rel}: statement `{name}`: {e}"
    | .ok res =>
      let some orig := res[0]? | ps := ps.push s!"{rel}: statement `{name}`: no result"; continue
      unless orig.elaborated do ps := ps.push s!"{rel}: `{impl}` does not elaborate as a copy; check {source} first"
      if orig.killed then ps := ps.push s!"{rel}: statement `{name}` rejects `{impl}` itself: it is false for the implementation"
      let undecided := (res.zip muts).filter fun (r, _) => r.elaborated && !r.killed &&
        r.probeError.any (!Grade.survivedText ·)
      if let some (r, (m, _)) := undecided[0]? then
        let why := if r.probeError.any Grade.evalProblemText then "write it with a bounded domain or give `inputs`"
          else s!"its probe does not elaborate ({Grade.oneLine (r.probeError.getD "") 200}); write it as `∀ x, …`"
        ps := ps.push s!"{rel}: statement `{name}` cannot be decided on {if m == "orig" then impl else "a mutant"}: {why}"
      verdicts := verdicts.push res
      stmtJson := stmtJson.push (Json.mkObj [("name", name), ("label", jStr st "label"),
        ("text", "\n".intercalate (lines.extract sa (sb + 1)).toList)])
  unless ps.isEmpty do return (ps, none)
  -- the systematic mutants kept: the first `max` that elaborate (every run elaborates the same ones)
  let first := verdicts[0]!
  let keptSys := ((sys.zip (first.extract 1 (1 + sys.size))).toList.zip cands.toList |>.filter (·.1.2.elaborated)).take maxN
  let mut mutJson := #[]
  let mut k := 0
  for ((((n, mtext), _), cand)) in keptSys do
    k := k + 1
    let idx := 1 + (sys.findIdx? (·.1 == n)).getD 0
    mutJson := mutJson.push (Json.mkObj [("id", s!"S{k}"), ("kind", "systematic"), ("line", a + 1 + cand.line),
      ("before", cand.before), ("after", cand.after), ("text", mtext),
      ("killedBy", toJson ((stmtJson.zip verdicts).filterMap fun (sj, r) => if (r[idx]?.map (·.killed)).getD false then some (jStr sj "name") else none))])
  for h : i in [0:hand.size] do
    let idx := 1 + sys.size + i
    unless (first[idx]?.map (·.elaborated)).getD false do
      ps := ps.push s!"{rel}: the hand mutant {hand[i].folder} does not elaborate"; continue
    mutJson := mutJson.push (Json.mkObj [("id", s!"H{i + 1}"), ("kind", "hand"), ("what", hand[i].what),
      ("text", hand[i].block),
      ("killedBy", toJson ((stmtJson.zip verdicts).filterMap fun (sj, r) => if (r[idx]?.map (·.killed)).getD false then some (jStr sj "name") else none))])
  let survivors := mutJson.filter fun m => (jStrs m "killedBy").isEmpty
  IO.println s!"  {mutJson.size} mutants ({keptSys.length} systematic, {hand.size} hand), {stmtJson.size} statements; {survivors.size} survive every statement"
  return (ps, some (Json.mkObj [("v", 1), ("toolchain", Lean.githash), ("source", source), ("impl", impl),
    ("implText", block), ("inputs", inputs), ("statements", Json.arr stmtJson), ("mutants", Json.arr mutJson)]))

/-! ## Blueprint Viewer -/

/-- A Blueprint Viewer model (`stages`: repository paths of the same development at successive
points, statements first) gives one graph per stage (`Prove.depsGraph`); problems: a missing file,
a stage with an error. -/
def blueprintData (c : Ctx) (key : String) : IO (Array String × Option Json) := do
  let m ← readJson (labsModelsDir c "blueprint-viewer" / s!"{key}.json")
  let stages := jStrs m "stages"
  if stages.isEmpty then return (#[s!"{key}: the model lists no `stages`"], none)
  let mut ps := #[]
  let mut gs := #[]
  for s in stages do
    let p := c.layout.root / s
    unless ← p.pathExists do ps := ps.push s!"{key}: stage {s} does not exist"; continue
    let g ← depsOf c p
    if (g.getObjValAs? Nat "errors").toOption.getD 0 > 0 then ps := ps.push s!"{key}: stage {s} has an error (./prove check {s})"
    gs := gs.push g
  return (ps, some (Json.mkObj [("v", 1), ("toolchain", Lean.githash), ("key", key),
    ("title", jStr m "title"), ("stages", Json.arr gs)]))

/-- `./prove dev labs [--check] [<key>…]`: write or check the generated lab data. -/
def cmdDevLabs (c : Ctx) (args : List String) : IO UInt32 := do
  let check := args.contains "--check"
  let only := args.filter (!·.startsWith "--")
  let mut ok := true
  let mut n := 0
  for (lab, gen) in [("tactic-predictor", predictorData), ("evaluation-stepper", stepperData),
      ("plausible-proof", plausibleData), ("mutation-arena", arenaData), ("blueprint-viewer", blueprintData)] do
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
      -- the Blueprint Viewer's data is `generated/deps/<key>.json` (§7.13)
      let out := if lab == "blueprint-viewer" then c.layout.generatedDir / "deps" / s!"{key}.json" else labsDataFile c lab key
      ok := (← writeOrCheck c out doc check) && ok
  if n == 0 then IO.println "no lab models under labs/models/{tactic-predictor,evaluation-stepper,plausible-proof,mutation-arena,blueprint-viewer}/"
  return if ok then exitPass else exitFail

end Prove
