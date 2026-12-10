-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean.Data.Json
import Std.Time
import Common
import Prove.Ctx
/-!
# Prove.Course
Course data the CLI reads (AUTHORING §4.2, §7.2): the lessons of every `chapter.json`, the path
lists expanded from `site/paths.json`, and the learner's local state in `.prove-out/`
(`path.json`, `progress.json`). Path expansion follows the step rules of `site/paths.json`,
the Mastery `closure` step included (`Course.closeRequires`).
Owner: CLI builder.
-/

namespace Prove
open Common System Lean

/-- Read a JSON file, with the path in the error. -/
def readJson (p : FilePath) : IO Json := do
  unless ← p.pathExists do throw <| IO.userError s!"setup problem: {p} is missing"
  match Json.parse (← IO.FS.readFile p) with
  | .ok j => return j
  | .error e => throw <| IO.userError s!"course problem: {p} is not JSON: {e}"

/-- Write a JSON file atomically: a temporary file in the same folder, then a rename, so a reader
never sees it half written (red-team round 2: concurrent checks read a truncated progress.json). -/
def writeJson (p : FilePath) (j : Json) : IO Unit := do
  if let some d := p.parent then IO.FS.createDirAll d
  let tmp : FilePath := p.toString ++ s!".{← IO.Process.getPID}.{← IO.monoNanosNow}.tmp"
  IO.FS.writeFile tmp (j.pretty ++ "\n")
  try IO.FS.rename tmp p
  catch e =>
    try IO.FS.removeFile tmp catch _ => pure ()
    throw e

def jStr (j : Json) (k : String) : String := (j.getObjValAs? String k).toOption.getD ""
def jStrs (j : Json) (k : String) : Array String := (j.getObjValAs? (Array String) k).toOption.getD #[]
def jArr (j : Json) (k : String) : Array Json := (j.getObjValAs? (Array Json) k).toOption.getD #[]

structure Lesson where
  id : String
  title : String
  slug : String
  lane : String
  experimental : Bool
  forPaths : Array String
  introduces : Array String
  constructs : Array String
  /-- Lessons this one builds on (`requires`), which the Mastery closure supplies. -/
  requires : Array String := #[]
  /-- The lenses a first-time lesson is on (`lenses`; empty: every lens). -/
  lenses : Array String := #[]
  /-- The chapter folder relative to the course root (`chapters/05-connectives`). -/
  folder : String
  deriving Repr, Inhabited

def Lesson.file (l : Lesson) : String := s!"{l.folder}/lessons/{String.ofList (l.id.toList.drop 3)}-{l.slug}.md"

structure Course where
  lessons : Array Lesson
  pathsJson : Json
  deriving Inhabited

/-- Paths, chapter fragments and registries come from the course root when it has
`site/paths.json`, else from the engine checkout (fixture courses such as the selftest). -/
def Ctx.dataRoot (c : Ctx) : IO FilePath := do
  if ← (c.layout.root / "site" / "paths.json").pathExists then return c.layout.root
  return c.engineRoot

def loadCourse (c : Ctx) : IO Course := do
  let root ← c.dataRoot
  let mut lessons : Array Lesson := #[]
  for base in [root / "chapters", root / "math" / "chapters"] do
    for name in ← listDir base do
      let f := base / name / "chapter.json"
      unless ← f.pathExists do continue
      let j ← readJson f
      let folder := jStr j "folder"
      for l in jArr j "lessons" do
        let experimental := (l.getObjValAs? Bool "experimental").toOption.getD false
        lessons := lessons.push {
          id := jStr l "id", title := jStr l "title", slug := jStr l "slug", lane := jStr l "lane",
          experimental, forPaths := jStrs l "for_paths", introduces := jStrs l "introduces",
          constructs := jStrs l "constructs", requires := jStrs l "requires", lenses := jStrs l "lenses", folder }
  return { lessons := lessons.qsort (·.id < ·.id), pathsJson := ← readJson (root / "site" / "paths.json") }

def Course.lesson? (k : Course) (id : String) : Option Lesson := k.lessons.find? (·.id == id)

def Course.pathNames (k : Course) : Array String :=
  match k.pathsJson.getObjVal? "paths" with
  | .ok (.obj kvs) => kvs.toArray.map (·.1)
  | _ => #[]

/-- The fast-lane replacement: drop `replaces`; each chapter's `with` lesson takes the place of
the first replaced lesson of that chapter. -/
def replaceLane (xs replaces with_ : Array String) : Array String := Id.run do
  let mut out := #[]
  for x in xs do
    if !replaces.contains x then out := out.push x
    else if (xs.find? fun y => replaces.contains y && y.take 3 == x.take 3) == some x then
      out := out ++ with_.filter (·.take 3 == x.take 3)
  return out

#guard replaceLane #["a", "01-01", "01-02", "01-06", "02-01", "b"] #["01-01", "01-02", "02-01"] #["01-00", "02-00"] ==
  #["a", "01-00", "01-06", "02-00", "b"]

/-- Append without repeating an entry; a checkpoint goes after the last lesson of its chapter. -/
def addSteps (k : Course) (vs : Array (Array String)) (xs : Array String) : Array (Array String) :=
  vs.map fun v => xs.foldl (fun v x =>
    if v.contains x then v else
    let after := (((k.pathsJson.getObjValD "checkpoints").getObjValD x).getObjValAs? String "after").toOption
    match after.bind fun a => (v.zipIdx.filter (·.1.startsWith (a ++ "-"))).back? with
    | some (_, i) => v.insertIdxIfInBounds (i + 1) x
    | none => v.push x) v

/-- The Mastery `closure` (AUTHORING §4.1, the `closure` rule of `site/paths.json`): every lesson
that a lesson of the variant `requires` and the variant lacks, followed transitively, inserted in
course order before its first lesson of chapter 40 or later. Through `math` it adds nothing.
Through math-express it supplies the lessons that path skips and a Mastery lesson requires,
02-06, 09-06, 10-03, 10-04, 11-06 and 12-04 at this writing (`./prove path mastery-math --list`,
variant 3, is the current list); it never adds a lesson that is only recalled or cited, so a
RECALL card or a back-reference to a skipped lesson is caught by the site's route lints. -/
def Course.closeRequires (k : Course) (v : Array String) : Array String := Id.run do
  let reqs := fun (id : String) => ((k.lesson? id).map (·.requires)).getD #[]
  let mut need : Array String := #[]
  let mut todo := v.flatMap reqs
  let mut fuel := 1000
  while fuel > 0 && !todo.isEmpty do
    fuel := fuel - 1
    let r := todo.back!
    todo := todo.pop
    if v.contains r || need.contains r || (k.lesson? r).isNone then continue
    need := need.push r
    todo := todo ++ reqs r
  if need.isEmpty then return v
  let mastery := fun (s : String) => s.length == 5 && ((s.take 2).toString.toNat?).any (· ≥ 40)
  let at_ := (v.findIdx? mastery).getD v.size
  return v.extract 0 at_ ++ need.qsort (· < ·) ++ v.extract at_ v.size

#guard Course.closeRequires { lessons := #[{ (default : Lesson) with id := "02-06" },
    { (default : Lesson) with id := "44-01", requires := #["02-06"] }], pathsJson := .null }
  #["01-00", "CP1", "40-01", "44-01"] == #["01-00", "CP1", "02-06", "40-01", "44-01"]
#guard Course.closeRequires { lessons := #[{ (default : Lesson) with id := "44-01", requires := #["02-06"] }], pathsJson := .null }
  #["02-06", "44-01"] == #["02-06", "44-01"]

/-- Expand one named path into its variants (a fast-lane alternative or a `path_choice` adds
variants; every variant keeps the path's name, so path-specific introductions still apply). -/
partial def Course.expand (k : Course) (name : String) : Except String (Array (Array String)) := do
  let some p := (k.pathsJson.getObjVal? "paths" >>= (·.getObjVal? name)).toOption
    | throw s!"unknown path `{name}`"
  let mut vs : Array (Array String) := #[#[]]
  let mut fast := false
  let mut closure := false
  for st in jArr p "steps" do
    if (st.getObjValAs? Bool "closure").toOption == some true then closure := true
    let add := fun (xs : Array String) (vs : Array (Array String)) => addSteps k vs xs
    if (st.getObjValAs? String "alternative").toOption == some "math_fast_lane" then fast := true
    if let .ok l := st.getObjVal? "lessons" then
      let xs := match l with
        | .str s => jStrs k.pathsJson (String.ofList (s.toList.drop 1))
        | _ => (fromJson? l : Except String (Array String)).toOption.getD #[]
      vs := add xs vs
    if let .ok chs := st.getObjValAs? (Array String) "chapters" then
      let ex := jStrs st "exclude"
      let lens := jStrs st "lens_lessons"
      let xs := k.lessons.filter fun l => chs.any (l.id.startsWith ·) && !l.experimental &&
        ((l.lane == "none" && !ex.contains l.id) || lens.contains l.id || l.forPaths.contains name)
      vs := add (xs.map (·.id)) vs
    for (key, pre) in [("checkpoint", ""), ("capstone", "capstone-")] do
      if let .ok s := st.getObjValAs? String key then vs := add #[pre ++ s] vs
    if let .ok cs := st.getObjValAs? (Array String) "capstone_choice" then
      vs := add (cs.map ("capstone-" ++ ·)) vs
    if (st.getObjValAs? Bool "drills").toOption == some true then vs := add #["drills"] vs
    let subs := match st.getObjValAs? String "path" with
      | .ok s => #[s]
      | _ => jStrs st "path_choice"
    if !subs.isEmpty then
      let mut nv := #[]
      for s in subs do
        for sv in ← k.expand s do nv := nv ++ vs.map (· ++ sv)
      vs := nv
  if fast then
    let fl := (k.pathsJson.getObjVal? "math_fast_lane").toOption.getD .null
    vs := vs ++ vs.map (replaceLane · (jStrs fl "replaces") (jStrs fl "with"))
  if closure then vs := vs.map k.closeRequires
  return vs

/-- Every path variant, as the policy's `PathList`s. -/
def Course.pathLists (k : Course) : Except String (Array PathList) := do
  let mut out := #[]
  for n in k.pathNames do
    for v in ← k.expand n do out := out.push { name := n, lessons := v }
  return out

/-! ## Learner state in `.prove-out/` -/

def pathFile (c : Ctx) : FilePath := c.layout.outDir / "path.json"

/-- `(path, lens)`; default `essentials`, `both`. -/
def loadPathChoice (c : Ctx) : IO (String × String) := do
  if ← (pathFile c).pathExists then
    let j ← readJson (pathFile c)
    return (jStr j "path", jStr j "lens")
  return ("essentials", "both")

structure ResultRow where
  id : String
  verdict : String
  at_ : String
  hint : Nat
  deriving Repr, Inhabited

def ResultRow.toJson (r : ResultRow) : Json :=
  Json.mkObj [("id", r.id), ("verdict", r.verdict), ("at", r.at_), ("hint", r.hint)]

/-- The recorded results. A file that is not JSON (an interrupted write before red-team round 2's
atomic writes) counts as empty, with a note: it is the learner's own record, never a course
problem. -/
def loadProgress (c : Ctx) : IO (Array ResultRow) := do
  let p := c.layout.progressFile
  unless ← p.pathExists do return #[]
  let .ok j := Json.parse (← IO.FS.readFile p)
    | IO.eprintln s!"note: .prove-out/progress.json was damaged (an interrupted write); it was started again"
      return #[]
  return (jArr j "results").map fun r =>
    { id := jStr r "id", verdict := jStr r "verdict", at_ := jStr r "at",
      hint := (r.getObjValAs? Nat "hint").toOption.getD 0 }

def saveProgress (c : Ctx) (rs : Array ResultRow) : IO Unit :=
  writeJson c.layout.progressFile (Json.mkObj [("v", 1), ("results", Json.arr (rs.map (·.toJson)))])

/-- UTC time as `YYYY-MM-DDTHH:MM:SSZ` (civil-from-days, H. Hinnant). -/
def nowIso : IO String := do
  let s := (← Std.Time.Timestamp.now).toSecondsSinceUnixEpoch.val.toNat
  let (days, rem) := (s / 86400, s % 86400)
  let z := days + 719468
  let era := z / 146097
  let doe := z - era * 146097
  let yoe := (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
  let doy := doe - (365 * yoe + yoe / 4 - yoe / 100)
  let mp := (5 * doy + 2) / 153
  let d := doy - (153 * mp + 2) / 5 + 1
  let m := if mp < 10 then mp + 3 else mp - 9
  let y := yoe + era * 400 + (if m ≤ 2 then 1 else 0)
  return s!"{y}-{pad2 m}-{pad2 d}T{pad2 (rem / 3600)}:{pad2 (rem % 3600 / 60)}:{pad2 (rem % 60)}Z"

/-- Record a verdict (`pass`, `fail`, `starter`) or a hint level for an item. -/
def recordProgress (c : Ctx) (id : String) (verdict? : Option String) (hint : Nat := 0) : IO Unit := do
  let rs ← loadProgress c
  let at_ ← nowIso
  let old := rs.find? (·.id == id)
  let row : ResultRow := { id, at_, verdict := verdict?.getD ((old.map (·.verdict)).getD "none"),
                           hint := max hint ((old.map (·.hint)).getD 0) }
  saveProgress c ((rs.filter (·.id != id)).push row)

end Prove
