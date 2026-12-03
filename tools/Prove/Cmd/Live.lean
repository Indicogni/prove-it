-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Course
import Prove.Check
import Prove.LiveLink
/-!
# Prove.Cmd.Live
live.lean-lang.org links (AUTHORING §10.6) and the browser versions of practice items.

* `./prove live <file>[:decl]` prints a link to the file as it is now, or to one declaration
  with the file's imports and namespace; `./prove live <ID>` does the same for an item's files.
  Every link is printed with the version caveat, and a source over `Live.maxCode` characters is
  refused (the link would be too long to share).
* **Browser versions** (`browserVersions`, written by `./prove dev gen` to `generated/live.json`):
  every Warm-up and Core exercise of a lesson on the Essentials path, both lens variants, gets a
  link to its starter as the course ships it, under a first line saying it is ungraded. The site
  shows the link next to the item; a learner works through Essentials in the browser and reports
  the result on the progress page.
Owner: engine owner.
-/

namespace Prove
open Common System Lean

/-- The first line of a browser version. -/
def browserHeader (id : String) : String :=
  s!"-- Browser version of {id}: ungraded. `./prove check {id}` grades it on your machine."

/-- Print one link with the caveat, or say why there is none. -/
def printLive (what code : String) : IO Bool := do
  if code.length > Live.maxCode then
    IO.eprintln s!"usage: {what} is {code.length} characters, over the {Live.maxCode} a link can carry; give one declaration (`<file>:<decl>`)"
    return false
  IO.println s!"{what}\n{Live.link code}"
  return true

/-- `./prove live <file>[:decl] | <ID>`. -/
def cmdLive (c : Ctx) (args : List String) : IO UInt32 := do
  let [arg] := args | throw <| IO.userError "usage: ./prove live <file>[:decl] | <ID>"
  -- an item ID: each of its learner files, as it is now
  if let some (.item id) := Target.parse arg then
    match ← resolveItem c.layout id with
    | .error e => throw <| IO.userError (if e.startsWith "usage:" then e else s!"usage: {e}")
    | .ok f =>
      let mut ok := true
      for p in f.leanFiles do
        ok := (← printLive (relOf c p) (browserHeader (toString f.id) ++ "\n" ++ (← IO.FS.readFile p))) && ok
      IO.println Live.caveat
      return if ok then exitPass else exitSetup
  let parts := arg.splitOn ":"
  let (file, decl) := match parts with
    | [f, d] => if d.isEmpty || d.all Char.isDigit then (arg, none) else (f, some d)
    | _ => (arg, none)
  let p ← absPath file
  unless ← p.pathExists do throw <| IO.userError s!"usage: {file} does not exist"
  let some code := Live.liveSource (← IO.FS.readFile p) decl
    | throw <| IO.userError s!"usage: no declaration `{decl.getD ""}` in {file}"
  let ok ← printLive (s!"{relOf c p}{(decl.map (s!":{·}")).getD ""}") code
  IO.println Live.caveat
  return if ok then exitPass else exitSetup

/-- The browser versions of every Warm-up and Core exercise of a lesson on a path (Essentials and
the core tracks, open-07-live-core-items) in the core package: `(ID, entry)`, and the problems (a
starter too long for a link). -/
def browserVersions (c : Ctx) (k : Course) : IO (Array (String × Json) × Array String) := do
  let essentials := #["essentials", "software", "math"].foldl (fun acc n =>
    acc ++ (((k.expand n).toOption.map (·.flatten)).getD #[])) #[]
  let mut out := #[]
  let mut ps := #[]
  -- a starter too long for a link loads the raw file from the course repository instead
  -- (open-22-02-requests §3, open-22-03-requests §1)
  let siteJson := (← c.dataRoot) / "site" / "site.json"
  let repoRaw : Option String ← if ← siteJson.pathExists then
      pure ((← readJson siteJson).getObjValAs? String "repo_raw").toOption
    else pure none
  for pkg in [Package.core] do
    for n in ← listDir (c.layout.chaptersDir pkg) do
      for j in ← jobsUnder c (c.layout.chaptersDir pkg / n) do
        let .item f := j | continue
        let .exercise .. := f.id.kind | continue
        let some l := f.id.lessonId? | continue
        unless essentials.contains l do continue
        for p in f.leanFiles do
          let text ← IO.FS.readFile p
          let tiers : Array String := match Gap.scan text with
            | .ok s => (s.regions.map fun (r : Gap.GapRegion) => r.tier).filter (["warm-up", "core"].contains ·)
            | .error _ => #[]
          let some (tier : String) := tiers[0]? | continue
          let code := browserHeader (toString f.id) ++ "\n" ++ Text.normalizeNewlines text
          if code.length > Live.maxCode then
            match repoRaw with
            | some raw =>
              out := out.push (toString f.id, Json.mkObj [("file", relOf c p), ("lesson", l), ("tier", toJson tier),
                ("chars", code.length), ("url", Live.urlLink (raw ++ relOf c p))])
            | none =>
              IO.println s!"note: {relOf c p}: no browser version ({code.length} characters, over the {Live.maxCode} a link carries, and site.json has no repo_raw)"
            continue
          out := out.push (toString f.id, Json.mkObj [("file", relOf c p), ("lesson", l), ("tier", toJson tier),
            ("chars", code.length), ("url", Live.link code)])
  return (out, ps)

end Prove
