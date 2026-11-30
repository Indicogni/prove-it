-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Grade.Ctx
import Grade.Statement
import Grade.Axioms
/-!
# Grade.Witness
Checks 14, 15 and 16 (AUTHORING §8.5). They read verdicts of things that already elaborated
inside `Graded.lean` (the learner's environment was needed there) and re-check constants here:

* 14 witnesses: a witness the challenge declares is locked like a statement (`lockOne`); one that
  lives only in the appended fragment must come from the appended part (a learner declaration of
  that name makes the fragment fail). Either way it must be a theorem whose axioms pass check 9,
  so a witness left with `sorry` or an error fails;
* 15 kills: every `kills` theorem is locked (`lockOne` with `CheckId.kills`) and proved;
* 16 hidden checks: the appended fragment produced no error, and its theorems pass check 9; each
  failure names its `-- @lesson NN-LL` (`GradeRequest.lessons`) when the CLI supplied one. The
  fragment must also have run: every declaration `lessons` names exists, and no `#exit` stopped
  the file early (its warning text is the pinned toolchain's, verified on 4.36.0).
Owner: GRADE builder.
-/

namespace Grade
open Lean Common

/-- The line of the hidden fragment a `Graded.lean` line falls on (the fragment starts two lines
after the learner part, `Prove.gradedText`). -/
def fragmentLine (c : GradeCtx) (gradedLine : Nat) : Nat :=
  gradedLine - c.gradedOut.learnerEndLine - 1

/-- The appended declaration whose range holds `line`, if any. -/
def appendedDeclAt? (c : GradeCtx) (line : Nat) : Option WDecl :=
  c.gradedOut.appendedDecls.find? fun d =>
    (d.range.map fun r => r.line ≤ line && line ≤ r.endLine).getD false

/-- Does an error of the appended part sit in declaration `n`? -/
def appendedErrorIn (c : GradeCtx) (n : Name) : Bool :=
  (c.gradedOut.errors .appended).any fun m =>
    (appendedDeclAt? c m.range.line).any (·.name == (privateToUserName n).toString)

def checkWitnesses : Check := fun c => do
  let what (w : String) := s!"the witness `{w}` (which shows the hypotheses can all hold at once) is not proved: "
  let proved (w : String) := s!"the witness `{w}` is proved ("
  let close := fun (fs : Array Finding) => fs.map fun f =>
    if f.status == .pass then { f with message := f.message ++ ")" } else f
  return c.req.witness.flatMap fun w =>
    match c.resolveInChallenge w, c.resolveWitness w with
    | some n, _ =>
      let lock := lockOne c .witnesses w
      if lock.any (·.status == .fail) then lock else close (axiomFindings c .witnesses n (what w) (proved w))
    | none, none => #[Finding.mk' .witnesses .fail
        s!"the course's witness `{w}` did not run, so it is not proved; see the hidden-check lines for why" (decl := w)]
    | none, some n =>
      if !(c.graded.find? n matches some (.thmInfo _)) then
        #[Finding.mk' .witnesses .fail s!"course problem: the witness `{w}` is not a theorem" (decl := w)]
      -- its `sorry` is the one Lean put in after the error the hidden-check line reports
      else if appendedErrorIn c n then
        #[Finding.mk' .witnesses .fail s!"the course's witness `{w}` did not elaborate; the hidden-check line for it says why"
            (decl := n.toString) (line := lineOf c.gradedOut n)]
      else close (axiomFindings c .witnesses n (what w) (proved w))

def checkKills : Check := fun c => do
  let (folded, one) := foldDefCaused c .kills c.req.kills
  return one ++ (c.req.kills.filter (!folded.contains ·)).flatMap fun k =>
    let lock := lockOne c .kills k
    if lock.any (·.status == .fail) then lock else
    match c.resolveInChallenge k with
    | some n => axiomFindings c .kills n s!"the locked theorem `{k}` about your definition is not proved yet: "
        s!"the locked theorem `{k}` is proved: "
    | none => lock

/-- Why the course's checks cannot use a learner definition as it is declared, when its
reducibility, computability or `protected` status differs from the challenge's (red-team round
2: these made hidden checks fail with "your definitions do not yet behave as required"). -/
def defCauses (c : GradeCtx) : Array String := Id.run do
  let mut out := #[]
  for d in c.req.learnerDefs do
    let some n := c.resolveInChallenge d | continue
    unless c.graded.contains n do continue
    let irr := fun env => getReducibilityStatusCore env n == .irreducible
    if irr c.graded && !irr c.challenge then
      out := out.push s!"`{d}` is irreducible (marked `@[irreducible]`, or defined by well-founded recursion), so the course's `rfl` and `decide` checks cannot unfold it; remove the attribute or use structural recursion"
    if isNoncomputable c.graded n && !isNoncomputable c.challenge n then
      out := out.push s!"`{d}` is `noncomputable`, so the course's `#guard` and `#eval` checks cannot run it; remove `noncomputable`"
    if isProtected c.graded n && !isProtected c.challenge n then
      out := out.push s!"`{d}` is `protected`, so the course's checks cannot refer to it by its short name; remove `protected`"
  return out

/-- Attributes recorded in a module's `.olean` that make compiled code differ from what the
kernel checked: `(attribute, declaration)` for each `@[implemented_by]`, `@[extern]` and
`@[csimp]` entry (read from the module data, so no extension is activated). Hidden `#guard`
checks and `#eval` run compiled code, so such an attribute could make them pass for a wrong
definition (red-team round 1). -/
unsafe def compiledOverridesImpl (env : Environment) (idx : ModuleIdx) : Array (String × Name) := Id.run do
  let some md := env.header.moduleData[idx.toNat]? | return #[]
  let mut out := #[]
  for (ext, es) in md.entries do
    let attr := if ext == `Lean.Compiler.implementedByAttr then "implemented_by"
      else if ext == `Lean.externAttr then "extern"
      else if ext == `Lean.Compiler.CSimp.ext then "csimp" else ""
    if attr.isEmpty then continue
    -- each entry's first field is the declaration (`(decl, param)` pairs; `CSimp.Entry.fromDeclName`)
    for e in es do out := out.push (attr, (unsafeCast e : Name × Name).1)
  return out

@[implemented_by compiledOverridesImpl]
opaque compiledOverrides (env : Environment) (idx : ModuleIdx) : Array (String × Name)

def checkHidden : Check := fun c => do
  let mut fs := #[]
  for (attr, n) in compiledOverrides c.graded c.gradedIdx do
    fs := fs.push (Finding.mk' .hiddenChecks .fail
      s!"`{privateToUserName n}` carries `@[{attr}]`, so compiled code (which the hidden `#guard` checks run) would not be the definition the kernel checks; remove the attribute"
      (decl := some (privateToUserName n).toString) (line := lineOf c.gradedOut n))
  if let some m := c.gradedOut.messages.find? (·.text.startsWith "using 'exit' to interrupt Lean") then
    fs := fs.push (Finding.mk' .hiddenChecks .fail
      "`#exit` stopped Lean before the hidden checks; they never ran. Remove it" (line := some m.range.line))
  for n in c.learnerHiddenNames do
    fs := fs.push (Finding.mk' .hiddenChecks .fail
      s!"`{n}` is under `Hidden`; names under `Hidden` are reserved for the course's hidden checks, so rename your declaration or namespace"
      (decl := some n.toString) (line := lineOf c.gradedOut n))
  -- a hidden check counts only under its exact name (`<File>.Hidden.<name>`, §7.10): a fragment
  -- that ran in another namespace was reading the learner's names from there (red-team round 1)
  let names := c.gradedConstants.map fun ci => (privateToUserName ci.name).toString
  for (d, lesson) in c.req.lessons do
    unless names.contains d do
      let elsewhere := names.find? fun x => x.endsWith ("." ++ d)
      let why := match elsewhere with
        | some x => s!"it ran as `{x}`, in another namespace: your file changes the namespace the course's checks run in; keep your code inside the namespace the file opens"
        | none => "something in your file stopped Lean before the end (an open comment, `#exit` or an error)"
      fs := fs.push (Finding.mk' .hiddenChecks .fail s!"the hidden check `{d}` did not run: {why}"
        (decl := d) (lesson := if elsewhere.isSome then none else lesson))
  let mut failed : Array String := #[]
  let causes := defCauses c
  let why := if let some cause := causes[0]? then s!"The cause: {cause}"
    else if c.req.learnerDefs.isEmpty && c.req.learnerStatements.isEmpty then
      "The hidden checks use your theorems exactly as the file states them; keep each statement and its binders as given"
    else "Your definitions do not yet behave as the exercise requires"
  for m in c.gradedOut.errors .appended do
    let d? := appendedDeclAt? c m.range.line
    if let some d := d? then
      if failed.contains d.name then continue
      failed := failed.push d.name
    let about := (d?.map fun d => s!" (`{d.name}`)").getD ""
    fs := fs.push (Finding.mk' .hiddenChecks .fail
      s!"a hidden check failed{about} at line {fragmentLine c m.range.line} of the hidden checks: {oneLine m.text 400}. {why}"
      (decl := d?.map (·.name)) (line := some m.range.line)
      (lesson := (d?.bind fun d => c.lessonOf? d.name.toName).orElse fun _ =>
        -- a declaration that could not be added (already declared) holds no range: use the
        -- `-- @lesson` of the hidden check the message names
        (c.req.lessons.find? fun (n, _) => (m.text.splitOn s!"`{n}`").length > 1).map (·.2)))
  for n in hiddenTheorems c do
    if c.req.witness.any (nameMatches · n.toString) || failed.contains n.toString then continue
    fs := fs ++ (axiomFindings c .hiddenChecks n s!"the hidden check `{n}` is not proved: ").filter (·.status == .fail)
  if fs.isEmpty then
    fs := #[Finding.mk' .hiddenChecks .pass s!"hidden checks passed ({(hiddenTheorems c).size} theorems)"]
  return fs

end Grade
