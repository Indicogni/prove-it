-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Course
import Prove.Output
/-!
# Prove.Cmd.Hint
Learner records (AUTHORING §5.7, §7.7, §8.2): `hint` prints a level from the chapter's HINTS.md
(heading `### <ID> hint <n>`) and records the level in `.prove-out/progress.json`; `notes` writes a
missing NOTES.md from the chapter's lessons and refuses to overwrite one; `progress` prints one JSON
line `{v:1, toolchain, path, results:[{id, verdict, at, hint}]}` to paste into /progress/.
Owner: CLI builder.
-/

namespace Prove
open Common System Lean

/-- The body under a markdown heading, up to the next heading. -/
def sectionUnder (text heading : String) : Option String := do
  let ls := Text.splitLines text
  let i ← ls.findIdx? (Text.trim · == heading)
  let rest := (ls.extract (i + 1) ls.size).toList.takeWhile fun l => !(Text.trimLeft l).startsWith "#"
  return Text.trim ("\n".intercalate rest)

#guard sectionUnder "### a hint 1\nx\ny\n### a hint 2\nz" "### a hint 1" == some "x\ny"

/-- `./prove hint <ID> [1|2|3|4]`; without a level, the next one. -/
def cmdHint (c : Ctx) (args : List String) : IO UInt32 := do
  let some id := args.head? >>= ItemId.parse? | throw <| IO.userError "usage: ./prove hint <ID> [1|2|3|4]"
  let sid := toString id
  let recorded := ((← loadProgress c).find? (·.id == sid)).map (·.hint) |>.getD 0
  let level := (args[1]? >>= String.toNat?).getD (min 4 (recorded + 1))
  unless 1 ≤ level && level ≤ 4 do throw <| IO.userError "usage: a hint level is 1, 2, 3 or 4"
  -- a capstone's or drill's hints sit in its set folder, a rep's in its `drills/reps` folder; a
  -- checkpoint has none on purpose
  let dir ← match id.kind with
    | .part scope path => do
      let some (_, d, _) ← setDir? c.layout scope path | throw <| IO.userError s!"usage: no folder for {sid}"
      pure d
    | _ => do
      let some (_, d) ← findChapterDir c.layout id.chapter | throw <| IO.userError s!"usage: no chapter folder for {sid}"
      pure d
  let hints := dir / "HINTS.md"
  unless ← hints.pathExists do
    if let .part scope _ := id.kind then
      -- a mastery drill has no hints on purpose either, but it is not a checkpoint (open-drills-engine-requests §4)
      let what := if scope.startsWith "CP" then "a checkpoint" else if scope == "capstone" then "a capstone" else "a mastery drill"
      throw <| IO.userError s!"usage: {sid} is part of {what}, which has no hints on purpose (its README says why); the answer keys under solutions/ name the lesson to reread once you have finished"
    throw <| IO.userError s!"course problem: {relativeTo? c.layout.root hints |>.getD ""} is missing"
  let some body := sectionUnder (← IO.FS.readFile hints) s!"### {sid} hint {level}"
    | throw <| IO.userError s!"course problem: no `### {sid} hint {level}` in HINTS.md"
  IO.println s!"{sid} hint {level} of 4\n{body}"
  recordProgress c sid none level
  if level ≥ 3 then IO.println "Opening hint 3 or 4 marks this item \"passed with help\"."
  unless id.isPart do IO.println s!"page: {shortUrl sid}"
  return exitPass

/-- `./prove notes NN`: write a missing NOTES.md (§7.7). -/
def cmdNotes (c : Ctx) (args : List String) : IO UInt32 := do
  -- `--help` or any other extra word writes nothing (open-02-requests §10)
  let [a] := args | throw <| IO.userError "usage: ./prove notes NN"
  let some (.chapter nn) := Target.parse a | throw <| IO.userError "usage: ./prove notes NN"
  let some (_, dir) ← findChapterDir c.layout nn | throw <| IO.userError s!"usage: no chapter folder for {pad2 nn}"
  let out := dir / "NOTES.md"
  if ← out.pathExists then
    IO.println s!"{relativeTo? c.layout.root out |>.getD ""} exists; it holds your answers, so it was not overwritten."
    return exitPass
  let k ← loadCourse c
  let ls := k.lessons.filter fun l => l.id.startsWith (pad2 nn ++ "-") && !l.experimental
  -- each lesson's prompt set follows its `explain` front matter (AUTHORING §3.1): lessons that
  -- prove nothing (`explain: program`) get the program prompts (open-00-requests §14)
  let mut sections := #[]
  for l in ls do
    let lf := c.layout.root / l.file
    let explain ← if ← lf.pathExists then
        pure ((FrontMatter.parse (← IO.FS.readFile lf)).toOption.bind (·.str? "explain") |>.getD "proof")
      else pure "proof"
    let prompts := if explain == "program" then
        ["What this code computes, in my own words:", "On which inputs it might surprise me:",
         "What a test of it can and cannot tell me:"]
      else ["What I proved, and why the statement says what I meant:",
            "Which hypothesis or definition, if changed, breaks it:", "What this proof does not establish:"]
    let body := String.join ((prompts ++ ["(Optional) Where the same shape appears in my work or coursework:"]).map
      fun p => s!"**{p}**\n\n")
    sections := sections.push s!"## {l.id} · {l.title}\n{(body.dropSuffix "\n").toString}"
  -- a section for each review, AI item and the gate's paper proof too (open-10-engine §5.8)
  let extra := ((← listDir dir).filter (· == "review")).map (fun _ => s!"{pad2 nn}-review · The review") ++
    ((← listDir (dir / "ai")).filterMap fun n => ((n.splitOn "-").head?.bind String.toNat?).map fun k => s!"{pad2 nn}-ai{k} · AI item {k}") ++
    (if ← (dir / "gate" / "PAPER.md").pathExists then #[s!"{pad2 nn}-gate · The paper proof"] else #[])
  for t in extra do
    sections := sections.push s!"## {t}\n**What I checked, and with which command:**\n\n**What I would tell the author:**\n"
  IO.FS.writeFile out ("<!-- Your notes for chapter " ++ pad2 nn ++ ". Written once by ./prove notes; yours from now on. -->\n\n" ++ "\n".intercalate sections.toList)
  IO.println s!"wrote {relativeTo? c.layout.root out |>.getD ""} ({ls.size} lessons)"
  return exitPass

/-- `./prove progress`: one JSON line for /progress/. -/
def cmdProgress (c : Ctx) (_args : List String) : IO UInt32 := do
  let (path, _) ← loadPathChoice c
  let rs ← loadProgress c
  IO.println (Json.mkObj [("v", 1), ("toolchain", Lean.githash), ("path", path),
    ("results", Json.arr (rs.map (·.toJson)))]).compress
  return exitPass

end Prove
