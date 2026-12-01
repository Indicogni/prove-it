-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Spawn
import Prove.Workspace
import Prove.Course
import Prove.Syntax
/-!
# Prove.Dev.Registry
The registries (AUTHORING §3.7 rule 4, §9.4). `dev tactics` and `dev constructs` read the schedule
seeds (`generated/schedule.{tactics,constructs}.json`, the introducing lessons) and the registry
source in `tools/registry/` (`tactics.core.json`, `constructs.core.json`, `structural.json`: kind,
predicate, plain meaning), elaborate the demo files in `tools/registry/core/` through the worker,
confirm each entry's syntax kind inside its `-- @entry` region with the toolchain's parser (and
its predicate on the worker's tactic shapes once that collector runs), confirm each library
constant exists, and write `generated/tactics.core.json`, `generated/constructs.core.json` and
`generated/structural-kinds.json`. `--check` compares instead of writing. The math registries need
the math package set up and are generated from chapter 30 on.
Owner: CLI builder.
-/

namespace Prove
open Common System Lean

def registryDir (c : Ctx) : FilePath := c.engineRoot / "tools" / "registry"

/-- Elaborate a demo file through the worker; return its output. -/
def elaborateDemo (c : Ctx) (file : FilePath) : IO WorkerOutput := do
  let ws ← Workspace.create c "registry"
  try
    let out := ws.dir / "demo.json"
    let r ← runWorker c .core ({ file := file.toString, out := out.toString, root := some c.engineRoot.toString,
                                  states := false } : WorkerArgs).toArgs maxTimeout
    if r.exitCode != some 0 then throw <| IO.userError s!"setup problem: the worker failed on {file}:\n{r.stderr}"
    liftExceptStr "worker" (← WorkerOutput.load out)
  finally ws.remove

/-- Schedule introductions as registry `Intro`s. A lane name (`math-fast`) is not a path, and a
lesson on a lane appears only on the paths that take it, so it becomes `*`. A fast-lane lesson
introduces everything the lessons it replaces introduce (§4.1): an introduction at a replaced
lesson is repeated at the replacing lesson of the same chapter. -/
def introsOf (k : Course) (js : Array Json) : Array Intro := Id.run do
  let fl := (k.pathsJson.getObjVal? "math_fast_lane").toOption.getD .null
  let mut out : Array Intro := #[]
  for j in js do
    let l := jStr j "lesson"
    let ps := jStrs j "paths"
    let new := if ps.isEmpty then #[{ path := "*", lesson := l : Intro }] else
      ps.map fun p => { path := if k.pathNames.contains p then p else "*", lesson := l }
    let lane := if (jStrs fl "replaces").contains l then
      (jStrs fl "with").filter (·.take 3 == l.take 3) |>.map ({ path := "*", lesson := · }) else #[]
    for i in new ++ lane do
      unless out.contains i do out := out.push i
  return out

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
    (id : String) (kind? : Option String) : Array String := Id.run do
  let some (_, lo, hi) := regions.find? (·.1 == id) | return #[s!"{id}: no `-- @entry {id}` demo region"]
  let errs := w.messages.filter fun m => m.severity == "error" && lo ≤ m.range.line && m.range.line < hi
  let mut ps := errs.map fun m => s!"{id}: the demo does not elaborate (line {m.range.line}: {(m.text.splitOn "\n").headD ""})"
  if let some k := kind? then
    let ks := regionKinds cmds lo hi
    unless ks.contains k do ps := ps.push s!"{id}: kind {k} not in its demo; the region has {ks.toList}"
  return ps

/-- `./prove dev tactics [--check]`. -/
def cmdDevTactics (c : Ctx) (args : List String) : IO UInt32 := do
  let check := args.contains "--check"
  let k ← loadCourse c
  let sched := jArr (← readJson (c.layout.generatedDir / "schedule.tactics.json")) "entries"
  let src := jArr (← readJson (registryDir c / "tactics.core.json")) "entries"
  let demo := registryDir c / "core" / "Tactics.lean"
  let w ← elaborateDemo c demo
  let (cmds, _) ← parseFile demo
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
    problems := problems ++ regionProblems w cmds regions id (some kind)
    if shapes then
      if let some (_, lo, hi) := regions.find? (·.1 == id) then
        let ns := w.tactics.filter fun t => t.kind == kind && lo ≤ t.range.line && t.range.line < hi
        unless ns.any (pred.admits ·.shape) do
          problems := problems.push s!"{id}: no {kind} node in its demo that the predicate admits"
    let some s := sched.find? (jStr · "key" == key) | problems := problems.push s!"{id}: schedule key `{key}` not found"
    if jStr s "package" != "core" then problems := problems.push s!"{id}: `{key}` is a {jStr s "package"} tactic"
    entries := entries.push <| toJson ({
      id, name := some (if (jStr s "name").isEmpty then key else jStr s "name"),
      kind, predicate := pred, package := "core", introducedBy := introsOf k (jArr s "introduced_in"),
      meaning := jStr e "meaning", territory := jStr e "territory", fails := jStr e "fails",
      versionScoped := (e.getObjValAs? Bool "version_scoped").toOption.getD false,
      demo := s!"tools/registry/core/Tactics.lean#{id}" } : TacticEntry)
  let pending := (sched.filter fun s => jStr s "package" == "core" && !src.any (jStr · "key" == jStr s "key")).map (jStr · "key")
  unless pending.isEmpty do IO.println s!"not registered yet ({pending.size}): {", ".intercalate pending.toList}"
  unless shapes do IO.println "predicates not confirmed on node shapes: the worker's tactic collector is still a stub"
  IO.println "math registry: generated once the math package is set up (chapter 30)"
  for p in problems do IO.eprintln s!"problem: {p}"
  unless problems.isEmpty do return exitFail
  let doc := Json.mkObj [("v", 1), ("toolchain", Lean.githash), ("package", "core"), ("entries", Json.arr entries)]
  return if ← writeOrCheck c (c.layout.tacticsFile .core) doc check then exitPass else exitFail

/-- `./prove dev constructs [--check]`: also `generated/structural-kinds.json`. -/
def cmdDevConstructs (c : Ctx) (args : List String) : IO UInt32 := do
  let check := args.contains "--check"
  let k ← loadCourse c
  let rows := jArr (← readJson (c.layout.generatedDir / "schedule.constructs.json")) "rows"
  let src := jArr (← readJson (registryDir c / "constructs.core.json")) "entries"
  let demo := registryDir c / "core" / "Constructs.lean"
  let w ← elaborateDemo c demo
  let (cmds, env) ← parseFile demo
  let regions := entryRegions (← IO.FS.readFile demo)
  let mut problems := #[]
  let mut entries := #[]
  let mut waiting : Array String := #[]
  for e in src do
    let (id, key) := (jStr e "id", jStr e "key")
    let kind := (e.getObjValAs? String "kind").toOption
    let constant := (e.getObjValAs? String "constant").toOption
    if kind.isSome || constant.isSome then problems := problems ++ regionProblems w cmds regions id kind
    if let some n := constant then
      unless env.contains n.toName do problems := problems.push s!"{id}: constant {n} does not exist on the pin"
    let intros := rows.filter fun r => (jStrs r "items").contains key && jStr r "package" == "core"
    -- registered ahead of its schedule row (the integrator's): left out of the generated
    -- registry, so the policy keeps refusing it until a row introduces it
    if intros.isEmpty then waiting := waiting.push key; continue
    entries := entries.push <| toJson ({
      id, name := some (constant.getD key), kind, constant, introducedBy := introsOf k intros,
      reading := (e.getObjValAs? String "reading").toOption, meaning := jStr e "meaning",
      demo := if kind.isSome || constant.isSome then s!"tools/registry/core/Constructs.lean#{id}" else "",
      counts := (e.getObjValAs? Bool "counts").toOption.getD kind.isSome } : ConstructEntry)
  let tokens := rows.filter (jStr · "package" == "core") |>.foldl (fun acc r => acc ++ (jStrs r "items").filter (!acc.contains ·)) #[]
  let pending := tokens.filter fun t => !src.any (jStr · "key" == t)
  unless pending.isEmpty do IO.println s!"not registered yet ({pending.size} tokens): {" ".intercalate pending.toList}"
  let waits := waiting.foldl (fun acc k => if acc.contains k then acc else acc.push k) #[]
  unless waits.isEmpty do
    IO.println s!"registered, waiting for a schedule row ({waits.size} tokens, refused until a row introduces them): {" ".intercalate waits.toList}"
  -- structural kinds
  let probe := registryDir c / "core" / "Structural.lean"
  let pw ← elaborateDemo c probe
  let (pcmds, _) ← parseFile probe
  let seen := regionKinds pcmds 0 1000000
  let kinds := jStrs (← readJson (registryDir c / "structural.json")) "kinds"
  for e in pw.messages.filter (·.severity == "error") do problems := problems.push s!"Structural.lean line {e.range.line}: {e.text}"
  for kd in kinds do
    unless seen.contains kd do problems := problems.push s!"structural kind {kd} does not occur in Structural.lean (it has {seen.toList})"
  for p in problems do IO.eprintln s!"problem: {p}"
  unless problems.isEmpty do return exitFail
  let doc := Json.mkObj [("v", 1), ("toolchain", Lean.githash), ("package", "core"), ("entries", Json.arr entries)]
  let a ← writeOrCheck c (c.layout.constructsFile .core) doc check
  let b ← writeOrCheck c c.layout.structuralKindsFile
    (toJson ({ v := 1, toolchain := Lean.githash, kinds } : StructuralKinds)) check
  return if a && b then exitPass else exitFail

/-- `./prove dev names <prefix>...`: Name Forge data (lands before chapter 30). -/
def cmdDevNames (_c : Ctx) (_args : List String) : IO UInt32 :=
  notImplementedIO "Prove.cmdDevNames (lands before chapter 30)"

end Prove
