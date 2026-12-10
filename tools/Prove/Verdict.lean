-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Output
/-!
# Prove.Verdict
Turning one graded run into an `Observed` and a printed verdict (AUTHORING §7.8 "Grading rules",
§8.5, §8.6, §8.9). Owner: CLI builder.
-/

namespace Prove
open Common

/-- One item's (or one plain file's) result. -/
structure ItemResult where
  id : String
  /-- Repository-relative path of the learner file. -/
  file : String
  /-- The main declarations, for the header line (`theorem or_swap`). -/
  decls : Array String := #[]
  /-- The lesson whose policy applied, if any. -/
  lesson : Option String := none
  /-- GAP markers were left: the run was compared with `expect` ("starter state"). -/
  starter : Bool
  /-- AI items print a neutral starter line. -/
  ai : Bool := false
  target : Outcome
  observed : Observed
  met : Bool
  findings : Array Finding
  /-- Axiom closure over the graded theorems (for the pass line). -/
  axioms : Array String := #[]
  /-- Errors and warnings in the learner part. -/
  errors : Array WMessage := #[]
  /-- The error the "elaborated:" line shows (`Prove.primaryError`: a parse error first); the
  first error when `none`. -/
  primary : Option WMessage := none
  /-- Raw log, relative to the course root. -/
  log : String
  /-- Peak memory in kB of the clean grading process and of the graded worker (`./prove doctor`). -/
  peakKb : Nat × Nat := (0, 0)
  /-- The file was not elaborated to its end (crash, timeout, unreadable or missing file): why,
  printed in place of the "elaborated:" line. -/
  stopped : Option String := none
  /-- Some gaps are done and some still have their markers: the progress line printed in place of
  "starter state not as expected". -/
  progress : Option String := none
  /-- A file still in its starter state (no gap answered) of an item whose other file has left its
  starter state, so it counts as not met (§7.8): said as "not started yet", never as "not as
  expected" with the starter's own `sorry` lines (open-CP3S-requests §2). -/
  waiting : Bool := false
  /-- Print information messages too (`#print`, `#check`, `#eval` output): files of the learner's
  own `my-proofs/`, which have no editor-free way to show them otherwise. -/
  showInfo : Bool := false
  /-- Do not advertise the raw log: an item whose answer is a value, in its starter state (its log
  could show the value of a supplied `#eval`, open-00-requests §29). -/
  hideLog : Bool := false
  /-- A verdict line in place of the standard one (an audit verdicts file, `Prove.Audit`). -/
  note : Option String := none
  /-- The file or item grades no theorem: its pass line has no axioms clause (open-01-engine-messages §4). -/
  noTheorem : Bool := false
  deriving Repr, Inhabited

/-- The course kind of a message; `parse-error` messages are recognised by their kind rule. -/
def kindOf (kinds : LeanKinds) (m : WMessage) : String := kinds.classify m.tag m.text

/-- Build the observation (§7.8 grading rules). `extraAxioms` are the axioms outside the item's
allow-list (`sorryAx` excluded: it is reported as `sorry`). Text, CLI and clean findings all come in
`findings`: policy and syntax-lint failures become `policyFailures`; axiom findings are carried by
`sorryDecls`/`extraAxioms`; every other failure goes to `failedChecks`. A non-empty
`WorkerOutput.incomplete` fails closed. -/
def observe (kinds : LeanKinds) (w : WorkerOutput) (findings : Array Finding) (timedOut : Bool)
    (extraAxioms : Array String) : Observed := Id.run do
  let errs := w.errors .learner
  -- the test of `Prove.primaryError`: the `parse-error` kind, or an untagged message at a single
  -- position ("unknown tactic", "expected token"), so `expect = "parse-error"` holds for what the
  -- "elaborated:" line calls a parse error (open-30-requests §2)
  -- (only the first error of its line: "expected token" right after "Unknown identifier `x`" on
  -- the same line is that error's consequence, chapter 04's dagger demos)
  let isParse := fun (m : WMessage) => kindOf kinds m == "parse-error" ||
    (m.tag.isEmpty && m.range.line == m.range.endLine && m.range.col == m.range.endCol &&
      !errs.any fun o => o.range.line == m.range.line && o.range.col < m.range.col)
  let parse? := if !w.headerOk then (errs[0]?.map (·.text)).orElse fun _ => some "the file header did not parse"
    else (errs.find? isParse).map (·.text)
  let first? := (errs.find? (!isParse ·)).map fun m => (kindOf kinds m, m.text)
  let fails := findings.filter (·.status == .fail)
  let isPolicy := fun (f : Finding) => f.check == .policy || f.check == .syntaxLints
  let mut failed := (fails.filter fun f => !isPolicy f && f.check != .axioms).map
    fun f => s!"{f.check.slug}: {f.message}"
  unless w.incomplete.isEmpty do
    failed := failed.push s!"engine incomplete: {", ".intercalate w.incomplete.toList}"
  let linters := (w.messages.filter fun m => m.part == .learner && m.severity == "warning").filterMap
    (linterName? ·.text)
  return { parseError := parse?, firstError := if parse?.isSome then none else first?,
           sorryDecls := w.sorryDecls .learner, extraAxioms, linters,
           policyFailures := (fails.filter isPolicy).map (·.message), timedOut,
           failedChecks := failed }

/-- `line N, decl D` for a finding. -/
def findingWhere (f : Finding) : String :=
  let parts := (f.line.map (s!"line {·}")).toList ++ (f.decl.map (s!"{·}")).toList
  if parts.isEmpty then "" else s!" ({", ".intercalate parts})"

/-- The "elaborated:" line: the error count and the error to read first, on one line (every message
follows it in full, `messageLines`). With `detail`, a first error longer than one line is printed
in full below it, indented (at most 16 lines); `./prove goals` uses that form. -/
def summaryOfErrors (r : ItemResult) (detail : Bool := true) : String :=
  if let some why := r.stopped then s!"not elaborated: {why}" else
  let es := r.errors.filter (·.severity == "error")
  match r.primary.orElse fun _ => es[0]? with
  | none => "elaborated: no errors"
  | some m =>
    let ls := m.text.splitOn "\n"
    let n := s!"{es.size} error{if es.size == 1 then "" else "s"}"
    let which := if es[0]? == some m then "the first" else "the parse error"
    -- a parse error is located to the column, counted from 0 as in Lean's own message line below
    -- (open-03-engine-requests §5: one column base in one report)
    let parse := es[0]? != some m || m.text.startsWith "unexpected " || m.text.startsWith "expected "
    let at_ := if parse then s!"line {m.range.line}, column {m.range.col}" else s!"line {m.range.line}"
    if ls.length ≤ 1 || !detail then
      s!"elaborated: {n} ({if es[0]? == some m then "" else "the parse error, "}{at_}: {ls.headD ""})"
    else
      let body := (ls.take 16).map ("    " ++ ·) ++ (if ls.length > 16 then ["    …"] else [])
      "\n".intercalate (s!"elaborated: {n}, {which} at line {m.range.line}:" :: body)

/-- Failures that a file in its starter state must not have, whatever its `expect`: the file's
frame (overlay, banned constructs, imports, the kernel re-check, a locked statement, a supplied
definition) is the course's (red-team round 3: an edited statement printed "starter state: as
shipped, as expected"). -/
def frameFailure (f : Finding) : Bool :=
  f.status == .fail && [CheckId.overlay, .syntaxLints, .imports, .kernelReplay, .statementLock,
    .definitionBodies].contains f.check

/-- The parenthetical of a pass line, from the checks that actually ran. -/
def passDetails (r : ItemResult) : String :=
  let ran := fun (c : CheckId) => r.findings.any fun f => f.check == c && f.status == .pass
  let ax := if r.axioms.isEmpty then "none" else ", ".intercalate r.axioms.toList
  let parts := #["no sorry"] ++ (if r.noTheorem then #[] else #[s!"axioms: {ax}"]) ++
    (if ran .statementLock then #["statement matches"] else #[]) ++
    (if ran .definitionBodies then #["definitions unchanged"] else #[]) ++
    (match r.findings.find? fun f => f.check == .hypothesesUsed && f.status == .pass with
      | some f => #[f.message]
      | none => #[]) ++
    (if ran .witnesses then #["witnesses proved"] else #[]) ++
    (if ran .eitherSlots then #["one slot of each pair proved"] else #[]) ++
    (if ran .vocabulary then #["vocabulary respected"] else #[]) ++
    (if ran .mutation then #["every wrong version rejected"] else #[]) ++
    (if ran .hiddenChecks then #["hidden checks pass"] else #[]) ++
    (if ran .libraryVariants then #["passes against every library variant"] else #[]) ++
    (match r.findings.find? fun f => f.check == .policy && f.status == .pass with
      | some f => #[f.message]
      | none => #[])
  s!"({"; ".intercalate parts.toList})"

/-- What a run got, in words for the verdict line: an error, a parse error or unsolved goals are
described in plain words that point at the "elaborated:" line above (red-team round 3: "got error
unclassified" told a novice nothing); other outcomes keep the outcome grammar. -/
def gotWords (o : Outcome) : String :=
  match o with
  | .error k _ =>
    if k.isEmpty || k == "unclassified" then "an error in your file (see the error above)"
    else s!"an error in your file ({k.replace "-" " "}, see above)"
  | .parseError _ => "a parse error: Lean could not read part of your file (see the error above)"
  | .unsolved => "unsolved goals (see the error above)"
  | .sorry ns => s!"a proof that still has `sorry` ({", ".intercalate (ns.toList.map fun n => (n.splitOn ".").getLastD n)})"
  | .axioms ns => s!"axioms outside this exercise's allow-list ({", ".intercalate ns.toList})"
  | o => ((toString o).splitOn "\n").headD ""

#guard gotWords (.error "unclassified" none) == "an error in your file (see the error above)"
#guard gotWords (.error "type-mismatch" none) == "an error in your file (type mismatch, see above)"
#guard gotWords .timeout == "timeout"

/-- Every learner error and warning in full, as `lean` prints it (`<file>:<line>:<col>: <severity>:
<text>`), in file order: the terminal and `generated/out/` show the same lines (chapter 05
integration: the terminal used to show only the first error). Information messages (`#eval`
output) are left out, except for the learner's own files (`ItemResult.showInfo`). -/
def messageLines (r : ItemResult) : Array String :=
  -- an item keeps only the information messages of the learner's own lines (`Prove.checkFile`):
  -- `trace_state`, a search tactic's `Try this:` (open-10-engine §5.7, open-11-03-search-output)
  (r.errors.filter fun m => r.showInfo || (ItemId.parse? r.id).isSome || m.severity != "information").map fun m =>
    -- a linter warning on one line: its `Hint:` and `Note:` paragraphs stay in the raw log, so
    -- they do not bury the verdict (open-04-engine-messages §3)
    -- (through its first non-empty continuation line, which names what it is about: "This simp
    -- argument is unused:" alone named nothing, Phase 5)
    let text := if m.severity == "warning" && (linterName? m.text).isSome then
        let ls := m.text.splitOn "\n"
        let cont := match ((ls.drop 1).dropWhile fun l => Text.isBlank l).head? with
          | some l => if ["Hint:", "Note:"].any fun (p : String) => (Text.trim l).startsWith p then [] else [l]
          | none => []
        "\n".intercalate (ls.take 1 ++ cont)
      else m.text
    -- a hypothesis the exercise keeps unused on purpose: the note under its warning, not only at
    -- the end of the pass line (Phase 5, gate 04's `hotfixRule`)
    let kept := ((r.findings.find? fun f => f.check == .hypothesesUsed && f.status == .pass).map fun f =>
      ((f.message.splitOn "(except in ").getD 1 "").splitOn "kept unused on purpose" |>.headD "").getD ""
    let x := (((m.text.splitOn "`").getD 1 "").splitOn "`").headD ""
    let note := if m.severity == "warning" && (linterName? m.text) == some "unusedVariables" && !x.isEmpty &&
        (kept.splitOn s!"`{x}`").length > 1 then s!"\n  (expected: this exercise keeps `{x}` unused on purpose)" else ""
    s!"{r.file}:{m.range.line}:{m.range.col}: {m.severity}: {text}{note}"

/-- Is this the result of a plain course file (a demo or an example), not of an item? -/
def ItemResult.plain (r : ItemResult) : Bool := (ItemId.parse? r.id).isNone

/-- The text of one result in the §8.9 format (no trailing newline): the header, the one-line
"elaborated:" summary, every learner message in full (`messageLines`), the verdict, the findings,
the hints and the raw log. `generated/out/` is this text without the last two lines. -/
def renderText (c : Ctx) (r : ItemResult) : String := Id.run do
  let declPart := if r.decls.isEmpty then "" else s!"  ({", ".intercalate r.decls.toList})"
  let fileName := (r.file.splitOn "/").getLastD r.file
  let head := if r.id == r.file then r.file else s!"{r.id}  {fileName}"
  -- a verdicts file is not Lean: no "elaborated:" line
  let toml := r.file.endsWith ".toml"
  let mut ls := #[bold c s!"{head}{declPart}"] ++ (if toml then #[] else #[summaryOfErrors r (detail := false)])
  if r.stopped.isNone && !toml then ls := ls ++ messageLines r
  let o := r.observed
  let fails := r.findings.filter (·.status == .fail)
  -- an `either` item that fails another check: name the checks, never an untouched slot
  -- (open-06-gate-either-verdict-line, open-CP1-engine-requests §6)
  -- an error goal whose error is right but whose hidden checks fail (open-drills-engine-requests §6)
  let errorRight := r.target matches .error .. && r.target.satisfiedBy { o with failedChecks := #[] }
  let got := if (o.describe == .pass || o.describe matches .policy _ || o.describe matches .linter _ ||
      o.describe matches .refuted _ || errorRight) && !fails.isEmpty then
    let k := max o.failedChecks.size fails.size
    s!"{k} failed check{if k == 1 then "" else "s"}" else gotWords o.describe
  -- a locked theorem the file does not declare (renamed, or in another namespace): say so plainly
  let missing := (fails.filter fun f => f.check == .statementLock && f.message.startsWith "no theorem named").filterMap (·.decl)
  if let some n := r.note then
    ls := ls.push (if r.met then green c n else red c n)
  else if r.starter && r.progress.isSome then
    -- some gaps are answered: never "as shipped", even when the left gaps' `sorry` is what
    -- `expect` names (open-CP3S-requests §2)
    ls := ls.push (if r.met then s!"starter state: partly done; {r.progress.getD ""}" else s!"progress: {r.progress.getD ""}")
  else if r.starter && r.waiting then
    ls := ls.push (red c "starter state: not started yet, while another file of this item has your work; fill its GAP regions next")
  else if r.starter && !r.met && fails.any (·.check == .markers) then
    ls := ls.push (red c "goal not met: your answers are in, but GAP markers are left")
  else if r.starter then
    let what := if r.ai then "the AI item as shipped; judge it before you change anything"
      else s!"as shipped, as expected ({r.target}); fill the GAP regions next"
    -- a changed statement is said before the learner proves the wrong one (red-team round 3)
    let changed := fails.filter (·.check == .statementLock)
    let why := match changed[0]? with
      | some f => s!"you changed the statement of `{f.decl.getD "a locked theorem"}`{(f.line.map (s!" (line {·})")).getD ""}; restore it from the original file"
      | none => s!"expected {r.target}, got {got}"
    ls := ls.push (if r.met then green c s!"starter state: {what}"
      else red c s!"starter state not as expected: {why}")
  else if r.met && r.plain && r.target != .pass then
    -- a demo that shows an error, a `sorry` or an axiom does what it is for; "goal met: error"
    -- read as a pass to a first-time learner (chapter 05 round 1)
    ls := ls.push (green c s!"as expected: {r.target}")
  else if r.met then
    let wording := if r.target == .pass && r.findings.any (·.check == .statementLock)
      then s!", {kernelVerdictWording}" else ""
    ls := ls.push (green c s!"goal met: {r.target}{wording}  " ++
      (if r.target == .pass then passDetails r else s!"(got {got})"))
  else if !missing.isEmpty then
    ls := ls.push (red c s!"goal not met: {", ".intercalate (missing.toList.map (s!"`{·}`"))} {if missing.size == 1 then "is" else "are"} missing from your file")
  else if r.stopped.isSome then
    ls := ls.push (red c s!"goal not met: expected {r.target}, got {got}; the file was not checked to its end")
  else
    ls := ls.push (red c s!"goal not met: expected {r.target}, got {got}")
  -- a file that waits shows no failure of its own: they are the starter's (`sorry`, witnesses)
  let showFails := (!r.met || (r.starter && r.progress.isSome)) && !(r.waiting && r.progress.isNone)
  -- while gaps are left, their `sorry` is the progress line's, not a failure to list
  let gapSorry := fun (f : Finding) => r.starter && r.met && f.check == .axioms && (f.message.splitOn "contains `sorry`").length > 1
  for f in r.findings do
    if f.status == .fail && showFails && !gapSorry f then
      ls := ls.push s!"  {f.check.slug}: {f.message}{findingWhere f}"
      if let some l := f.lesson then ls := ls.push s!"    revisit {l}: {siteBase}{l}"
    else if f.status == .advice then ls := ls.push s!"  advice: {f.message}{findingWhere f}"
  if !r.met && r.observed.failedChecks.any (·.startsWith "engine incomplete") then
    ls := ls.push s!"  {(r.observed.failedChecks.filter (·.startsWith "engine incomplete")).toList.headD ""}"
  -- a checkpoint, drill or capstone part has no page of its own (open-CP1-engine-requests §1.3)
  if (ItemId.parse? r.id).any (!·.isPart) then ls := ls.push s!"hints: {shortUrl r.id}"
  -- a rep's hints are in its `drills/reps/HINTS.md` (open-drills-engine-requests §1)
  if (ItemId.parse? r.id).any (·.isRep) && !r.met then ls := ls.push s!"hints: ./prove hint {r.id}"
  unless r.log.isEmpty || r.hideLog do ls := ls.push s!"raw log: {r.log}"
  return "\n".intercalate ls.toList

/-- Print one result; return its exit code (0 met, 1 not met). -/
def render (c : Ctx) (r : ItemResult) : IO UInt32 := do
  IO.println (renderText c r)
  return if r.met then exitPass else exitFail

end Prove
