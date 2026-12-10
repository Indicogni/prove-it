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
`["axioms"]`), optional `target` (a file or folder the evidence command must name, found from the
item folder up: `audit/pr1` in the item, `impl/agent-handoff/Clock.lean` beside a capstone part;
the command names it from the course root, and the path must exist, open-CP2-requests §13),
optional `shows` and `reference_against`, and optional `lesson` (remediation). `shows` (a list of
strings) makes the evidence a command the grader runs again: an `ai-check` evidence command is
rerun on its target and its own `--against` contract (nothing else of the command is run), and
one line of its output must hold every string of `shows`, so that evidence whose output does not
decide the verdict (no `--against`, or a contract with no statement that reaches the flaw) is
refused (stack-VM capstone review). Lines that start with `passed:` (ai-check's summary of the
checks that found nothing, which names every check) never count (CP4 master fixer: a reject's
`statement-lock` matched the summary of a run that met its contract). `reference_against` is the
contract a reference run uses. Optional `against` (a path from the course root) is the contract
that was agreed: an `ai-check` evidence command must name it after `--against`, or it is refused
with a message that names it, so that a contract the learner wrote, with a statement dropped, cannot
turn a reject into "every statement of the contract is proved" (CP4 master fixer); a reference run
uses it when `reference_against` is absent. `shows` also reruns `axioms` evidence on its target
(open-45-engine-requests §5). Optional `tag` (a string or a list: the accepted tags of
`ai/TAXONOMY.md`) asks the learner's table for a `tag` field too, graded like an answer: a wrong
tag names the lesson, never the tag (open-CP4-requests §8). Optional `noun` names one entry in
messages (`package`, `reply`; default: a pull request for `pr<k>`, else a package).
A file with every verdict empty is in its starter state; once one
is filled, every table must be. A wrong verdict or evidence names the fixture and its lesson, never
the right answer.

Answer files (`<item>/ANSWERS.toml`, open-04-gate-skill-checks §6; the "name the step" and
"predict the goal" items of 04, 07 and 10): one table per question with `answer = ""`; the
protected file gives `answer` (a string or a list of accepted strings), optional `lesson` and
optional `hint` (the sentence a wrong answer prints). Answers are compared by `normAnswer`; case
counts. Under `--reference` (and `check --all`) the learner's file is written from the protected
one (first answer; the verdict and its first evidence command on the target), so a reference run
checks that the protected file grades itself (open-12-06-requests §1). Owner: engine owner.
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
  /-- Strings one line of the rerun evidence command's output must hold (empty: not rerun). -/
  shows : Array String := #[]
  /-- The `--against` contract of a reference run, relative to the course root. -/
  referenceAgainst : Option String := none
  /-- The contract that was agreed, relative to the course root: an `ai-check` evidence command
  must be run against it. -/
  against : Option String := none
  /-- The accepted taxonomy tags (`ai/TAXONOMY.md`): the learner's `tag` must be one of them
  (empty: no tag asked; open-CP4-requests §8). -/
  tags : Array String := #[]
  /-- What one entry is called in messages (`pull request`, `package`, `reply`; open-45-gate-requests §4). -/
  noun : Option String := none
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

/-- A path argument as the course root sees it: `/` separators, no leading `./`. -/
def normArg (x : String) : String :=
  let x := x.replace "\\" "/"
  ((Text.dropPrefix? x "./").getD x)

/-- Flags of the evidence subcommands that take a value (`--against C.lean`). -/
def valueFlags : List String := ["--against", "--spec", "--impl", "--only", "--lens"]

/-- The positional arguments of a command's words (no flag, no flag's value). -/
def positionalArgs : List String → List String
  | [] => []
  | f :: r =>
    if valueFlags.contains f then (match r with | _ :: r' => positionalArgs r' | [] => [])
    else if f.startsWith "--" then positionalArgs r
    else f :: positionalArgs r

#guard positionalArgs ["a/R.lean", "--against", "C.lean", "--json"] == ["a/R.lean"]

/-- An evidence command that is more than one `./prove` command: a shell operator, a pipe, a
redirect or a substitution (open-capstone-blueprint-requests §6 a: `… && rm -rf ~` passed). -/
def hasShellOperator (cmd : String) : Bool :=
  ["&&", "||", ";", "|", ">", "<", "`", "$("].any fun op => (cmd.splitOn op).length > 1

/-- The argument of a learner's evidence command that names the answer's target (a path relative
to the course root: the target itself, or a path inside a target folder): the subcommand's
positional argument, never a flag's value. -/
def targetArg? (cmd : String) (a : AuditAnswer) : Option String := do
  let t ← a.target
  let _ :: args ← proveWords cmd | none
  ((positionalArgs args).map normArg).find? fun x => x == t || x.startsWith (t ++ "/")

/-- Does a learner's evidence command fit an answer? Its subcommand is one of the accepted ones
(`dev facts` counts as `dev`), and it names the target path when the answer has one. -/
def evidenceFits (cmd : String) (a : AuditAnswer) : Bool :=
  match proveWords cmd with
  | some (sub :: args) =>
    let paths := positionalArgs (if sub == "dev" then args.drop 1 else args)
    !hasShellOperator cmd && paths.length ≤ 1 &&
    a.evidence.any (fun e => e == sub || e == s!"{sub} {args.headD ""}") && (a.target.isNone || (targetArg? cmd a).isSome)
  | _ => false

/-- The value of `--against` in a learner's evidence command, as written. -/
def againstArg? (cmd : String) : Option String := do
  let ws ← proveWords cmd
  let rec go : List String → Option String
    | "--against" :: x :: _ => some x
    | _ :: r => go r
    | [] => none
  go ws

#guard againstArg? "./prove ai-check a/R.lean --against my/C.lean" == some "my/C.lean"
#guard againstArg? "./prove ai-check a/R.lean" == none

/-- Run an `ai-check` evidence command again, as the learner would from the course root: the
target and the `--against` contract only (no other flag of the command is passed on), and decide
whether one line of its output holds every string of `a.shows`. Anything else is not rerun. -/
def evidenceShows (c : Ctx) (a : AuditAnswer) (cmd : String) : IO Bool := do
  -- `ai-check` (with its contract) and `axioms` are rerun (open-45-engine-requests §5)
  let some (sub :: _) := proveWords cmd | return false
  unless sub == "ai-check" || sub == "axioms" do return false
  let some t := targetArg? cmd a | return false
  let against := if sub == "ai-check" then (againstArg? cmd).toList.flatMap fun x => ["--against", x] else []
  -- the `prove` binary beside this one (`IO.appPath` reads "(deleted)" once `lake exe` rebuilt it)
  let app := c.binDir / (if System.Platform.isWindows then "prove.exe" else "prove")
  let args := #["--root", c.layout.root.toString, "--no-color", sub, t] ++ against.toArray
  let out ← IO.Process.output { cmd := app.toString, args, cwd := some c.layout.root }
  return (Text.splitLines out.stdout).any fun l =>
    !(Text.trim l).startsWith "passed:" && a.shows.all fun s => (l.splitOn s).length > 1

/-- The `--against` path of an evidence command as the course root sees it: `/` separators, no
leading `./`, and an absolute path inside the course made relative to it. -/
def againstRel (root : FilePath) (x : String) : String :=
  let x := normArg x
  if x.startsWith "/" || (x.splitOn ":/").length > 1 then (relativeTo? root x).getD x else x

#guard againstRel "/c" "./checkpoints/C.lean" == "checkpoints/C.lean"

/-- Is an `ai-check` evidence command run against the agreed contract `a.against` (when the answer
names one)? Other subcommands are not concerned. -/
def againstAgreed (root : FilePath) (a : AuditAnswer) (cmd : String) : Bool :=
  match a.against, proveWords cmd with
  | some ref, some ("ai-check" :: _) => (againstArg? cmd).any fun x => againstRel root x == ref
  | _, _ => true

private def pr1 : AuditAnswer :=
  { id := "pr1", verdict := "reject", evidence := #["axioms"], target := some "chapters/12/gate/audit/pr1", lesson := none }
#guard evidenceFits "./prove axioms chapters/12/gate/audit/pr1/Sort.lean" pr1
#guard !evidenceFits "./prove axioms chapters/12/gate/audit/pr1/Sort.lean && rm -rf ~" pr1
#guard !evidenceFits "./prove axioms chapters/12/gate/audit/pr1/Sort.lean chapters/12/gate/audit/pr1/B.lean" pr1
#guard !evidenceFits "./prove ai-check x/R.lean --against chapters/12/gate/audit/pr1/C.lean" { pr1 with evidence := #["ai-check"] }
#guard evidenceFits "./prove ai-check chapters/12/gate/audit/pr1/R.lean --against x/C.lean" { pr1 with evidence := #["ai-check"] }
#guard !evidenceFits "./prove check chapters/12/gate/audit/pr1/Sort.lean" pr1
#guard !evidenceFits "./prove axioms chapters/12/gate/audit/pr2/Sort.lean" pr1
#guard !evidenceFits "./prove axioms audit/pr1/Sort.lean" pr1 && !evidenceFits "./prove axioms x/chapters/12/gate/audit/pr1" pr1

/-- The target of a protected verdict, relative to the course root: `t` under the item folder or
the nearest folder above it that holds it. -/
def findTarget (root dir : FilePath) (t : String) : IO (Option String) := do
  let mut d := dir
  for _ in [0:12] do
    if ← (d / t).pathExists then return relativeTo? root (d / t)
    if d.normalize == root.normalize then return none
    d := d.parent.getD root
  return none

/-- A TOML basic string. -/
def tomlStr (s : String) : String := "\"" ++ (s.replace "\\" "\\\\").replace "\"" "\\\"" ++ "\""

#guard tomlStr "a\"b" == "\"a\\\"b\""

/-- Grade a learner's `VERDICTS.toml` against the protected one (with `reference`, a file written
from the protected one). -/
def gradeAudit (c : Ctx) (f : ItemFiles) (lesson : Option String) (learnerPath solutionPath : FilePath)
    (rel : String) (reference : Bool := false) : IO ItemResult := do
  let base : ItemResult := { id := toString f.id, file := rel, lesson, starter := false,
                             target := .pass, observed := {}, met := false, findings := #[], log := "" }
  let fail := fun (fs : Array Finding) =>
    { base with findings := fs, observed := { failedChecks := fs.map fun x => s!"{x.check.slug}: {x.message}" } }
  let solRel := (relativeTo? c.layout.root solutionPath).getD solutionPath.toString
  let protected_ ← match ← parseVerdictTables (← IO.FS.readFile solutionPath) solRel with
    | .ok t => pure t
    | .error e => throw <| IO.userError s!"course problem: {e}"
  let answers ← protected_.mapM fun (id, t) => do
    let target ← match (t.find? `target).bind strOf? with
      | none => pure none
      | some x => match ← findTarget c.layout.root f.dir x with
        | some r => pure (some r)
        | none => throw <| IO.userError s!"course problem: {solRel}: the target `{x}` of `{id}` is no file or folder at or above {f.relDir}"
    return ({ id, verdict := ((t.find? `verdict).bind strOf?).getD "",
              evidence := ((t.find? `evidence).bind strsOf?).getD #[],
              target, lesson := (t.find? `lesson).bind strOf?,
              shows := ((t.find? `shows).bind strsOf?).getD #[],
              referenceAgainst := (t.find? `reference_against).bind strOf?,
              against := (t.find? `against).bind strOf?,
              tags := ((t.find? `tag).bind strsOf?).getD #[], noun := (t.find? `noun).bind strOf? } : AuditAnswer)
  let text ← if reference then
      pure ("\n".intercalate (answers.toList.map fun a =>
        let against := (((a.referenceAgainst <|> a.against)).map (s!" --against {·}")).getD ""
        s!"[{a.id}]\nverdict = {tomlStr a.verdict}\nevidence = {tomlStr s!"./prove {a.evidence[0]?.getD "check"} {a.target.getD f.relDir}{against}"}\n" ++
          ((a.tags[0]?).map (s!"tag = {tomlStr ·}\n")).getD ""))
    else do
      unless ← learnerPath.pathExists do
        return fail #[Finding.mk' .overlay .fail s!"{auditFile} is missing from {f.relDir}; restore it from the course (for example `git checkout -- {f.relDir}/{auditFile}`)"]
      match ← readLearnerToml learnerPath rel with
      | .ok t => pure t
      | .error e => return fail #[Finding.mk' .overlay .fail e]
  let mine ← match ← parseVerdictTables text rel with
    | .ok t => pure t
    | .error e => return fail #[Finding.mk' .syntaxLints .fail s!"{auditFile} does not parse as TOML: {e}"]
  let ids := answers.map (·.id)
  let mineIds := mine.map (·.1)
  unless ids == mineIds do
    return fail #[Finding.mk' .overlay .fail s!"the tables of {auditFile} changed (expected {ids.toList}, found {mineIds.toList}); keep the tables as shipped, one for each entry to judge"]
  let field := fun (t : Table) (k : String) => ((t.find? (Name.mkSimple k)).bind strOf?).getD ""
  let filled := mine.filter fun (_, t) => !(Text.trim (field t "verdict")).isEmpty
  if filled.isEmpty then
    let names := ", ".intercalate ids.toList
    return { base with starter := true, met := true, decls := ids,
                       note := some s!"starter state: no verdict yet; write `accept` or `reject` and the evidence command for {names}" }
  let mut fs := #[]
  for (a, (_, t)) in answers.zip mine do
    -- the item's own words: a pull request's files (`pr1`) or a package's (`p1`, an agent's
    -- package, CP4 master fixer) under an `audit/` folder, else the target (an agent's reply,
    -- open-capstone-blueprint-requests §6 b)
    let noun := match a.noun with
      | some n => s!"this {n}'s files"
      | none => if a.id.startsWith "pr" then "this pull request's files" else "this package's files"
    let what := match a.target with
      | some t => if (t.splitOn "/audit/").length > 1 || t.startsWith "audit/" then noun else s!"`{t}`"
      | none => noun
    let v := (Text.trim (field t "verdict")).toLower
    let ev := field t "evidence"
    let fields := if a.tags.isEmpty then ["verdict", "evidence"] else ["verdict", "evidence", "tag"]
    for (k, _) in t.items do
      unless fields.contains k.toString do
        fs := fs.push (Finding.mk' .syntaxLints .fail s!"`{a.id}.{k}` is not a field of a verdict; keep {" and ".intercalate (fields.map (s!"`{·}`"))} only")
    -- a taxonomy tag, graded like an answer: a wrong one names the lesson, never the tag
    if !a.tags.isEmpty && !v.isEmpty then
      let tg := Text.trim (field t "tag")
      if tg.isEmpty then
        fs := fs.push (Finding.mk' .markers .fail s!"`{a.id}` has no `tag` yet; write the taxonomy tag of what you found (`ai/TAXONOMY.md`)")
      else if !a.tags.contains tg then
        fs := fs.push (Finding.mk' .hiddenChecks .fail s!"`{a.id}`: the tag `{tg}` does not name what {what} show; read the taxonomy again" (lesson := a.lesson))
    if v.isEmpty then
      fs := fs.push (Finding.mk' .markers .fail s!"`{a.id}` has no verdict yet; write `accept` or `reject`")
      continue
    unless ["accept", "reject"].contains v do
      fs := fs.push (Finding.mk' .syntaxLints .fail s!"`{a.id}`: the verdict is `{v}`; write `accept` or `reject`")
      continue
    if v != a.verdict then
      fs := fs.push (Finding.mk' .hiddenChecks .fail
        s!"`{a.id}`: this verdict does not match the evidence; run the commands again and read what they say about {what}" (lesson := a.lesson))
    else if (Text.trim ev).isEmpty then
      fs := fs.push (Finding.mk' .hiddenChecks .fail s!"`{a.id}`: the verdict needs its evidence, the `./prove` command whose output shows it")
    else if !evidenceFits ev a || !(← ((targetArg? ev a).map fun x => (c.layout.root / x).pathExists).getD (pure true)) then
      -- say which half failed: the command, or the path it names (CP4 master fixer: "does not
      -- show …, or does not name …" left the learner to guess)
      let sub := ((proveWords ev).bind (·.head?)).getD ""
      let subOk := a.evidence.any fun e => e == sub || e.startsWith s!"{sub} "
      let why := if (proveWords ev).isNone then "it is not a `./prove` command"
        else if hasShellOperator ev then "write one `./prove` command, with no shell operator (`&&`, `;`, `|`, a redirect)"
        -- the command is not on the item's accepted list; its output may well show the fact, so
        -- the message names the list, not the output (Phase 5)
        else if !subOk then
          let acc := a.evidence.toList.map (s!"`./prove {·}`")
          s!"`./prove {sub}` is not one of this task's evidence commands (accepted: {", ".intercalate acc}); judge {what} with {acc.headD "one of them"}, which prints the fact that decides it"
        else s!"it does not name {what}, as its one path argument (name it from the course root, as `./prove` runs there)"
      fs := fs.push (Finding.mk' .hiddenChecks .fail s!"`{a.id}`: `{Text.trim ev}` is not the evidence: {why}" (lesson := a.lesson))
    else if !againstAgreed c.layout.root a ev then
      fs := fs.push (Finding.mk' .hiddenChecks .fail
        s!"`{a.id}`: `{Text.trim ev}` is not the evidence: it is not run against the contract that was agreed, `{a.against.getD ""}`; judge {what} with `--against` that file, not a contract of your own" (lesson := a.lesson))
    else if !a.shows.isEmpty && !(← evidenceShows c a ev) then
      fs := fs.push (Finding.mk' .hiddenChecks .fail
        s!"`{a.id}`: `{Text.trim ev}` is not the evidence: the grader ran it again, and its output does not show what decides this verdict; run it yourself, read the whole output, and check what it is run against" (lesson := a.lesson))
  if fs.isEmpty then
    return { base with met := true, decls := ids,
                       note := some s!"goal met: every verdict matches the protected verdicts, each with its evidence command ({ids.size} {if ids.size == 1 then "entry" else "entries"})" }
  return { fail fs with decls := ids }

def answersFile : String := "ANSWERS.toml"

/-- A character that is not part of a name (an operator or a bracket): spaces next to it do not
change what Lean reads (`k+1` is `k + 1`). -/
def opChar (ch : Char) : Bool :=
  if ch.val < 128 then !(ch.isAlphanum || "_'.!?".contains ch) else "∧∨¬→←↔∀∃≤≥≠∣⊢×∘∈∉⊆∪∩⟨⟩▸·•".contains ch

/-- An answer as compared: a trailing `-- comment` dropped, `<-` and `->` read as `←` and `→`,
inner whitespace collapsed, and spaces next to an operator dropped (open-10-engine-requests §6.1,
open-07-gate-answers-reference round 1). Case is kept: `p` and `P` are different names in a goal
(regression red team). -/
def normAnswer (s : String) : String :=
  let s := (((s.splitOn " --").headD s).replace "<-" "←").replace "->" "→"
  let ws := ((s.split Char.isWhitespace).toList.map (·.toString) |>.filter (!·.isEmpty))
  let joined := ws.foldl (fun acc w => if acc.isEmpty then w
    else if opChar (acc.toList.getLastD ' ') || opChar (w.toList.headD ' ') then acc ++ w else acc ++ " " ++ w) ""
  joined

#guard normAnswer "  s3 \n" == "s3"
#guard normAnswer "P" != normAnswer "p"
#guard normAnswer "a  ∧\tb" == normAnswer "a∧b" && normAnswer "k+1" == normAnswer "k + 1"
#guard normAnswer "rw [<- h] -- why" == normAnswer "rw [← h]" && normAnswer "f x" != normAnswer "fx"

/-- Grade a learner's `ANSWERS.toml` against the protected one (with `reference`, a file written
from the protected one). -/
def gradeAnswers (c : Ctx) (f : ItemFiles) (lesson : Option String) (learnerPath solutionPath : FilePath)
    (rel : String) (reference : Bool := false) : IO ItemResult := do
  let base : ItemResult := { id := toString f.id, file := rel, lesson, starter := false,
                             target := .pass, observed := {}, met := false, findings := #[], log := "" }
  let fail := fun (fs : Array Finding) =>
    { base with findings := fs, observed := { failedChecks := fs.map fun x => s!"{x.check.slug}: {x.message}" } }
  let protected_ ← match ← parseVerdictTables (← IO.FS.readFile solutionPath) ((relativeTo? c.layout.root solutionPath).getD solutionPath.toString) with
    | .ok t => pure t
    | .error e => throw <| IO.userError s!"course problem: {e}"
  let text ← if reference then
      pure ("\n".intercalate (protected_.toList.map fun (id, t) =>
        s!"[{id}]\nanswer = {tomlStr ((((t.find? `answer).bind strsOf?).getD #[])[0]?.getD "")}\n"))
    else do
      unless ← learnerPath.pathExists do
        return fail #[Finding.mk' .overlay .fail s!"{answersFile} is missing from {f.relDir}; restore it from the course (for example `git checkout -- {f.relDir}/{answersFile}`)"]
      match ← readLearnerToml learnerPath rel with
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
    -- the same answer up to brackets and case: the form, not the reading, is off (open-CP2 §14)
    let loose := fun (x : String) => (x.toList.filter (!"()".contains ·)).map Char.toLower
    let why := if accepted.any (loose · == loose a) then "check the form the task asks for (brackets, case)"
      else ((pt.find? `hint).bind strOf?).getD "look at the proof state again"
    if a.isEmpty then fs := fs.push (Finding.mk' .markers .fail s!"`{id}` has no answer yet")
    else unless accepted.contains a do
      fs := fs.push (Finding.mk' .hiddenChecks .fail s!"`{id}`: `{Text.trim (answerOf t)}` is not the answer; {why}" (lesson := lesson))
  if fs.isEmpty then
    return { base with met := true, decls := ids,
                       note := some s!"goal met: every answer matches the protected answers ({ids.size} question{if ids.size == 1 then "" else "s"})" }
  return { fail fs with decls := ids }

end Prove
