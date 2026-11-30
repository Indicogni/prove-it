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
result, `url` prints a short URL, `live` prints a live.lean-lang.org link with the version caveat.
Owner: CLI builder.
-/

namespace Prove
open Common System

/-- `./prove path [name] [--lens code|math|both] [--list]`. -/
def cmdPath (c : Ctx) (args : List String) : IO UInt32 := do
  let k ← loadCourse c
  let (cur, curLens) ← loadPathChoice c
  let lens := match args.dropWhile (· != "--lens") with | _ :: l :: _ => l | _ => curLens
  let name := (args.filter fun a => !a.startsWith "--" && a != lens).headD cur
  unless k.pathNames.contains name do
    throw <| IO.userError s!"usage: ./prove path [{"|".intercalate k.pathNames.toList}] [--lens code|math|both]"
  unless ["code", "math", "both"].contains lens do throw <| IO.userError "usage: --lens code|math|both"
  writeJson (pathFile c) (Lean.Json.mkObj [("path", name), ("lens", lens)])
  let vs ← liftExceptStr "paths" (k.expand name)
  let ls := (vs[0]?.getD #[]).filter (k.lesson? · |>.isSome)
  IO.println s!"path: {name}  lens: {lens}  ({ls.size} lessons{if vs.size > 1 then s!", {vs.size} variants" else ""})"
  if args.contains "--list" then
    for (v, i) in vs.zipIdx do IO.println s!"variant {i + 1}: {" ".intercalate v.toList}"
  IO.println "next: ./prove next"
  return exitPass

/-- The lesson an item, lesson or chapter ID belongs to. -/
def lessonOfId (id : String) : String := String.ofList (id.toList.take 5)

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

/-- `encodeURIComponent` with `(` and `)` escaped too, as lean4web does (R5). -/
def uriEncode (s : String) : String :=
  let keep := fun (b : UInt8) => (b ≥ 65 && b ≤ 90) || (b ≥ 97 && b ≤ 122) || (b ≥ 48 && b ≤ 57) ||
    "-_.!~*'".toList.any (·.toNat == b.toNat)
  let hex := "0123456789ABCDEF".toList
  s.toUTF8.foldl (fun acc b => if keep b then acc.push (Char.ofNat b.toNat)
    else acc ++ s!"%{hex[b.toNat / 16]!}{hex[b.toNat % 16]!}") ""

#guard uriEncode "theorem t (p : Prop) : p ∧ q" == "theorem%20t%20%28p%20%3A%20Prop%29%20%3A%20p%20%E2%88%A7%20q"

/-- `./prove live <file>[:decl]`: a live.lean-lang.org link to the whole file (§10.6). -/
def cmdLive (c : Ctx) (args : List String) : IO UInt32 := do
  let [arg] := args | throw <| IO.userError "usage: ./prove live <file>[:decl]"
  let file := (arg.splitOn ":").headD arg
  let p ← absPath file
  unless ← p.pathExists do throw <| IO.userError s!"usage: {file} does not exist"
  let url := "https://live.lean-lang.org/#project=mathlib-stable&code=" ++ uriEncode (← IO.FS.readFile p)
  IO.println url
  IO.println "Runs the playground's current stable Lean, not this course's pinned 4.36.0; messages may differ."
  IO.println s!"Verdicts come from ./prove check.{if url.length > 8000 then " This link is long; some browsers cut long links." else ""}"
  let _ := c
  return exitPass

end Prove
