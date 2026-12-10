-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common.Basic
import Common.Text
import Common.Id
/-!
# Common.Paths
The course layout (AUTHORING §6, §7.1, §7.2): where chapters, solutions, generated files and
the engine's scratch space live; fact keys; and resolving an item ID to its files.

All paths handed between processes are absolute. Relative paths in JSON and output use `/`.
FROZEN (tools/ARCHITECTURE.md).
-/

namespace Common
open System (FilePath)

/-- The folder names the engine writes to or reads from, relative to the course root. -/
def outDirName : String := ".prove-out"
def wsDirName : String := "ws"
def generatedDirName : String := "generated"

/-- A course checkout (the real course, or a fixture course given with `--root`). -/
structure Layout where
  /-- Absolute path of the course root (the folder with `lakefile.toml`, or a fixture root). -/
  root : FilePath
  deriving Repr, Inhabited

namespace Layout

/-- The root of a package: the course root, or `math/` under it. -/
def pkgRoot (l : Layout) : Package → FilePath
  | .core => l.root
  | .math => l.root / "math"

def chaptersDir (l : Layout) (p : Package) : FilePath := l.pkgRoot p / "chapters"

/-- `solutions/` mirrors the package's paths: `solutions/<path>` solves `<path>` (§6). -/
def solutionsDir (l : Layout) (p : Package) : FilePath := l.pkgRoot p / "solutions"

def outDir (l : Layout) : FilePath := l.root / outDirName
def wsRoot (l : Layout) : FilePath := l.outDir / wsDirName
def generatedDir (l : Layout) : FilePath := l.root / generatedDirName
def logFile (l : Layout) (id : String) : FilePath := l.outDir / s!"{id}.log"
def progressFile (l : Layout) : FilePath := l.outDir / "progress.json"
def leanKindsFile (l : Layout) : FilePath := l.generatedDir / "lean-kinds.json"
def tacticsFile (l : Layout) (p : Package) : FilePath := l.generatedDir / s!"tactics.{p}.json"
def constructsFile (l : Layout) (p : Package) : FilePath := l.generatedDir / s!"constructs.{p}.json"
def structuralKindsFile (l : Layout) : FilePath := l.generatedDir / "structural-kinds.json"
def factsFile (l : Layout) (shard : String) : FilePath := l.generatedDir / "facts" / s!"{shard}.json"
/-- `generated/states/<key>.json` (§9.2); the key's `/` are folders, as the site reads them. -/
def statesFile (l : Layout) (key : String) : FilePath :=
  l.generatedDir / "states" / s!"{key}.json"
/-- `generated/out/<key>.txt` (§9.1): abridged, normalised `./prove` output. -/
def outFile (l : Layout) (key : String) : FilePath :=
  l.generatedDir / "out" / s!"{key}.txt"

end Layout

/-- `a/b/c` from path components, with `/` on every OS. -/
def slashPath (p : FilePath) : String :=
  "/".intercalate (p.components.filter (· != "."))

/-- `p` relative to `base`, with `/`, when `p` is under `base`. -/
def relativeTo? (base p : FilePath) : Option String := do
  let bs := base.components.filter (· != "")
  let ps := p.components.filter (· != "")
  guard (ps.take bs.length == bs)
  return "/".intercalate (ps.drop bs.length)

#guard relativeTo? "/r/course" "/r/course/chapters/05-x/A.lean" == some "chapters/05-x/A.lean"
#guard relativeTo? "/r/course" "/r/other/A.lean" == none

/-- The fact key of a course file (§7.1): its path without `chapters/` (or `math/chapters/`)
and without `.lean`, e.g. `05-connectives/examples/OrSwap`. -/
def factKeyOf? (relPath : String) : Option String := do
  let p ← (Text.dropPrefix? relPath "math/chapters/") <|> (Text.dropPrefix? relPath "chapters/")
  guard (p.endsWith ".lean")
  return String.ofList (p.toList.take (p.length - 5))

#guard factKeyOf? "chapters/05-connectives/examples/OrSwap.lean" == some "05-connectives/examples/OrSwap"
#guard factKeyOf? "math/chapters/30-meeting-mathlib/demos/Use.lean" == some "30-meeting-mathlib/demos/Use"
#guard factKeyOf? "tools/X.lean" == none

/-- The facts shard of a fact key: its chapter number (`05`), §9.1. -/
def factShardOf (key : String) : String := String.ofList (key.toList.take 2)

/-- The solution path of a course file: `solutions/<path>` in its package (§6). -/
def solutionRelPath? (relPath : String) : Option String :=
  match Text.dropPrefix? relPath "math/" with
  | some rest => if rest.startsWith "solutions/" then none else some s!"math/solutions/{rest}"
  | none => if relPath.startsWith "solutions/" then none else some s!"solutions/{relPath}"

#guard solutionRelPath? "chapters/05-c/exercises/02-ex1-or/OrSwap.lean" == some "solutions/chapters/05-c/exercises/02-ex1-or/OrSwap.lean"
#guard solutionRelPath? "math/chapters/31-n/x/A.lean" == some "math/solutions/chapters/31-n/x/A.lean"

/-- The scratch workspace folder name of one check: `<ID>-<unique>`, so parallel checks of the
same item never share a folder (tools/ARCHITECTURE.md, "Process model"). -/
def wsFolderName (id : String) (pid : UInt32) (counter : Nat) (nanos : Nat) : String :=
  s!"{id}-{pid}-{counter}-{nanos % 1000000007}"

/-- Is this the root `lakefile.toml` of the course? -/
def isCourseLakefile (text : String) : Bool :=
  (Text.splitLines text).any fun l => Text.trim l == "name = \"proveit\""

/-- Walk up from `start` to the folder whose `lakefile.toml` names package `proveit`. -/
partial def findCourseRoot (start : FilePath) : IO (Option FilePath) := do
  let lf := start / "lakefile.toml"
  if ← lf.pathExists then
    if isCourseLakefile (← IO.FS.readFile lf) then return some start
  match start.parent with
  | some p => if p == start then return none else findCourseRoot p
  | none => return none

/-- Sorted names of the entries of a directory (empty when it does not exist). -/
def listDir (dir : FilePath) : IO (Array String) := do
  unless (← dir.isDir) do return #[]
  let es ← dir.readDir
  return (es.map (·.fileName)).qsort (· < ·)

/-- The folders of one package whose names start with chapter `nn`'s prefix (dot-folders
skipped). -/
def chapterCandidates (l : Layout) (p : Package) (nn : Nat) : IO (Array String) := do
  return (← listDir (l.chaptersDir p)).filter fun n => n.startsWith (chapterDirPrefix nn) && !n.startsWith "."

/-- The folder of chapter `nn` in one package, if it exists. When several folders start with the
chapter's prefix (a learner's backup copy such as `05-backup`), the one with a solution mirror
wins; with no single such folder, none is chosen (`resolveItem` names the folders). -/
def findChapterDirIn (l : Layout) (p : Package) (nn : Nat) : IO (Option FilePath) := do
  let names ← chapterCandidates l p nn
  if h : names.size = 1 then return some (l.chaptersDir p / names[0])
  let mut mirrored := #[]
  for n in names do
    let rel := (relativeTo? l.root (l.chaptersDir p / n)).getD ""
    if let some sol := solutionRelPath? rel then
      if ← (l.root / sol).isDir then mirrored := mirrored.push n
  if h : mirrored.size = 1 then return some (l.chaptersDir p / mirrored[0]) else return none

/-- The folder of chapter `nn`: its default package first, then the other one. -/
def findChapterDir (l : Layout) (nn : Nat) : IO (Option (Package × FilePath)) := do
  let first := chapterPackage nn
  let second := if first == .core then Package.math else .core
  if let some d ← findChapterDirIn l first nn then return some (first, d)
  if let some d ← findChapterDirIn l second nn then return some (second, d)
  return none

/-- Every folder of chapter `nn`, its default package's first: chapters 40 to 45 keep their
math-lens items that need Mathlib under `math/chapters/` (lesson and chapter targets read both). -/
def chapterDirs (l : Layout) (nn : Nat) : IO (Array FilePath) := do
  let first := chapterPackage nn
  let second := if first == .core then Package.math else .core
  return ((← findChapterDirIn l first nn).toArray ++ (← findChapterDirIn l second nn).toArray)

/-- Everything the engine needs to grade one item. All paths absolute. -/
structure ItemFiles where
  id : ItemId
  pkg : Package
  /-- The item folder (`…/exercises/02-ex1-or-swap`). -/
  dir : FilePath
  /-- `dir` relative to the course root, with `/`. -/
  relDir : String
  checkToml : FilePath
  /-- The `.lean` files directly in `dir`, sorted (subfolders such as `twin/` and dot-files
  excluded). Which of them are graded is decided against the solution mirror (`Prove.checkItem`). -/
  leanFiles : Array FilePath
  /-- The protected mirror folder under `solutions/`. -/
  solutionDir : FilePath
  /-- Other folders whose names also start with the item's prefix (a learner's copy such as
  `01-ex1-AndSwap-old`), relative to the course root; they are not graded. -/
  copies : Array String := #[]
  deriving Repr, Inhabited

/-- The solution file for one learner file of the item (a file in a module folder of a
`meta = "module"` item, `Audit/Attr.lean`, keeps its folder). -/
def ItemFiles.solutionFor (f : ItemFiles) (learner : FilePath) : FilePath :=
  match Text.dropPrefix? learner.toString (f.dir.toString ++ "/") with
  | some rel => f.solutionDir / rel
  | none => f.solutionDir / (learner.fileName.getD "")

/-- The set folder of a checkpoint (`checkpoints/CP1-after-07`), a mastery drill
(`drills/mastery/D1` of the package that holds the part: a drill's math variant is under `math/`),
the reps folder (`drills/reps`, with the rep's folder name as the only word) or a capstone (`capstones/essentials`, the longest name whose folder exists,
since a capstone name may hold `-`), with its package and the words of the path left for the
part. `scope` and `path` as in `ItemKind.part`; for a checkpoint or drill `path` is all part. -/
def setDir? (l : Layout) (scope path : String) : IO (Option (Package × FilePath × List String)) := do
  let ws := if path.isEmpty then [] else path.splitOn "-"
  for pkg in [Package.core, .math] do
    let base := l.pkgRoot pkg
    if scope == "capstone" then
      for n in (List.range ws.length).reverse do
        let d := base / "capstones" / "-".intercalate (ws.take (n + 1))
        if ← d.isDir then return some (pkg, d, ws.drop (n + 1))
    else if scope.startsWith "CP" then
      if let some d := (← listDir (base / "checkpoints")).find? (·.startsWith (scope ++ "-")) then
        return some (pkg, base / "checkpoints" / d, ws)
    else if scope == "rep" then
      -- a rep is `drills/reps/NN-slug` of whichever package holds it (reps 13 to 15 need Mathlib)
      if let some n := (← listDir (base / "drills" / "reps")).find? (·.startsWith (path ++ "-")) then
        return some (pkg, base / "drills" / "reps", [n])
    else
      -- a drill's variants sit in both packages (`software/` in core, `math/` under `math/`,
      -- open-drills-engine-requests §2): a part is in the package whose drill folder holds it
      let d := base / "drills" / "mastery" / scope
      if (← d.isDir) && (ws.isEmpty || (← (d / ws.headD "" / "check.toml").pathExists)) then
        return some (pkg, d, ws)
  -- a part no package holds: the first drill folder, so the caller names what is missing
  if !scope.startsWith "CP" && scope != "capstone" && scope != "rep" then
    for pkg in [Package.core, .math] do
      let d := l.pkgRoot pkg / "drills" / "mastery" / scope
      if ← d.isDir then return some (pkg, d, ws)
  return none

/-- The folder of a part inside its set folder: `st<k>` is `states/<k>-…`, a last word `twin` is
the `twin/` folder of the part before it, anything else is the folder of that name. -/
def partDir (set : FilePath) (ws : List String) : IO FilePath := do
  let twin := ws.getLast? == some "twin" && ws.length > 1
  let ws := if twin then ws.dropLast else ws
  let name := "-".intercalate ws
  let d ← match Text.dropPrefix? name "st" with
    | some k =>
      if k.isEmpty || !k.toList.all Char.isDigit then pure (set / name) else
      let m := (← listDir (set / "states")).find? (·.startsWith (k ++ "-"))
      pure (m.map (set / "states" / ·) |>.getD (set / name))
    | none => pure (set / name)
  return if twin then d / "twin" else d

/-- Resolve an item ID to its files. `Except` carries a learner-facing message. -/
def resolveItem (l : Layout) (id : ItemId) : IO (Except String ItemFiles) := do
  if let .part scope path := id.kind then
    let some (pkg, set, ws) ← setDir? l scope path
      | return .error s!"no folder for {id} (looked under checkpoints/, capstones/, drills/mastery/ and drills/reps/)"
    if ws.isEmpty then return .error s!"usage: {id} is a whole capstone; run ./prove check --capstone {(set.fileName.getD "")}"
    let dir ← partDir set ws
    unless ← (dir / "check.toml").pathExists do return .error s!"no folder for {id} under {(relativeTo? l.root set).getD set.toString}"
    let some rel := relativeTo? l.root dir | return .error s!"{dir} is outside the course root"
    let some solRel := solutionRelPath? rel | return .error s!"{rel} has no solution mirror"
    let names ← listDir dir
    let leanFiles : Array FilePath := (names.filter fun n => n.endsWith ".lean" && !n.startsWith ".").map fun (n : String) => dir / n
    return .ok { id, pkg, dir, relDir := rel, checkToml := dir / "check.toml", leanFiles, solutionDir := l.root / solRel }
  let some (pkg, chDir) ← findChapterDir l id.chapter
    | let names ← chapterCandidates l (chapterPackage id.chapter) id.chapter
      if names.size > 1 then
        return .error s!"usage: several folders start with {chapterDirPrefix id.chapter} ({", ".intercalate names.toList}); keep only the course's folder in chapters/ and move your copy somewhere else"
      return .error s!"no chapter folder for {id} (looked for chapters/{chapterDirPrefix id.chapter}…)"
  let (sub, name, exact) := id.location
  let under := fun (d : FilePath) => if sub.isEmpty then d else d / sub
  -- the same chapter's folder in the other package too: a math-lens item of chapters 40 to 45
  -- that needs Mathlib lives under `math/chapters/4x-…/` (AUTHORING §4.1; open-45-05-math-item-lookup)
  let other := if pkg == .core then Package.math else .core
  let dirs := #[(pkg, chDir)] ++ ((← findChapterDirIn l other id.chapter).map ((other, ·))).toArray
  -- several folders can start with the prefix (a learner's copy `01-ex1-AndSwap-old`, which sorts
  -- before the course's folder): the one with a solution mirror wins, as for chapter folders
  let mut cands : Array (Package × FilePath) := #[]
  for (p, d) in dirs do
    let parent := under d
    if exact then
      if ← (parent / name).isDir then cands := cands.push (p, parent / name)
    else
      for n in ← listDir parent do
        if n.startsWith name && !n.startsWith "." && (← (parent / n).isDir) then cands := cands.push (p, parent / n)
  let mut mirrored := #[]
  for (p, d) in cands do
    if let some sol := solutionRelPath? ((relativeTo? l.root d).getD "") then
      if ← (l.root / sol).isDir then mirrored := mirrored.push (p, d)
  let chosen := if h : cands.size = 1 then some cands[0] else if h : mirrored.size = 1 then some mirrored[0] else none
  let parent := under chDir
  let some (pkg, dir) := chosen
    | if cands.isEmpty then return .error s!"no folder for {id} under {parent}"
      let rels := cands.map fun (_, d) => (relativeTo? l.root d).getD d.toString
      return .error s!"usage: several folders could be {id} ({", ".intercalate rels.toList}); keep the course's folder and move your copies out of {(relativeTo? l.root parent).getD parent.toString}"
  let copies := (cands.filter (·.2 != dir)).map fun (_, d) => (relativeTo? l.root d).getD d.toString
  let some rel := relativeTo? l.root dir | return .error s!"{dir} is outside the course root"
  let names ← listDir dir
  -- dot-files (editor lock files such as `.#A.lean`) are never learner files
  let leanFiles : Array FilePath :=
    (names.filter fun n => n.endsWith ".lean" && !n.startsWith ".").map fun (n : String) => dir / n
  let some solRel := solutionRelPath? rel | return .error s!"{rel} has no solution mirror"
  return .ok { id, pkg, dir, relDir := rel, checkToml := dir / "check.toml", leanFiles,
               solutionDir := l.root / solRel, copies }

end Common
