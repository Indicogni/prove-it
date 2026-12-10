-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Course
import Prove.Check
/-!
# Prove.Cmd.Path
Paths and navigation (AUTHORING §4.2, §8.2, §10.1, §10.6): `path` sets or shows the learner's path
and lens (`.prove-out/path.json`), `next` prints the lesson after the furthest one with a recorded
result, `url` prints a short URL. `live` is `Prove.Cmd.Live`.
Owner: CLI builder.
-/

namespace Prove
open Common System

/-- The lesson an item, lesson or chapter ID belongs to. -/
def lessonOfId (id : String) : String := String.ofList (id.toList.take 5)

/-- Is `s` a lesson step (`07-05`)? -/
def isLessonStep (s : String) : Bool :=
  s.length == 5 && s.toList.getD 2 ' ' == '-' && (s.toList.filter Char.isDigit).length == 4

/-- Is a path step done by these passed progress IDs? A lesson by any item of it, a gate by itself
or its twin, a checkpoint, capstone or the drills by their own ID (Phase 5: `lessonOfId` cut
`capstone-blueprint` to `capst`, so a capstone pass never counted). -/
def stepDone (ids : Array String) (step : String) : Bool :=
  ids.any fun id => id == step || (isLessonStep step && lessonOfId id == step) ||
    (step.endsWith "-gate" && id == step ++ "-twin")

#guard stepDone #["07-05-ex3"] "07-05" && stepDone #["capstone-blueprint"] "capstone-blueprint" &&
  !stepDone #["capstone-blueprint-x"] "capst" && stepDone #["07-gate-twin"] "07-gate" && !stepDone #["CP1-spec"] "CP1"

def pathUsage (k : Course) : String :=
  s!"usage: ./prove path [{"|".intercalate k.pathNames.toList}] [--lens code|math|both] [--list]"

/-- Every `capstone_choice` of `site/paths.json`, as the steps the expansion writes. -/
def capstoneChoices (k : Course) : Array (Array String) :=
  match k.pathsJson.getObjVal? "paths" with
  | .ok (.obj kvs) => kvs.toArray.flatMap fun (_, p) =>
      (jArr p "steps").filterMap fun st => (jStrs st "capstone_choice").map ("capstone-" ++ ·) |> fun cs =>
        if cs.isEmpty then none else some cs
  | _ => #[]

/-- One variant for `--list`: lessons a lens skips are left out, and a capstone choice is one step
(`capstone: one of stack-vm | policy-engine`). -/
def listedSteps (k : Course) (lens : String) (v : Array String) : Array String := Id.run do
  let v := v.filter fun s => match k.lesson? s with
    | some l => lens == "both" || l.lenses.isEmpty || l.lenses.contains lens
    | none => true
  let mut out := #[]
  let mut i := 0
  while i < v.size do
    match (capstoneChoices k).find? fun cs => cs.size > 1 && v.extract i (i + cs.size) == cs with
    | some cs =>
      out := out.push s!"capstone: one of {" | ".intercalate (cs.map (·.drop 9 |>.toString)).toList}"
      i := i + cs.size
    | none => out := out.push v[i]!; i := i + 1
  return out

/-- `./prove path [name] [--lens code|math|both] [--list]`. Without a name or `--lens` it shows
the chosen path and writes nothing; `--help` and an unknown flag print the usage line. -/
def cmdPath (c : Ctx) (args : List String) : IO UInt32 := do
  let k ← loadCourse c
  -- the walk review: `path --help` re-saved the current path instead of printing the usage
  if args.contains "--help" || args.contains "-h" then IO.println (pathUsage k); return exitPass
  if let some f := args.find? fun a => a.startsWith "-" && !["--lens", "--list"].contains a then
    throw <| IO.userError s!"{pathUsage k} (unknown flag {f})"
  let (cur, curLens) ← loadPathChoice c
  let lens := match args.dropWhile (· != "--lens") with | _ :: l :: _ => l | _ => curLens
  -- the positional argument is the path; the word after `--lens` is the lens (open-00-requests §16:
  -- `path math --lens math` dropped the path because it equals the lens)
  let rec positional : List String → List String
    | "--lens" :: _ :: rest => positional rest
    | a :: rest => if a.startsWith "--" then positional rest else a :: positional rest
    | [] => []
  let name := (positional args).headD cur
  unless k.pathNames.contains name do throw <| IO.userError (pathUsage k)
  unless ["code", "math", "both"].contains lens do throw <| IO.userError "usage: --lens code|math|both"
  let chosen ← (pathFile c).pathExists
  let vs ← liftExceptStr "paths" (k.expand name)
  let count := fun (v : Array String) => ((listedSteps k lens v).filter (k.lesson? · |>.isSome)).size
  let variants := if vs.size > 1 then s!"; {vs.size} ways through it, which --list shows" else ""
  -- `--list` only shows a path: it never sets it (open-31-engine-requests §6)
  if args.contains "--list" then
    IO.println s!"path: {name}  lens: {lens}  ({count (vs[0]?.getD #[])} lessons{variants}); listed only, your path is still {cur}"
    for (v, i) in vs.zipIdx do IO.println s!"{if vs.size > 1 then s!"way {i + 1}" else "steps"}: {" ".intercalate (listedSteps k lens v).toList}"
    return exitPass
  let show_ := (positional args).isEmpty && !args.contains "--lens"
  unless show_ do writeJson (pathFile c) (Lean.Json.mkObj [("path", name), ("lens", lens)])
  IO.println s!"path: {name}  lens: {lens}  ({count (vs[0]?.getD #[])} lessons{variants}){if show_ && !chosen then "; not chosen yet (the default)" else ""}"
  -- with no argument: the choices, one line each, and an example (Phase 5: only the current path
  -- was printed)
  if show_ then
    let info := ((← readJson ((← c.dataRoot) / "site" / "site.json")).getObjVal? "paths_info").toOption.getD .null
    IO.println (pathUsage k)
    IO.println "paths:"
    for n in k.pathNames do
      let who := (info.getObjVal? n).toOption.map (jStr · "for") |>.getD ""
      IO.println s!"  {n}{"".pushn ' ' (18 - n.length)}{who}"
    IO.println "lenses (which examples and exercises you see where a lesson has two):"
    IO.println "  code              programs and software examples"
    IO.println "  math              mathematics examples"
    IO.println "  both              both kinds (the default)"
    IO.println "example: ./prove path math-express --lens math"
  -- leaving a path for one with lessons it skipped: `./prove next` walks the new path's order, so
  -- the skipped lessons still ahead come back (chapter 12 review: math-express to math sent the
  -- learner back to 09, 10, 11 and 12-04)
  if chosen && name != cur then
    let old ← liftExceptStr "paths" (k.expand cur)
    let done := (← loadProgress c).filter (·.verdict == "pass") |>.map (·.id)
    let steps := vs[0]?.getD #[]
    let from_ := ((steps.zipIdx.filter fun (s, _) => stepDone done s).back?.map (·.2 + 1)).getD 0
    let extra := (steps.extract from_ steps.size).filter fun s => (k.lesson? s).isSome && !old.any (·.contains s)
    if !extra.isEmpty then
      let shown := " ".intercalate (extra.extract 0 6).toList ++ (if extra.size > 6 then " …" else "")
      IO.println s!"note: {extra.size} lesson{if extra.size == 1 then "" else "s"} ahead on {name} {if extra.size == 1 then "is" else "are"} not on {cur} ({shown}); `./prove next` will name {if extra.size == 1 then "it" else "them"}. To keep your place, run `./prove path {cur}`."
  IO.println "next: ./prove next"
  return exitPass

/-- A path's steps with each chapter's gate after the chapter's last lesson on it (`07-gate`), when
the chapter has one. -/
def withGates (c : Ctx) (k : Course) (steps : Array String) : IO (Array String) := do
  let mut out := #[]
  for h : i in [0:steps.size] do
    let s := steps[i]
    out := out.push s
    let some l := k.lesson? s | continue
    let nextSame := (steps[i + 1]?.bind k.lesson?).any (·.folder == l.folder)
    let gate := s!"{s.take 2}-gate"
    if !nextSame && !steps.contains gate && (← ((← c.dataRoot) / l.folder / "gate").isDir) then out := out.push gate
  return out

/-- Does a step have something `./prove check` grades (a lesson with an exercise, a gate, a set)? -/
def gradedStep (c : Ctx) (k : Course) (s : String) : IO Bool := do
  let some l := k.lesson? s | return true
  let ex := (← c.dataRoot) / l.folder / "exercises"
  return (← listDir ex).any (·.startsWith s!"{s.drop 3}-")

/-- The command that checks a step. -/
def stepCommand (s : String) : String :=
  match Text.dropPrefix? s "capstone-" with
  | some n => s!"./prove check --capstone {n}"
  | none => if s == "drills" then "./prove path --list (the drills are listed there)" else s!"./prove check {s}"

/-- `./prove next [--gaps]`: the entry after the furthest step with a pass, each chapter's gate
counted after its last lesson; earlier steps with no pass are counted, and `--gaps` lists them. -/
def cmdNext (c : Ctx) (args : List String) : IO UInt32 := do
  let k ← loadCourse c
  let (name, _) ← loadPathChoice c
  let some steps := (← liftExceptStr "paths" (k.expand name))[0]? | return exitSetup
  let steps ← withGates c k steps
  let done := (← loadProgress c).filter (·.verdict == "pass") |>.map (·.id)
  let last := (steps.zipIdx.filter fun (s, _) => stepDone done s).back?.map (·.2)
  let upto := (last.map (· + 1)).getD 0
  let gaps ← (steps.extract 0 upto).filterM fun s => do return !stepDone done s && (← gradedStep c k s)
  if args.contains "--gaps" then
    if gaps.isEmpty then IO.println s!"{name}: no earlier step without a pass"
    for s in gaps do IO.println s!"  {s}  {stepCommand s}"
    return exitPass
  match steps[upto]? with
  | none => IO.println s!"{name}: every step done"
  | some step =>
    match k.lesson? step with
    | some l =>
      let exists_ ← (c.layout.root / l.file).pathExists
      IO.println s!"next on {name}: {l.id}  {l.title}\n  read:  {l.file}{if exists_ then "" else "  (not written yet)"}\n  page:  {siteBase}{l.id}\n  check: ./prove check {l.id}"
    | none =>
      let what := if step.endsWith "-gate" then s!"  (chapter {step.take 2}'s gate)" else ""
      IO.println s!"next on {name}: {step}{what}\n  check: {stepCommand step}"
  unless gaps.isEmpty do
    IO.println s!"({gaps.size} earlier item{if gaps.size == 1 then "" else "s"} on your path {if gaps.size == 1 then "has" else "have"} no pass yet; ./prove next --gaps lists {if gaps.size == 1 then "it" else "them"})"
  return exitPass

/-- The short URL of an ID or a course path (§10.1). -/
def shortUrlOf (c : Ctx) (arg : String) : IO String := do
  -- an ID the course does not have: a usage error with the closest lesson, never a 404 URL
  -- (Phase 5: `./prove url 99-99` printed one and exited 0)
  let unknown := fun (what : String) => do
    let k ← loadCourse c
    let ids := k.lessons.map (·.id)
    let key := fun (s : String) => (s.toList.filter Char.isDigit).take 4 |> String.ofList |>.toNat? |>.getD 0
    let n := key arg
    let best := ids.foldl (fun (acc : Option String) i => match acc with
      | some b => if (Int.natAbs (key i - n : Int)) < Int.natAbs (key b - n : Int) then some i else acc
      | none => some i) none
    throw <| IO.userError s!"usage: no {what} {arg} in this course{(best.map (s!"; the closest lesson is {·}")).getD ""}"
  match Target.parse arg with
  | some (.item id) =>
    if id.isPart || (← resolveItem c.layout id) matches .ok _ then return shortUrl arg
    unknown "lesson or exercise"
  | some (.lesson _ _) =>
    if (← loadCourse c).lesson? arg |>.isSome then return siteBase ++ arg
    unknown "lesson or exercise"
  | some (.chapter nn) =>
    if (← findChapterDir c.layout nn).isSome then return siteBase ++ arg
    unknown "chapter"
  | some _ => return siteBase ++ arg
  | none =>
    -- a capstone by name (`essentials`) or one of its parts (`essentials-sort`): its short page
    -- `/x/capstone-<name>[-<part>]` (open-site-fixer-requests §12)
    for base in [c.layout.root / "capstones", c.layout.root / "math" / "capstones"] do
      for d in ← listDir base do
        if arg == d then return shortUrl s!"capstone-{arg}"
        if let some part := Text.dropPrefix? arg (d ++ "-") then
          if ← (base / d / part).isDir then return shortUrl s!"capstone-{arg}"
    let p ← absPath arg
    let rel := relOf c p
    let dir := if ← p.isDir then p else p.parent.getD p
    if let some id := itemIdOfRel? (relOf c dir) then return shortUrl id
    let cs := rel.splitOn "/"
    let cs := if cs.headD "" == "math" then cs.drop 1 else cs
    match cs with
    | "chapters" :: ch :: "lessons" :: f :: _ => return siteBase ++ s!"{String.ofList (ch.toList.take 2)}-{String.ofList (f.toList.take 2)}"
    | "chapters" :: ch :: _ => return siteBase ++ ch ++ "/"
    | _ => throw <| IO.userError s!"usage: no page for {arg}"

/-- `./prove url <ID|path> [--open]`. -/
def cmdUrl (c : Ctx) (args : List String) : IO UInt32 := do
  let [arg] := args.filter (· != "--open") | throw <| IO.userError "usage: ./prove url <ID|path> [--open]"
  let u ← shortUrlOf c arg
  IO.println u
  if args.contains "--open" then
    let (cmd, xs) := if System.Platform.isWindows then ("cmd", #["/c", "start", u])
      else if System.Platform.isOSX then ("open", #[u]) else ("xdg-open", #[u])
    discard <| IO.Process.output { cmd, args := xs }
  return exitPass

end Prove
