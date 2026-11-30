-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Course
import Prove.Check
import Prove.Syntax
import Prove.Dev.Registry
import Prove.Cmd.Goals
/-!
# Prove.Dev.Facts
Generated facts (AUTHORING §9). `dev facts` first writes `generated/lean-kinds.json` from the probe
file `tools/registry/core/Kinds.lean`, then runs every demo, example and graded item of the
selected chapters and writes `generated/facts/<NN>.json` (one shard per chapter), `generated/out/`
(the normalised `./prove` output of each file) and `generated/states/<key>.json` (§9.2, from the
worker's steps). `--only engine` runs the selftest course into `facts/engine.json`. `--check`
compares verdicts, kinds, counts and normalised text (never `seconds` or the build date).
`--env` (§9.6) runs on a clean CI runner and lands with the CI workflows.
Owner: CLI builder.
-/

namespace Prove
open Common System Lean

/-- `generated/lean-kinds.json` from the probe file. Tags shared by two kinds become prefix rules,
which come first so that `classify` tries them before any tag rule. -/
def genLeanKinds (c : Ctx) (check : Bool) : IO Bool := do
  let probe := registryDir c / "core" / "Kinds.lean"
  let w ← elaborateDemo c probe
  let regions := entryRegions (← IO.FS.readFile probe) "-- @kind "
  let mut rows : Array KindRule := #[]
  let mut ok := true
  for (spec, lo, hi) in regions do
    let (kind, pre) := match spec.splitOn " | " with
      | [k, p] => (Text.trim k, Text.trim p)
      | _ => (Text.trim spec, "")
    let some m := w.messages.find? fun m => lo ≤ m.range.line && m.range.line < hi
      | IO.eprintln s!"problem: {kind}: its probe produced no message"; ok := false; continue
    unless m.text.startsWith pre do
      IO.eprintln s!"problem: {kind}: the message starts {(m.text.splitOn "\n").headD ""}, not {pre}"; ok := false
    rows := rows.push { kind, tag := m.tag, textPrefix := pre, demo := s!"tools/registry/core/Kinds.lean#{kind}" }
  let shared := fun (r : KindRule) => r.tag.isEmpty || (rows.filter (·.tag == r.tag)).size > 1
  for r in rows do
    if shared r && r.textPrefix.isEmpty then
      IO.eprintln s!"problem: {r.kind}: its tag is empty or shared, so it needs a text prefix"; ok := false
  let kinds := (rows.filter shared).map ({ · with tag := "" }) ++ rows.filter (!shared ·)
  unless ok do return false
  -- toolchain facts live in the engine checkout, also when `--root` names a fixture course
  writeOrCheck { c with layout := { root := c.engineRoot } } ({ root := c.engineRoot } : Layout).leanKindsFile (toJson ({ v := 1, toolchain := Lean.githash, kinds } : LeanKinds)) check

def verdictWord (o : Observed) : String :=
  match o.describe with
  | .pass | .linter _ => if o.failedChecks.isEmpty then "pass" else "fail"
  | .sorry _ => "sorry"
  | .error .. | .unsolved | .parseError _ => "error"
  | .axioms _ => "axioms"
  | .refuted _ => "refuted"
  | .policy _ => "policy"
  | .timeout => "timeout"

/-- The fact entries of one file (§9.1): `<key>` with the verdict, counts and the axiom list
(the union over the file's declarations), and `<key>#<anchor>` with `goals_after` and `cases` at
each anchored step and `eval` at each anchored `#eval`. `w` carries the steps of a plain file. -/
def factsOf (key : String) (r : ItemResult) (w? : Option WorkerOutput) (versionScoped : Bool) :
    Array (String × Json) := Id.run do
  let errs := r.errors.filter (·.severity == "error")
  let axs := match w? with
    | some w => w.learnerDecls.foldl (fun (acc : Array String) (d : WDecl) =>
        acc ++ d.axioms.filter fun a => a != "sorryAx" && !acc.contains a) #[]
    | none => r.axioms
  let main := Json.mkObj [
    ("verdict", verdictWord r.observed), ("met", r.met), ("target", toString r.target),
    ("first_error_kind", match r.observed.parseError, r.observed.firstError with
      | some _, _ => "parse-error" | _, some (k, _) => k | _, _ => Json.null),
    ("first_error_line", match errs[0]? with | some m => toJson m.range.line | none => Json.null),
    ("errors", errs.size), ("warnings", (r.errors.filter (·.severity == "warning")).size),
    ("sorries", r.observed.sorryDecls.size), ("axioms", toJson axs),
    ("version_scoped", versionScoped),
    ("seconds", toJson (((w?.map (fun (w : WorkerOutput) => w.elapsedMs)).getD 0).toFloat / 1000))]
  let mut out : Array (String × Json) := #[(key, main)]
  let mut anchors : Array (String × List (String × Json)) := #[]
  for s in ((w?.map (·.steps)).getD #[]) do
    if let some a := s.anchor then
      unless anchors.any (·.1 == a) do
        anchors := anchors.push (a, [("goals_after", toJson s.after.size), ("cases", toJson s.new.size)])
  for e in ((w?.map (·.evals)).getD #[]) do
    if let some a := e.anchor then
      anchors := match anchors.findIdx? (·.1 == a) with
        | some i => anchors.modify i fun (a, kv) => (a, kv ++ [("eval", toJson e.text)])
        | none => anchors.push (a, [("eval", toJson e.text)])
  for (a, kv) in anchors do out := out.push (s!"{key}#{a}", Json.mkObj kv)
  return out

/-- The abridged output for `generated/out/<key>.txt` (§9.1): the result without its hints and
raw-log lines, with each learner error and warning as `<file>:<line>:<col>: <severity>: <text>`
after the "elaborated" line. -/
def outText (c : Ctx) (r : ItemResult) : String :=
  let ls := (renderText { c with color := false } r (detail := false)).splitOn "\n" |>.filter fun l =>
    !l.startsWith "hints: " && !l.startsWith "raw log: "
  let msgs := (r.errors.filter (·.severity != "information")).toList.map fun m =>
    s!"{r.file}:{m.range.line}:{m.range.col}: {m.severity}: {m.text}"
  "\n".intercalate (ls.take 2 ++ msgs ++ ls.drop 2) ++ "\n"

/-- `seconds` is advisory and never diffed (§8.10). -/
partial def stripSeconds : Json → Json
  | .obj kvs => Json.mkObj ((kvs.toList.filter (·.1 != "seconds")).map fun (k, v) => (k, stripSeconds v))
  | x => x

/-- The facts of one chapter folder of the course `c`; with `writeAux`, also its
`generated/out/` and `generated/states/` files. -/
def chapterFacts (c : Ctx) (dir : FilePath) (writeAux : Bool) : IO (Array (String × Json)) := do
  let mut out := #[]
  for j in ← jobsUnder c dir do
    match j with
    | .item f =>
      for r in ← checkItem c f {} do
        let key := (factKeyOf? r.file).getD r.file
        out := out ++ factsOf key r none false
        if writeAux then writeFileIn (c.layout.outFile key) (outText c r)
    | .file p =>
      let text ← IO.FS.readFile p
      let (r, w) ← checkPlainFile c p (states := true)
      out := out ++ factsOf r.id r (some w) ((text.splitOn "-- @version-scoped").length > 1)
      if writeAux then
        writeFileIn (c.layout.outFile r.id) (outText c r)
        unless w.steps.isEmpty do writeJson (c.layout.statesFile r.id) (statesDoc r.id w)
    | .skipped _ => pure ()
  return out
where
  writeFileIn (p : FilePath) (t : String) : IO Unit := do
    if let some d := p.parent then IO.FS.createDirAll d
    IO.FS.writeFile p t

/-- `./prove dev facts [--check] [--only NN|engine] [--env]`. -/
def cmdDevFacts (c : Ctx) (args : List String) : IO UInt32 := do
  if args.contains "--env" then notImplementedIO "Prove.cmdDevFacts --env (lands with the CI workflows, §9.6)"
  let check := args.contains "--check"
  let only := match args.dropWhile (· != "--only") with | _ :: p :: _ => some p | _ => none
  unless ← genLeanKinds c check do return exitFail
  let date := String.ofList ((← nowIso).toList.take 10)
  let mathRev := ← do
    let m := c.layout.root / "math" / "lake-manifest.json"
    if ← m.pathExists then
      let pk := (jArr (← readJson m) "packages").find? (jStr · "name" == "mathlib")
      pure ((pk.map (toJson <| jStr · "rev")).getD Json.null)
    else pure Json.null
  -- shards: (name, course ctx, chapter folders, write states and out)
  let mut shards : Array (String × Ctx × Array FilePath × Bool) := #[]
  if only == some "engine" then
    let ec := { c with layout := { root := c.engineRoot / "tools" / "selftest" / "course" } }
    let ds ← (← listDir (ec.layout.chaptersDir .core)).mapM fun n => pure (ec.layout.chaptersDir .core / n)
    shards := #[("engine", ec, ds, false)]
  else
    for p in [Package.core, .math] do
      for n in ← listDir (c.layout.chaptersDir p) do
        if only.all (n.startsWith ·) then shards := shards.push (String.ofList (n.toList.take 2), c, #[c.layout.chaptersDir p / n], true)
  let mut ok := true
  for (name, cc, dirs, aux) in shards do
    let facts ← dirs.foldlM (fun acc d => return acc ++ (← chapterFacts cc d (aux && !check))) #[]
    let body := Json.mkObj (facts.toList.map fun (k, v) => (k, v))
    let file := c.layout.factsFile name
    if facts.isEmpty && !(← file.pathExists) then continue
    if check then
      let old ← if ← file.pathExists then pure ((← readJson file).getObjValD "facts") else pure Json.null
      if stripSeconds old != stripSeconds body then
        IO.println s!"STALE: {relativeTo? c.layout.root file |>.getD file.toString}"; ok := false
      else IO.println s!"up to date: generated/facts/{name}.json ({facts.size} facts)"
    else
      writeJson file (Json.mkObj [("_comment", "Generated by ./prove dev facts; never edited by hand (AUTHORING 9.1)."),
        ("toolchain", Lean.githash), ("mathlib", mathRev), ("build_date", date), ("facts", body)])
      IO.println s!"wrote generated/facts/{name}.json ({facts.size} facts)"
  return if ok then exitPass else exitFail

end Prove
