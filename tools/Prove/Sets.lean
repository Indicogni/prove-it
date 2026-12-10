-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lake.Toml
import Common
import Prove.Check
/-!
# Prove.Sets
`./prove check --checkpoint N [--start] [--twin]`, `--drill N [--twin]` and `--capstone <name>`, also
reached by ID (`CP1`, `D1`, `capstone-essentials`) or by the set's folder (AUTHORING §5.3, §7.10;
CURRICULUM §4.8, §4.12, §4.13). A set is a folder of parts; each part is an item folder graded with
the gate rules (`ItemId.isPart`), its policy decided at the set's step on the paths
(`Prove.setStep`). The set passes when its rule holds: every part (a checkpoint), one variant (a
drill), or the `capstone.toml` of a capstone (`required = [...]`, `one_of = [[...], ...]`; every
part when there is none). Each part and the set are recorded in `.prove-out/progress.json`.
Owner: engine owner.
-/

namespace Prove
open Common System Lean
open Lake.Toml (Value loadToml)

structure SetRule where
  required : Array String := #[]
  oneOf : Array (Array String) := #[]

private def strs? : Value → Option (Array String)
  | .array _ xs => xs.mapM fun | .string _ s => some s | _ => none
  | _ => none

/-- The parts of a checkpoint that are variants of one item, a learner taking one of them
(CURRICULUM §4.8: "software and math variants"; the site's `VARIANTS`, `site/lib/sets.mjs`). -/
def variantParts : Array String := #["math", "software"]

/-- The rule of a set: a capstone's `capstone.toml`, else every part (a checkpoint, a capstone
without the file) or one of them (a drill's variants). A checkpoint's `software` and `math` parts are
alternatives: one of them must pass, every other part is required (open-CP4-requests §1). -/
def setRule (dir : FilePath) (drill capstone : Bool) (parts : Array String) : IO SetRule := do
  let p := dir / "capstone.toml"
  -- only a capstone has a rule file: a `capstone.toml` added to a checkpoint or drill is ignored
  unless capstone && (← p.pathExists) do
    if drill then return { oneOf := #[parts] }
    let vs := parts.filter variantParts.contains
    if vs.isEmpty then return { required := parts }
    return { required := parts.filter (!variantParts.contains ·), oneOf := #[vs.qsort (· < ·)] }
  let bad := fun (e : String) => IO.userError s!"course problem: {p}: {e}"
  let t ← match ← (loadToml (Lean.Parser.mkInputContext (← IO.FS.readFile p) p.toString)).toBaseIO with
    | .ok t => pure t
    | .error _ => throw (bad "it does not parse as TOML")
  let mut r : SetRule := {}
  for (key, v) in t.items do
    match key.toString, v with
    | "required", v => r := { r with required := ← (strs? v).getDM (throw (bad "`required` is a list of part names")) }
    | "one_of", .array _ gs => r := { r with oneOf := ← gs.mapM fun g => (strs? g).getDM (throw (bad "`one_of` is a list of lists")) }
    | k, _ => throw (bad s!"unknown key `{k}` (expected `required` and `one_of`)")
  for n in r.required ++ r.oneOf.flatten do
    unless parts.contains n do throw (bad s!"`{n}` is not a part of {dir.fileName.getD ""} ({", ".intercalate parts.toList})")
  return r

/-- The set folder a `check` command names: `--checkpoint N`, `--drill N`, `--capstone <name>`,
an ID (`CP1`, `D1`, `capstone-essentials`) or the folder itself. `none`: not a set. -/
def setTarget? (c : Ctx) (args : List String) : IO (Option FilePath) := do
  let after := fun (f : String) => ((args.dropWhile (· != f)).drop 1).head?
  let find := fun (scope path what : String) => do
    match ← setDir? c.layout scope path with
    | some (_, d, []) => return some d
    | _ => throw <| IO.userError s!"usage: no {what} in this course"
  if args.contains "--checkpoint" then
    let n := ((after "--checkpoint").getD "").replace "-" ""
    let n := (Text.dropPrefix? n "CP").getD n
    return ← find s!"CP{n}" "" s!"checkpoint CP{n} (looked under checkpoints/)"
  if args.contains "--drill" then
    let n := (after "--drill").getD ""
    return ← find s!"D{(Text.dropPrefix? n "D").getD n}" "" s!"mastery drill D{n} (looked under drills/mastery/)"
  if args.contains "--capstone" then
    let n := (after "--capstone").getD ""
    return ← find "capstone" n s!"capstone `{n}` (looked under capstones/)"
  let [t] := args.filter (!·.startsWith "--") | return none
  match Target.parse t with
  | some (.set sc) => return ← find sc "" s!"checkpoint or drill {t}"
  | some (.item { kind := .part "capstone" p, .. }) =>
    if let some (_, d, []) ← setDir? c.layout "capstone" p then return some d
    return none
  | _ =>
    let p ← absPath t
    unless ← p.isDir do return none
    let rel := relOf c p
    let cs := rel.splitOn "/"
    let cs := if cs.headD "" == "math" then cs.drop 1 else cs
    if (cs.length == 2 && ["checkpoints", "capstones"].contains (cs.headD "")) ||
       (cs.length == 3 && cs.take 2 == ["drills", "mastery"]) then return some p
    return none

/-- The name of a part inside its set (`spec` for `CP1-spec-twin`, `sort` for
`capstone-essentials-sort`). -/
def partName (set : FilePath) (capstone : Bool) (id : String) : String :=
  let name := set.fileName.getD ""
  let pre := if capstone then s!"capstone-{name}-" else s!"{(name.splitOn "-").headD name}-"
  (((Text.dropPrefix? id pre).getD id).dropSuffix "-twin").toString

#guard partName "checkpoints/CP1-after-07" false "CP1-spec-twin" == "spec"
#guard partName "capstones/stack-vm" true "capstone-stack-vm-proofs" == "proofs"

/-- `./prove check --checkpoint N [--start] [--twin] | --drill N [--twin] | --capstone <name>`:
every part of the set, then the set's verdict. -/
def cmdCheckSet (c : Ctx) (dir : FilePath) (args : List String) : IO UInt32 := do
  let k ← loadCourse c
  let rel := relOf c dir
  let step := setStep k rel
  let capstone := (rel.splitOn "/").contains "capstones"
  let drill := (rel.splitOn "/").contains "drills"
  -- a drill's step on the paths is `drills`; its record is the drill's own name
  let step' := if drill then dir.fileName.getD step else step
  if args.contains "--start" then
    recordProgress c step' (some "started")
    IO.println s!"{step'}: started at {← nowIso}; recorded in .prove-out/progress.json for your own timing (informational only, nothing was graded)"
    return exitPass
  let opts : CheckOpts := { keep := args.contains "--keep", reference := args.contains "--reference" }
  -- a drill's variants sit in both packages (`software/` in core, `math/` under `math/`): grade the
  -- drill folder of each (open-drills-engine-requests §2)
  let dirs ← if !drill then pure #[dir] else
    #[Package.core, .math].filterMapM fun p => do
      let d := c.layout.pkgRoot p / "drills" / "mastery" / (dir.fileName.getD "")
      return if ← d.isDir then some d else none
  let jobs ← dirs.foldlM (fun acc d => return acc ++ (← setJobs c d (some (args.contains "--twin")))) #[]
  -- a capstone with no part (`your-theorem`, CURRICULUM §4.12 "rubric only") is self-checked:
  -- one line that says so, and no record (a verdict nobody can earn is noise on /progress/)
  if capstone && jobs.isEmpty && (← mirrorParts c dir).isEmpty then
    let rubric := if ← (dir / "RUBRIC.md").pathExists then s!"{rel}/RUBRIC.md" else s!"the rubric in {rel}"
    IO.println s!"{step'}: self-checked: `./prove` grades no part of this capstone; score your work with {rubric}, after the checklist of commands at its top (nothing recorded)"
    return exitPass
  let (code, rs) ← runJobs c jobs opts
  let parts := rs.foldl (fun (acc : Array (String × Array ItemResult)) r =>
    if !((ItemId.parse? r.id).any (·.isPart)) then acc else
    let n := partName dir capstone r.id
    match acc.findIdx? (·.1 == n) with
    | some i => acc.modify i fun (a, xs) => (a, xs.push r)
    | none => acc.push (n, #[r])) #[]
  let state := fun (xs : Array ItemResult) =>
    if xs.all fun r => r.met && !r.starter then "passed" else if xs.all fun r => r.met && r.starter then "in its starter state" else "not met"
  let mirror ← dirs.foldlM (fun acc d => return acc ++ (← mirrorParts c d)) #[]
  let lost := mirror.filter fun n => !parts.any (·.1 == n)
  let rule ← setRule dir drill capstone (parts.map (·.1) ++ lost)
  let passed := fun (n : String) => parts.any fun (m, xs) => m == n && state xs == "passed"
  let stateOf := fun (n : String) => ((parts.find? (·.1 == n)).map (state ·.2)).getD
    s!"is missing from {rel} (restore its folder from the course, for example `git checkout -- {rel}`)"
  let missing := (rule.required.filter (!passed ·)).map fun n => s!"{n} {stateOf n}"
  let groups := (rule.oneOf.filter fun g => !g.any passed).map fun g =>
    s!"one of {", ".intercalate g.toList} must pass ({"; ".intercalate (g.toList.map fun n => s!"{n} {stateOf n}")})"
  let ok := !parts.isEmpty && missing.isEmpty && groups.isEmpty
  let what := if capstone then "the parts `./prove` grades; the rubric and the memo are yours to check"
    else if drill then "one variant passing is the drill's rule; nothing in a drill is self-checked"
    else "the parts `./prove` grades; the README lists the parts you check yourself"
  IO.println (if ok then green c s!"{step'}: passed ({", ".intercalate ((parts.filter (passed ·.1)).map (·.1)).toList}; {what})"
    else red c s!"{step'}: not passed yet: {"; ".intercalate (missing ++ groups).toList}")
  unless opts.reference do
    let all := parts.all fun (_, xs) => state xs == "in its starter state"
    try recordProgress c step' (some (if ok then "pass" else if all && lost.isEmpty then "starter" else "fail"))
    catch e => IO.eprintln s!"note: your progress was not recorded ({e})"
  -- a part missing from the learner's copy is a failure even when every part left is met
  return if ok then exitPass else if lost.isEmpty then code else max code exitFail

end Prove
