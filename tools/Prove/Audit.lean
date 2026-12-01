-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lake.Toml
import Common
import Prove.Ctx
import Prove.Verdict
/-!
# Prove.Audit
Audit verdict files (AUTHORING §5.1 kind 8, §7.2 `VERDICTS.toml`): for each pull-request fixture,
the learner writes a verdict (`accept` or `reject`) and the `./prove` command whose output is the
evidence; both are compared with the protected `solutions/<item>/VERDICTS.toml`.

Learner file (`<item>/VERDICTS.toml`, shipped with empty values):

```toml
[pr1]
verdict  = ""          # accept | reject
evidence = ""          # for example "./prove axioms chapters/…/audit/pr1/Sort.lean"
```

Protected file: the same tables with `verdict`, `evidence` (the accepted subcommands, such as
`["axioms"]`), optional `target` (a path the evidence command must name, such as `audit/pr1`) and
optional `lesson` (remediation). A file with every verdict empty is in its starter state; once one
is filled, every table must be. A wrong verdict or evidence names the fixture and its lesson, never
the right answer.

Answer files (`<item>/ANSWERS.toml`, open-04-gate-skill-checks §6; the "name the step" and
"predict the goal" items of 04, 07 and 10): one table per question with `answer = ""`; the
protected file gives `answer` (a string or a list of accepted strings) and optional `lesson`.
Answers are compared after trimming and collapsing spaces; case counts. Owner: engine owner.
-/

namespace Prove
open Common System Lean
open Lake.Toml (Value Table loadToml)

def auditFile : String := "VERDICTS.toml"

structure AuditAnswer where
  id : String
  verdict : String
  evidence : Array String
  target : Option String
  lesson : Option String
  deriving Repr, Inhabited

private def strOf? : Value → Option String
  | .string _ s => some s
  | _ => none

private def strsOf? : Value → Option (Array String)
  | .array _ xs => xs.mapM strOf?
  | .string _ s => some #[s]
  | _ => none

/-- A learner's TOML file as text: `.error` (a learner finding, not a setup problem) when it is not
UTF-8; a leading byte-order mark, which some editors add and the TOML reader refuses, is dropped
(regression red team 2). -/
def readLearnerToml (p : FilePath) (rel : String) : IO (Except String String) := do
  match String.fromUTF8? (← IO.FS.readBinFile p) with
  | some t => return .ok (if t.startsWith "\uFEFF" then (t.drop 1).toString else t)
  | none => return .error s!"{rel} is not saved as UTF-8 (it has a byte that is not UTF-8, often from Latin-1 or Windows-1252); save it as UTF-8 in your editor and check again"

/-- Parse a verdicts file: `(table, its string fields)` in file order. -/
def parseVerdictTables (text name : String) : IO (Except String (Array (String × Table))) := do
  let ictx := Lean.Parser.mkInputContext text name
  match ← (loadToml ictx).toBaseIO with
  | .error log =>
    let msgs ← log.toList.mapM (·.toString)
    return .error (Text.trim ("\n".intercalate msgs))
  | .ok t =>
    let mut out := #[]
    for (k, v) in t.items do
      match v with
      | .table' _ tt => out := out.push (k.toString, tt)
      | _ => return .error s!"`{k}` must be a table (`[{k}]`) holding `verdict` and `evidence`"
    return .ok out

/-- The command words after the `./prove` prefix and the global flags, or `none` when `cmd` is not
a `./prove` command. -/
def proveWords (cmd : String) : Option (List String) := do
  let t := Text.trim cmd
  let t := (Text.dropPrefix? t "$ ").getD t
  let ws := (t.splitOn " ").filter (· != "")
  let rest ← match ws with
    | "./prove" :: r | "prove" :: r | ".\\prove" :: r | "prove.cmd" :: r | "./prove.ps1" :: r => some r
    | "lake" :: "exe" :: "prove" :: r => some r
    | _ => none
  let rec skip : List String → List String
    | "--root" :: _ :: r => skip r
    | "--no-color" :: r => skip r
    | r => r
  return skip rest

#guard proveWords "./prove axioms audit/pr1/Sort.lean" == some ["axioms", "audit/pr1/Sort.lean"]
#guard proveWords "$ lake exe prove --no-color check 12-gate" == some ["check", "12-gate"]
#guard proveWords "lean audit/pr1/Sort.lean" == none

/-- Does path argument `x` name folder or file `t`: `t` as a whole path segment run, so that
`audit/pr1` is not named by `audit/pr10/A.lean` (regression red team 2)? -/
def namesPath (x t : String) : Bool :=
  let x := x.replace "\\" "/"
  x == t || x.startsWith (t ++ "/") || (x.splitOn ("/" ++ t ++ "/")).length > 1 || x.endsWith ("/" ++ t)

#guard namesPath "chapters/12/gate/audit/pr1/Sort.lean" "audit/pr1" && namesPath "audit/pr1" "audit/pr1"
#guard !namesPath "chapters/12/gate/audit/pr10/Sort.lean" "audit/pr1" && !namesPath "xaudit/pr1/A.lean" "audit/pr1"

/-- Does a learner's evidence command fit an answer? Its subcommand is one of the accepted ones
(`dev facts` counts as `dev`), and it names the target path when the answer has one. -/
def evidenceFits (cmd : String) (a : AuditAnswer) : Bool :=
  match proveWords cmd with
  | some (sub :: args) =>
    a.evidence.any (fun e => e == sub || e == s!"{sub} {args.headD ""}") &&
      (a.target.map fun t => args.any (namesPath · t)).getD true
  | _ => false

#guard evidenceFits "./prove axioms chapters/12/gate/audit/pr1/Sort.lean"
  { id := "pr1", verdict := "reject", evidence := #["axioms"], target := some "audit/pr1", lesson := none }
#guard !evidenceFits "./prove check chapters/12/gate/audit/pr1/Sort.lean"
  { id := "pr1", verdict := "reject", evidence := #["axioms"], target := some "audit/pr1", lesson := none }
#guard !evidenceFits "./prove axioms chapters/12/gate/audit/pr2/Sort.lean"
  { id := "pr1", verdict := "reject", evidence := #["axioms"], target := some "audit/pr1", lesson := none }

/-- Grade a learner's `VERDICTS.toml` against the protected one. -/
def gradeAudit (c : Ctx) (f : ItemFiles) (lesson : Option String) (learnerPath solutionPath : FilePath)
    (rel : String) : IO ItemResult := do
  let base : ItemResult := { id := toString f.id, file := rel, lesson, starter := false,
                             target := .pass, observed := {}, met := false, findings := #[], log := "" }
  let fail := fun (fs : Array Finding) =>
    { base with findings := fs, observed := { failedChecks := fs.map fun x => s!"{x.check.slug}: {x.message}" } }
  let protected_ ← match ← parseVerdictTables (← IO.FS.readFile solutionPath) ((relativeTo? c.layout.root solutionPath).getD solutionPath.toString) with
    | .ok t => pure t
    | .error e => throw <| IO.userError s!"course problem: {e}"
  let answers : Array AuditAnswer := protected_.map fun (id, t) =>
    { id, verdict := ((t.find? `verdict).bind strOf?).getD "",
      evidence := ((t.find? `evidence).bind strsOf?).getD #[],
      target := (t.find? `target).bind strOf?, lesson := (t.find? `lesson).bind strOf? }
  unless ← learnerPath.pathExists do
    return fail #[Finding.mk' .overlay .fail s!"{auditFile} is missing from {f.relDir}; restore it from the course (for example `git checkout -- {f.relDir}/{auditFile}`)"]
  let text ← match ← readLearnerToml learnerPath rel with
    | .ok t => pure t
    | .error e => return fail #[Finding.mk' .overlay .fail e]
  let mine ← match ← parseVerdictTables text rel with
    | .ok t => pure t
    | .error e => return fail #[Finding.mk' .syntaxLints .fail s!"{auditFile} does not parse as TOML: {e}"]
  let ids := answers.map (·.id)
  let mineIds := mine.map (·.1)
  unless ids == mineIds do
    return fail #[Finding.mk' .overlay .fail s!"the tables of {auditFile} changed (expected {ids.toList}, found {mineIds.toList}); keep one table per pull request, as shipped"]
  let field := fun (t : Table) (k : String) => ((t.find? (Name.mkSimple k)).bind strOf?).getD ""
  let filled := mine.filter fun (_, t) => !(Text.trim (field t "verdict")).isEmpty
  if filled.isEmpty then
    let names := ", ".intercalate ids.toList
    return { base with starter := true, met := true, decls := ids,
                       note := some s!"starter state: no verdict yet; write `accept` or `reject` and the evidence command for {names}" }
  let mut fs := #[]
  for (a, (_, t)) in answers.zip mine do
    let v := (Text.trim (field t "verdict")).toLower
    let ev := field t "evidence"
    for (k, _) in t.items do
      unless ["verdict", "evidence"].contains k.toString do
        fs := fs.push (Finding.mk' .syntaxLints .fail s!"`{a.id}.{k}` is not a field of a verdict; keep `verdict` and `evidence` only")
    if v.isEmpty then
      fs := fs.push (Finding.mk' .markers .fail s!"`{a.id}` has no verdict yet; write `accept` or `reject`")
      continue
    unless ["accept", "reject"].contains v do
      fs := fs.push (Finding.mk' .syntaxLints .fail s!"`{a.id}`: the verdict is `{v}`; write `accept` or `reject`")
      continue
    if v != a.verdict then
      fs := fs.push (Finding.mk' .hiddenChecks .fail
        s!"`{a.id}`: this verdict does not match the evidence; run the commands again and read what they say about this pull request" (lesson := a.lesson))
    else if (Text.trim ev).isEmpty then
      fs := fs.push (Finding.mk' .hiddenChecks .fail s!"`{a.id}`: the verdict needs its evidence, the `./prove` command whose output shows it")
    else if !evidenceFits ev a then
      let why := if (proveWords ev).isNone then "it is not a `./prove` command"
        else "its output does not show what decides this verdict, or it does not name this pull request's files"
      fs := fs.push (Finding.mk' .hiddenChecks .fail s!"`{a.id}`: `{Text.trim ev}` is not the evidence: {why}" (lesson := a.lesson))
  if fs.isEmpty then
    return { base with met := true, decls := ids,
                       note := some s!"goal met: every verdict matches the protected verdicts, each with its evidence command ({ids.size} pull requests)" }
  return { fail fs with decls := ids }

def answersFile : String := "ANSWERS.toml"

/-- An answer as compared: trimmed, inner whitespace collapsed. Case is kept: `p` and `P` are
different names in a goal (regression red team). -/
def normAnswer (s : String) : String :=
  " ".intercalate ((s.split Char.isWhitespace).toList.map (·.toString) |>.filter (!·.isEmpty))

#guard normAnswer "  s3 \n" == "s3"
#guard normAnswer "P" != normAnswer "p"
#guard normAnswer "a  ∧\tb" == "a ∧ b"

/-- Grade a learner's `ANSWERS.toml` against the protected one. -/
def gradeAnswers (c : Ctx) (f : ItemFiles) (lesson : Option String) (learnerPath solutionPath : FilePath)
    (rel : String) : IO ItemResult := do
  let base : ItemResult := { id := toString f.id, file := rel, lesson, starter := false,
                             target := .pass, observed := {}, met := false, findings := #[], log := "" }
  let fail := fun (fs : Array Finding) =>
    { base with findings := fs, observed := { failedChecks := fs.map fun x => s!"{x.check.slug}: {x.message}" } }
  let protected_ ← match ← parseVerdictTables (← IO.FS.readFile solutionPath) ((relativeTo? c.layout.root solutionPath).getD solutionPath.toString) with
    | .ok t => pure t
    | .error e => throw <| IO.userError s!"course problem: {e}"
  unless ← learnerPath.pathExists do
    return fail #[Finding.mk' .overlay .fail s!"{answersFile} is missing from {f.relDir}; restore it from the course (for example `git checkout -- {f.relDir}/{answersFile}`)"]
  let text ← match ← readLearnerToml learnerPath rel with
    | .ok t => pure t
    | .error e => return fail #[Finding.mk' .overlay .fail e]
  let mine ← match ← parseVerdictTables text rel with
    | .ok t => pure t
    | .error e => return fail #[Finding.mk' .syntaxLints .fail s!"{answersFile} does not parse as TOML: {e}"]
  let ids := protected_.map (·.1)
  unless ids == mine.map (·.1) do
    return fail #[Finding.mk' .overlay .fail s!"the tables of {answersFile} changed (expected {ids.toList}, found {(mine.map (·.1)).toList}); keep one table per question, as shipped"]
  let answerOf := fun (t : Table) => ((t.find? `answer).bind strOf?).getD ""
  if mine.all fun (_, t) => (normAnswer (answerOf t)).isEmpty then
    return { base with starter := true, met := true, decls := ids,
                       note := some s!"starter state: no answer yet; write one for {", ".intercalate ids.toList}" }
  let mut fs := #[]
  for ((id, pt), (_, t)) in protected_.zip mine do
    for (k, _) in t.items do
      unless k.toString == "answer" do
        fs := fs.push (Finding.mk' .syntaxLints .fail s!"`{id}.{k}` is not a field of an answer; keep `answer` only")
    let a := normAnswer (answerOf t)
    let accepted := (((pt.find? `answer).bind strsOf?).getD #[]).map normAnswer
    let lesson := (pt.find? `lesson).bind strOf?
    if a.isEmpty then fs := fs.push (Finding.mk' .markers .fail s!"`{id}` has no answer yet")
    else unless accepted.contains a do
      fs := fs.push (Finding.mk' .hiddenChecks .fail s!"`{id}`: `{Text.trim (answerOf t)}` is not the answer; look at the proof state again" (lesson := lesson))
  if fs.isEmpty then
    return { base with met := true, decls := ids,
                       note := some s!"goal met: every answer matches the protected answers ({ids.size} question{if ids.size == 1 then "" else "s"})" }
  return { fail fs with decls := ids }

end Prove
