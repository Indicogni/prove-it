-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Spawn
import Prove.Workspace
import Prove.Course
import Prove.Syntax
import Grade.Policy
/-!
# Prove.Dev.Registry
The registries (AUTHORING §3.7 rule 4, §9.4). `dev tactics` and `dev constructs` read the schedule
seeds (`generated/schedule.{tactics,constructs}.json`, the introducing lessons) and the registry
source in `tools/registry/` (`tactics.core.json`, `constructs.core.json`, `structural.json`: kind,
predicate, plain meaning), elaborate the demo files in `tools/registry/core/` through the worker,
confirm each entry's syntax kind inside its `-- @entry` region with the toolchain's parser (and
its predicate on the worker's tactic shapes once that collector runs), confirm each library
constant exists, and write `generated/tactics.core.json`, `generated/constructs.core.json` and
`generated/structural-kinds.json`. `--check` compares instead of writing. The math registries
(`tactics.math.json`, `constructs.math.json`, demos in `tools/registry/math/`) are elaborated in the
math package, with kinds read from the worker's nodes; without the math package they are skipped.
Owner: CLI builder.
-/

namespace Prove
open Common System Lean

def registryDir (c : Ctx) : FilePath := c.engineRoot / "tools" / "registry"

/-- Elaborate a demo file through the worker (in the math package for `math`); return its output. -/
def elaborateDemo (c : Ctx) (file : FilePath) (pkg : Package := .core) : IO WorkerOutput := do
  let ws ← Workspace.create c "registry"
  try
    let out := ws.dir / "demo.json"
    let r ← runWorker c pkg ({ file := file.toString, out := out.toString, root := some c.engineRoot.toString,
                                  states := false } : WorkerArgs).toArgs maxTimeout
    if r.exitCode != some 0 then throw <| IO.userError s!"setup problem: the worker failed on {file}:\n{r.stderr}"
    liftExceptStr "worker" (← WorkerOutput.load out)
  finally ws.remove

/-- Schedule introductions as registry `Intro`s. A lane name (`math-fast`) is not a path, and a
lesson on a lane appears only on the paths that take it, so it becomes `*`. A fast-lane lesson
introduces everything the lessons it replaces introduce (§4.1): an introduction at a replaced
lesson is repeated at the replacing lesson of the same chapter. A row's `reading_only` (`true`, or
the list of its items that are) marks the introduction of `key` reading-only (`Intro.readingOnly`). -/
def introsOf (k : Course) (js : Array Json) (key : String := "") : Array Intro := Id.run do
  let fl := (k.pathsJson.getObjVal? "math_fast_lane").toOption.getD .null
  let mut out : Array Intro := #[]
  for j in js do
    let l := jStr j "lesson"
    let ps := jStrs j "paths"
    let ro : Option Bool := if (j.getObjValAs? Bool "reading_only").toOption == some true ||
      (jStrs j "reading_only").contains key then some true else none
    let new := if ps.isEmpty then #[{ path := "*", lesson := l, readingOnly := ro : Intro }] else
      ps.map fun p => { path := if k.pathNames.contains p then p else "*", lesson := l, readingOnly := ro }
    let lane := if (jStrs fl "replaces").contains l then
      (jStrs fl "with").filter (·.take 3 == l.take 3) |>.map ({ path := "*", lesson := ·, readingOnly := ro }) else #[]
    for i in new ++ lane do
      unless out.contains i do out := out.push i
  return out

#guard (introsOf default #[Json.mkObj [("lesson", "00-03"), ("reading_only", true)]] "¬").map (·.readingOnly) == #[some true]
#guard (introsOf default #[Json.mkObj [("lesson", "01-01"), ("reading_only", toJson #["def"])]] "#eval").map (·.readingOnly) == #[none]
#guard (introsOf default #[Json.mkObj [("lesson", "01-01"), ("reading_only", toJson #["def"])]] "def").map (·.readingOnly) == #[some true]

/-- A construct row's `also_introduced_in` entries as rows of their own, after the row: each names
a `lesson`, its `paths` and the `items` it introduces again there, in the row's package (the 09-03
row gives `termination_by` to 33-02 on math-express). Before this, the generated registry dropped
them, and check 12 refused the items on those paths (integrator, branch fixes 2026-12-02). -/
def rowsWithAlso (rows : Array Json) : Array Json :=
  rows.flatMap fun r =>
    #[r] ++ (jArr r "also_introduced_in").map fun a =>
      Json.mkObj ([("lesson", toJson (jStr a "lesson")), ("package", toJson (jStr r "package")),
        ("items", toJson (jStrs a "items")), ("paths", toJson (jStrs a "paths"))] ++
        match a.getObjVal? "reading_only" with
        | .ok v => [("reading_only", v)]
        | .error _ => [])

#guard (rowsWithAlso #[Json.mkObj [("lesson", "09-03"), ("package", "core"), ("items", toJson #["termination_by", "x"]),
    ("also_introduced_in", Json.arr #[Json.mkObj [("lesson", "33-02"), ("paths", toJson #["math-express"]),
      ("items", toJson #["termination_by"])]])]]).map (fun j => (jStr j "lesson", jStrs j "items", jStrs j "paths")) ==
  #[("09-03", #["termination_by", "x"], #[]), ("33-02", #["termination_by"], #["math-express"])]
#guard ((introsOf default (rowsWithAlso #[Json.mkObj [("lesson", "09-03"), ("package", "core"), ("items", toJson #["t"]),
    ("also_introduced_in", Json.arr #[Json.mkObj [("lesson", "33-02"), ("paths", toJson #["math-express"]),
      ("items", toJson #["t"])]])]]) "t").map (·.lesson)) == #["09-03", "33-02"]

/-- Write `j` to `p`, or with `check` compare it with the committed file. -/
def writeOrCheck (c : Ctx) (p : FilePath) (j : Json) (check : Bool) : IO Bool := do
  let text := j.pretty ++ "\n"
  let rel := relativeTo? c.layout.root p |>.getD p.toString
  if check then
    -- `(← a) && (← b)` runs both reads first, so a missing file is tested on its own
    let same ← if ← p.pathExists then pure ((← IO.FS.readFile p) == text) else pure false
    IO.println s!"{if same then "up to date" else "STALE"}: {rel}"
    return same
  writeJson p j
  IO.println s!"wrote {rel}"
  return true

/-- The checks one demo region must pass; returns the problems. -/
def regionProblems (w : WorkerOutput) (cmds : Array ParsedCmd) (regions : Array (String × Nat × Nat))
    (id : String) (kind? : Option String) (fromWorker := false) : Array String := Id.run do
  let some (_, lo, hi) := regions.find? (·.1 == id) | return #[s!"{id}: no `-- @entry {id}` demo region"]
  let errs := w.messages.filter fun m => m.severity == "error" && lo ≤ m.range.line && m.range.line < hi
  let mut ps := errs.map fun m => s!"{id}: the demo does not elaborate (line {m.range.line}: {(m.text.splitOn "\n").headD ""})"
  if let some k := kind? then
    -- the math package's demos: the worker's nodes (its parser has Mathlib's syntax), not an
    -- in-process parse, which would load Mathlib into this process
    let ks := if fromWorker then
        (w.tactics.map (·.kind) ++ w.syntaxNodes.map (·.kind)).zip (w.tactics.map (·.range) ++ w.syntaxNodes.map (·.range))
          |>.filterMap fun (k, r) => if lo ≤ r.line && r.line < hi then some k else none
      -- plus the worker's tactic kinds: a `tactic_alt` of another package is recorded as the
      -- kind it stands for (`Worker.standsFor`: Std's `vcgen` as `vcgenMacro`), which the
      -- parser alone does not show
      else regionKinds cmds lo hi ++ (w.tactics.filter fun t => lo ≤ t.range.line && t.range.line < hi).map (·.kind)
    unless ks.contains k do ps := ps.push s!"{id}: kind {k} not in its demo; the region has {ks.toList}"
  return ps

/-- Is the math package set up (its Mathlib build present)? Its registries are generated only then. -/
def mathReady (c : Ctx) : IO Bool := do
  try discard <| mathLeanPath c; return true catch _ => return false

/-- `--check` on a math registry without the math package: say so, and keep the committed file. -/
def mathSkipped (c : Ctx) (p : FilePath) : IO Bool := do
  IO.println s!"not checked: {relativeTo? c.layout.root p |>.getD p.toString} (the math package is not set up: cd math && lake exe cache get)"
  return true

/-- One package's tactic registry: `tools/registry/tactics.<pkg>.json`, demos in
`tools/registry/<pkg>/Tactics.lean`, output `generated/tactics.<pkg>.json`. -/
def devTacticsFor (c : Ctx) (k : Course) (pkg : Package) (check : Bool) : IO Bool := do
  let sched := jArr (← readJson (c.layout.generatedDir / "schedule.tactics.json")) "entries"
  let src := jArr (← readJson (registryDir c / s!"tactics.{pkg}.json")) "entries"
  let demo := registryDir c / pkg.toString / "Tactics.lean"
  let w ← elaborateDemo c demo pkg
  let cmds ← if pkg == .core then (·.1) <$> parseFile demo else pure #[]
  let regions := entryRegions (← IO.FS.readFile demo)
  let shapes := !w.incomplete.contains "Worker.collectTactics"
  let mut problems := #[]
  let mut entries := #[]
  for e in src do
    let (id, key, kind) := (jStr e "id", jStr e "key", jStr e "kind")
    let pj := e.getObjValD "predicate"
    let b := fun n => (pj.getObjValAs? Bool n).toOption
    let pred : TacticPredicate := {
      only := b "only", usingClause := b "usingClause", «generalizing» := b "generalizing",
      withClause := b "withClause", location := b "location", indexedMajor := b "indexedMajor",
      config := jStrs pj "config" }
    -- `macro-defined`: some tactic of the region has a kind the demo itself declares
    if kind == Grade.fileSyntaxKind then
      unless (regions.find? (·.1 == id)).any fun (_, lo, hi) => w.tactics.any fun t =>
          lo ≤ t.range.line && t.range.line < hi && w.decls.any (·.name == t.kind) do
        problems := problems.push s!"{id}: no tactic its demo declares (a `macro … : tactic`) is used in the region"
    else problems := problems ++ regionProblems w cmds regions id (some kind) (pkg == .math)
    if shapes && kind != Grade.fileSyntaxKind then
      if let some (_, lo, hi) := regions.find? (·.1 == id) then
        let ns := w.tactics.filter fun t => t.kind == kind && lo ≤ t.range.line && t.range.line < hi
        unless ns.any (pred.admits ·.shape) do
          problems := problems.push s!"{id}: no {kind} node in its demo that the predicate admits"
    let some s := sched.find? (fun s => jStr s "key" == key && jStr s "package" == pkg.toString)
      | problems := problems.push s!"{id}: schedule key `{key}` not found in the {pkg} package"
    entries := entries.push <| toJson ({
      id, name := some (if (jStr s "name").isEmpty then key else jStr s "name"),
      kind, predicate := pred, package := pkg.toString, introducedBy := introsOf k (jArr s "introduced_in") key,
      meaning := jStr e "meaning", territory := jStr e "territory", fails := jStr e "fails",
      versionScoped := (e.getObjValAs? Bool "version_scoped").toOption.getD false,
      demo := s!"tools/registry/{pkg}/Tactics.lean#{id}" } : TacticEntry)
  let pending := (sched.filter fun s => jStr s "package" == pkg.toString && !src.any (jStr · "key" == jStr s "key")).map (jStr · "key")
  unless pending.isEmpty do IO.println s!"{pkg}: not registered yet ({pending.size}): {", ".intercalate pending.toList}"
  unless shapes do IO.println "predicates not confirmed on node shapes: the worker's tactic collector is still a stub"
  for p in problems do IO.eprintln s!"problem: {p}"
  unless problems.isEmpty do return false
  let doc := Json.mkObj [("v", 1), ("toolchain", Lean.githash), ("package", pkg.toString), ("entries", Json.arr entries)]
  writeOrCheck c (c.layout.tacticsFile pkg) doc check

/-- `./prove dev tactics [--check]`: the core registry, then the math one when the math package is
set up. -/
def cmdDevTactics (c : Ctx) (args : List String) : IO UInt32 := do
  let check := args.contains "--check"
  let k ← loadCourse c
  let a ← devTacticsFor c k .core check
  let b ← if ← mathReady c then devTacticsFor c k .math check else mathSkipped c (c.layout.tacticsFile .math)
  return if a && b then exitPass else exitFail

/-- Does library constant `n` exist: in the parsed environment (core), else among the constants
the worker resolved inside the entry's region (math). -/
def constantShown (parsed : Option (Array ParsedCmd × Environment)) (w : WorkerOutput)
    (regions : Array (String × Nat × Nat)) (id n : String) : Bool :=
  match parsed, regions.find? (·.1 == id) with
  | some (_, env), _ => env.contains n.toName
  | none, some (_, lo, hi) => w.constants.any fun k => k.name == n && lo ≤ k.range.line && k.range.line < hi
  | none, none => false

/-- One package's construct registry (`constructs.<pkg>.json`); the core one also writes
`generated/structural-kinds.json`. -/
def devConstructsFor (c : Ctx) (k : Course) (pkg : Package) (check : Bool) : IO Bool := do
  let rows := rowsWithAlso (jArr (← readJson (c.layout.generatedDir / "schedule.constructs.json")) "rows")
  let src := jArr (← readJson (registryDir c / s!"constructs.{pkg}.json")) "entries"
  let demo := registryDir c / pkg.toString / "Constructs.lean"
  let w ← elaborateDemo c demo pkg
  let parsed ← if pkg == .core then some <$> parseFile demo else pure none
  let cmds := (parsed.map (·.1)).getD #[]
  let regions := entryRegions (← IO.FS.readFile demo)
  let mut problems := #[]
  let mut entries := #[]
  let mut waiting : Array String := #[]
  for e in src do
    let (id, key) := (jStr e "id", jStr e "key")
    let kind := (e.getObjValAs? String "kind").toOption
    let constant := (e.getObjValAs? String "constant").toOption
    if kind.isSome || constant.isSome then problems := problems ++ regionProblems w cmds regions id kind (pkg == .math)
    if let some n := constant then
      -- in the math package: the constant one of the region's identifiers resolved to
      unless constantShown parsed w regions id n do problems := problems.push s!"{id}: constant {n} does not exist on the pin (or its demo does not name it)"
    let intros := rows.filter fun r => (jStrs r "items").contains key && jStr r "package" == pkg.toString
    -- registered ahead of its schedule row (the integrator's): left out of the generated
    -- registry, so the policy keeps refusing it until a row introduces it
    if intros.isEmpty then waiting := waiting.push key; continue
    entries := entries.push <| toJson ({
      id, name := some (constant.getD key), kind, constant, introducedBy := introsOf k intros key,
      reading := (e.getObjValAs? String "reading").toOption, meaning := jStr e "meaning",
      demo := if kind.isSome || constant.isSome then s!"tools/registry/{pkg}/Constructs.lean#{id}" else "",
      counts := (e.getObjValAs? Bool "counts").toOption.getD kind.isSome } : ConstructEntry)
  let tokens := rows.filter (jStr · "package" == pkg.toString) |>.foldl (fun acc r => acc ++ (jStrs r "items").filter (!acc.contains ·)) #[]
  let pending := tokens.filter fun t => !src.any (jStr · "key" == t)
  unless pending.isEmpty do IO.println s!"{pkg}: not registered yet ({pending.size} tokens): {" ".intercalate pending.toList}"
  -- a token a row schedules at a lesson some path takes is refused in every graded item there
  -- until it has an entry (open-21-registry: 18 such tokens passed `--check` unnoticed), so it is
  -- a problem; a row at a lesson on no path (an experimental lesson) is only listed
  let onPath := match k.pathLists with
    | .ok ps => fun (l : String) => ps.any (·.lessons.contains l)
    | .error _ => fun _ => true
  for t in pending do
    let ls := (rows.filter fun r => jStr r "package" == pkg.toString && (jStrs r "items").contains t).map (jStr · "lesson")
    if ls.any onPath then
      problems := problems.push s!"`{t}` is scheduled at {", ".intercalate ls.toList} on a path but has no entry in tools/registry/constructs.{pkg}.json (every graded item there refuses it)"
  let waits := waiting.foldl (fun acc k => if acc.contains k then acc else acc.push k) #[]
  unless waits.isEmpty do
    IO.println s!"{pkg}: registered, waiting for a schedule row ({waits.size} tokens, refused until a row introduces them): {" ".intercalate waits.toList}"
  -- structural kinds (core only)
  let kinds := jStrs (← readJson (registryDir c / "structural.json")) "kinds"
  if pkg == .core then
    let probe := registryDir c / "core" / "Structural.lean"
    let pw ← elaborateDemo c probe
    let (pcmds, _) ← parseFile probe
    let seen := regionKinds pcmds 0 1000000
    for e in pw.messages.filter (·.severity == "error") do problems := problems.push s!"Structural.lean line {e.range.line}: {e.text}"
    for kd in kinds do
      unless seen.contains kd do problems := problems.push s!"structural kind {kd} does not occur in Structural.lean (it has {seen.toList})"
  for p in problems do IO.eprintln s!"problem: {p}"
  unless problems.isEmpty do return false
  let doc := Json.mkObj [("v", 1), ("toolchain", Lean.githash), ("package", pkg.toString), ("entries", Json.arr entries)]
  let a ← writeOrCheck c (c.layout.constructsFile pkg) doc check
  let b ← if pkg == .math then pure true else
    writeOrCheck c c.layout.structuralKindsFile (toJson ({ v := 1, toolchain := Lean.githash, kinds } : StructuralKinds)) check
  return a && b

/-- `./prove dev constructs [--check]`: also `generated/structural-kinds.json`; the math registry
when the math package is set up. -/
def cmdDevConstructs (c : Ctx) (args : List String) : IO UInt32 := do
  let check := args.contains "--check"
  let k ← loadCourse c
  let a ← devConstructsFor c k .core check
  let b ← if ← mathReady c then devConstructsFor c k .math check else mathSkipped c (c.layout.constructsFile .math)
  return if a && b then exitPass else exitFail

end Prove
