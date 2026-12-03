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

/-- `./prove path [name] [--lens code|math|both] [--list]`. -/
def cmdPath (c : Ctx) (args : List String) : IO UInt32 := do
  let k ← loadCourse c
  let (cur, curLens) ← loadPathChoice c
  let lens := match args.dropWhile (· != "--lens") with | _ :: l :: _ => l | _ => curLens
  -- the positional argument is the path; the word after `--lens` is the lens (open-00-requests §16:
  -- `path math --lens math` dropped the path because it equals the lens)
  let rec positional : List String → List String
    | "--lens" :: _ :: rest => positional rest
    | a :: rest => if a.startsWith "--" then positional rest else a :: positional rest
    | [] => []
  let name := (positional args).headD cur
  unless k.pathNames.contains name do
    throw <| IO.userError s!"usage: ./prove path [{"|".intercalate k.pathNames.toList}] [--lens code|math|both]"
  unless ["code", "math", "both"].contains lens do throw <| IO.userError "usage: --lens code|math|both"
  let chosen ← (pathFile c).pathExists
  let vs ← liftExceptStr "paths" (k.expand name)
  -- `--list` only shows a path: it never sets it (open-31-engine-requests §6)
  if args.contains "--list" then
    let ls := (vs[0]?.getD #[]).filter (k.lesson? · |>.isSome)
    IO.println s!"path: {name}  ({ls.size} lessons{if vs.size > 1 then s!", {vs.size} variants" else ""}); listed only, your path is still {cur}"
    for (v, i) in vs.zipIdx do IO.println s!"variant {i + 1}: {" ".intercalate v.toList}"
    return exitPass
  writeJson (pathFile c) (Lean.Json.mkObj [("path", name), ("lens", lens)])
  let ls := (vs[0]?.getD #[]).filter (k.lesson? · |>.isSome)
  IO.println s!"path: {name}  lens: {lens}  ({ls.size} lessons{if vs.size > 1 then s!", {vs.size} variants" else ""})"
  -- leaving a path for one with lessons it skipped: `./prove next` walks the new path's order, so
  -- the skipped lessons still ahead come back (chapter 12 review: math-express to math sent the
  -- learner back to 09, 10, 11 and 12-04)
  if chosen && name != cur then
    let old ← liftExceptStr "paths" (k.expand cur)
    let done := (← loadProgress c).filter (·.verdict == "pass") |>.map (lessonOfId ·.id)
    let steps := vs[0]?.getD #[]
    let from_ := ((steps.zipIdx.filter fun (s, _) => done.contains s).back?.map (·.2 + 1)).getD 0
    let extra := (steps.extract from_ steps.size).filter fun s => (k.lesson? s).isSome && !old.any (·.contains s)
    if !extra.isEmpty then
      let shown := " ".intercalate (extra.extract 0 6).toList ++ (if extra.size > 6 then " …" else "")
      IO.println s!"note: {extra.size} lesson{if extra.size == 1 then "" else "s"} ahead on {name} {if extra.size == 1 then "is" else "are"} not on {cur} ({shown}); `./prove next` will name {if extra.size == 1 then "it" else "them"}. To keep your place, run `./prove path {cur}`."
  IO.println "next: ./prove next"
  return exitPass

/-- `./prove next`: the entry after the furthest lesson with a recorded result. -/
def cmdNext (c : Ctx) (_args : List String) : IO UInt32 := do
  let k ← loadCourse c
  let (name, _) ← loadPathChoice c
  let some steps := (← liftExceptStr "paths" (k.expand name))[0]? | return exitSetup
  let done := (← loadProgress c).filter (·.verdict == "pass") |>.map (lessonOfId ·.id)
  let last := (steps.zipIdx.filter fun (s, _) => done.contains s).back?.map (·.2)
  let some step := steps[(last.map (· + 1)).getD 0]? | IO.println s!"{name}: every step done"; return exitPass
  match k.lesson? step with
  | some l =>
    let exists_ ← (c.layout.root / l.file).pathExists
    IO.println s!"next on {name}: {l.id}  {l.title}\n  read:  {l.file}{if exists_ then "" else "  (not written yet)"}\n  page:  {siteBase}{l.id}\n  check: ./prove check {l.id}"
  | none => IO.println s!"next on {name}: {step}"
  return exitPass

/-- The short URL of an ID or a course path (§10.1). -/
def shortUrlOf (c : Ctx) (arg : String) : IO String := do
  match Target.parse arg with
  | some (.item _) => return shortUrl arg
  | some _ => return siteBase ++ arg
  | none =>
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
