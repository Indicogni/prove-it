-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Course
import Prove.Spawn
import Prove.Workspace
import Prove.Check
import Prove.Dev.Registry
import Prove.Dev.Labs
/-!
# Prove.Dev.Names
`./prove dev names [--check] [<lesson>…]` (AUTHORING §7.13, §8.2; Name Forge, 30-02/30-03): for
each model `labs/models/name-forge/<lesson>.json` (`names`: exact library names; `prefixes`: a
namespace such as `Nat.Prime`, or a name start ending in `_` such as `Nat.add_`; optional
`package`, default `math`), write `generated/names/<lesson>.json` with each name's kind, type and
deprecation, read from the pinned library. `./prove dev names <prefix>…` prints what a prefix
covers, for the author choosing one. The names come from a generated course file that the worker
elaborates in the package (`#eval` of a command that walks the environment). Format:
tools/ARCHITECTURE.md, "Generated data". Owner: engine owner.
-/

namespace Prove
open Common System Lean

/-- The probe file: one information message per name, `name⟨TAB⟩kind⟨TAB⟩deprecated⟨TAB⟩type`, and
`missing⟨TAB⟩name` for an exact name the library lacks. -/
def namesProbe (imports : Array String) (names prefixes : Array String) : String :=
  let q := fun (xs : Array String) => ", ".intercalate (xs.toList.map fun x => s!"\"{x}\"")
  "\n".intercalate (imports.toList.map (s!"import {·}")) ++ "\nimport Lean\nopen Lean Meta Elab Command\n\n" ++
  s!"#eval show CommandElabM Unit from do
  let env ← getEnv
  let names : Array String := #[{q names}]
  let prefixes : Array String := #[{q prefixes}]
  let fits := fun (p s : String) => s == p || s.startsWith (p ++ \".\") || (p.endsWith \"_\" && s.startsWith p)
  let mut picked : Array Name := #[]
  for s in names do
    if env.contains s.toName then picked := picked.push s.toName else logInfo m!\"missing\\t\{s}\"
  for (n, ci) in env.constants.map₁.toList do
    if n.isInternalDetail || isAuxRecursor env n || isNoConfusion env n || ci.isUnsafe then continue
    if !(ci matches .thmInfo _ || ci matches .defnInfo _ || ci matches .inductInfo _ || ci matches .axiomInfo _) then continue
    if prefixes.any (fits · n.toString) && !picked.contains n then picked := picked.push n
  for n in picked.qsort Name.lt do
    let some ci := env.find? n | continue
    let kind := match ci with | .thmInfo _ => \"theorem\" | .defnInfo _ => \"def\" | .inductInfo _ => \"inductive\" | _ => \"other\"
    let dep := match Linter.deprecatedAttr.getParam? env n with
      | some e => (e.newName?.map toString).getD \"yes\"
      | none => \"\"
    let ty ← liftTermElabM (ppExpr ci.type)
    logInfo m!\"\{n}\\t\{kind}\\t\{dep}\\t\{ty}\"
"

/-- `(name, kind, deprecated, type)` rows and the missing exact names, from the probe's run. -/
def namesRun (c : Ctx) (pkg : Package) (imports names prefixes : Array String) :
    IO (Array (String × String × String × String) × Array String) := do
  let ws ← Workspace.create c "names"
  try
    let src := ws.dir / "Names.lean"
    IO.FS.writeFile src (namesProbe imports names prefixes)
    let out := ws.dir / "names.worker.json"
    let r ← runWorker c pkg ({ file := src.toString, out := out.toString, root := some c.layout.root.toString,
                               states := false } : WorkerArgs).toArgs maxTimeout
    if r.exitCode != some 0 then throw <| IO.userError s!"setup problem: the names probe failed: {capText r.stderr 2000}"
    let w ← liftExceptStr "worker" (← WorkerOutput.load out)
    if let some e := w.messages.find? (·.severity == "error") then
      throw <| IO.userError s!"setup problem: the names probe has an error: {e.text}"
    let mut rows := #[]
    let mut missing := #[]
    for m in w.messages.filter (·.severity == "information") do
      match m.text.splitOn "\t" with
      | ["missing", n] => missing := missing.push n
      | n :: k :: d :: ty => rows := rows.push (n, k, d, "\t".intercalate ty)
      | _ => pure ()
    return (rows, missing)
  finally ws.remove

def nameJson (r : String × String × String × String) : Json :=
  let (n, k, d, ty) := r
  Json.mkObj ([("name", Json.str n), ("kind", Json.str k), ("type", Json.str ty)] ++
    (if d.isEmpty then [] else [("deprecated", Json.str d)]))

/-- `./prove dev names [--check] [<lesson>…]`, or `./prove dev names <prefix>…` to print. -/
def cmdDevNames (c : Ctx) (args : List String) : IO UInt32 := do
  let check := args.contains "--check"
  let rest := args.filter (!·.startsWith "--")
  let isLesson := fun (a : String) => a.length == 5 && a.toList[2]? == some '-' && (a.toList.filter Char.isDigit).length == 4
  let listed := rest.filter (!isLesson ·)
  unless listed.isEmpty do
    let (rows, _) ← namesRun c .math #["Mathlib"] #[] listed.toArray
    for (n, k, d, ty) in rows do IO.println s!"{n} ({k}{if d.isEmpty then "" else s!", deprecated: {d}"}) : {ty}"
    IO.println s!"{rows.size} names"
    return exitPass
  let dir := labsModelsDir c "name-forge"
  let keys := (← modelKeys dir).filter fun k => rest.isEmpty || rest.contains k
  if keys.isEmpty then IO.println "dev names: no models under labs/models/name-forge/"; return exitPass
  let manifest := c.mathRoot / "lake-manifest.json"
  let rev ← if ← manifest.pathExists then
      pure (((jArr (← readJson manifest) "packages").find? (jStr · "name" == "mathlib")).map (jStr · "rev") |>.getD "")
    else pure ""
  let mut ok := true
  for key in keys do
    let m ← readJson (dir / s!"{key}.json")
    let pkg := if jStr m "package" == "core" then Package.core else .math
    if pkg == .math && !(← mathReady c) then
      discard <| mathSkipped c (c.layout.generatedDir / "names" / s!"{key}.json"); continue
    let imports := if (jStrs m "imports").isEmpty then pkg.defaultImports.filter (· != "Init") else jStrs m "imports"
    let (names, prefixes) := (jStrs m "names", jStrs m "prefixes")
    let (rows, missing) ← namesRun c pkg imports names prefixes
    let mut ps := missing.map (s!"{key}: `{·}` does not exist on the pin")
    for p in prefixes do
      let fits := fun (s : String) => s == p || s.startsWith (p ++ ".") || (p.endsWith "_" && s.startsWith p)
      if !rows.any (fits ·.1) then ps := ps.push s!"{key}: prefix `{p}` covers no name"
    let doc := Json.mkObj [("v", 1), ("toolchain", Lean.githash), ("mathlib", if pkg == .math then rev else ""),
      ("lesson", key), ("imports", toJson imports), ("names", Json.arr (rows.filter (names.contains ·.1) |>.map nameJson)),
      ("prefixes", Json.arr (prefixes.map fun p =>
        let fits := fun (s : String) => s == p || s.startsWith (p ++ ".") || (p.endsWith "_" && s.startsWith p)
        Json.mkObj [("prefix", Json.str p), ("names", Json.arr ((rows.filter (fits ·.1)).map nameJson))]))]
    let size := (doc.pretty ++ "\n").utf8ByteSize
    if size > labBudget then ps := ps.push s!"{key}: the data is {size / 1024} KB, over the {labBudget / 1024} KB budget (§7.13); narrow a prefix"
    for p in ps do IO.eprintln s!"problem: {p}"
    unless ps.isEmpty do ok := false; continue
    IO.println s!"name-forge: {key} ({rows.size} names)"
    ok := (← writeOrCheck c (c.layout.generatedDir / "names" / s!"{key}.json") doc check) && ok
  return if ok then exitPass else exitFail

end Prove
