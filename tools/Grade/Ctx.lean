-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
/-!
# Grade.Ctx
The context every clean-process check receives (AUTHORING §8.3 step 6): the request, both
environments read from `.olean` files with `loadExts := false` (no learner extension,
attribute or initializer is active), and both worker outputs (for part attribution, lessons and
pretty-printed types). Owner: GRADE builder.
-/

namespace Grade
open Lean Common

structure GradeCtx where
  req : GradeRequest
  /-- Environment of `Challenge.lean` (course-controlled text only). -/
  challenge : Environment
  /-- Environment of `Graded.lean` (learner file plus appended fragments). -/
  graded : Environment
  challengeIdx : ModuleIdx
  gradedIdx : ModuleIdx
  challengeOut : WorkerOutput
  gradedOut : WorkerOutput
  /-- Check 16's reference: the protected solution with the hidden fragment appended, compiled
  before learner code ran (`GradeRequest.hiddenRefModule`), with its worker output. -/
  hiddenRef : Option (Environment × ModuleIdx × WorkerOutput) := none
  /-- The graded module's imports as read once (`Grade.importBase`): every environment above and
  check 6's import environment are finalized from it, so each `.olean` is read once. -/
  importBase : ImportState := default

/-- A check that runs in the clean process. -/
abbrev Check := GradeCtx → IO (Array Finding)

/-- The finding a stub check returns: it fails closed and says what is missing. -/
def notImplementedFinding (c : CheckId) (fn : String) : Finding :=
  Finding.mk' c .fail (notImplementedMsg fn)

/-- The declaration an auxiliary constant belongs to: `f._proof_1`, `f.match_1`, `f.eq_2` and
`t._native.decide.ax_1_1` give `f` or `t`; private names give their user-facing name. -/
def userDecl (n : Name) : Name :=
  let digits (s : String) := !s.isEmpty && s.toList.all Char.isDigit
  let aux (c : Name) : Bool := match c with
    | .str _ s => s.startsWith "_" || s == "eq_def" ||
        (["match_", "proof_", "eq_"].any fun p => s.startsWith p && digits (s.drop p.length).toString)
    | _ => true
  let cs := (privateToUserName n).components
  let keep := cs.takeWhile (!aux ·)
  if keep.isEmpty || keep.length == cs.length then privateToUserName n
  else keep.foldl (· ++ ·) .anonymous

/-- A message on one line: whitespace collapsed, at most about `max` characters, cut at a word
boundary. -/
def oneLine (s : String) (max : Nat := 240) : String :=
  let ws := (s.splitOn "\n").flatMap (·.splitOn " ") |>.filter (· != "")
  let t := " ".intercalate ws
  if t.length ≤ max then t else
    let kept := (ws.foldl (fun (acc : Array String × Nat) w =>
      if acc.2 + w.length + 1 > max then (acc.1, max + 1) else (acc.1.push w, acc.2 + w.length + 1)) (#[], 0)).1
    " ".intercalate kept.toList ++ " …"

#guard oneLine "aa bb cc" 5 == "aa …"

#guard oneLine "Expression\n  f 1 == 2\ndid not evaluate to `true`" == "Expression f 1 == 2 did not evaluate to `true`"

/-- The line of `n`'s declaration in a worker output (auxiliary constants: their declaration). -/
def lineOf (w : WorkerOutput) (n : Name) : Option Nat :=
  ((w.decls.find? (·.name == (userDecl n).toString)).bind (·.range)).map (·.line)

/-- Constants reachable from `roots` through the declarations of module `idx`: types always,
values of definitions and opaques, theorem values only when `proofs`, the constructors of an
inductive and the inductive of a constructor. Constants of other modules (`Init`, `Std`,
`Mathlib`) are listed but not entered. -/
partial def reach (env : Environment) (idx : ModuleIdx) (roots : Array Name) (proofs := false) :
    Array Name := Id.run do
  let mut seen : NameSet := {}
  let mut out := #[]
  let mut todo := roots
  while h : todo.size > 0 do
    let n := todo.back
    todo := todo.pop
    if seen.contains n then continue
    seen := seen.insert n
    out := out.push n
    unless env.getModuleIdxFor? n == some idx do continue
    let some ci := env.find? n | continue
    let mut es := #[ci.type]
    match ci with
    | .defnInfo d => es := es.push d.value
    | .opaqueInfo o => es := es.push o.value
    | .thmInfo t => if proofs then es := es.push t.value
    | .inductInfo i => todo := todo ++ i.ctors.toArray
    | .ctorInfo k => todo := todo.push k.induct
    | _ => pure ()
    for e in es do todo := todo ++ e.getUsedConstants
  return out

#guard userDecl `Double.halve._proof_1 == `Double.halve
#guard userDecl `Double.halve.match_1 == `Double.halve
#guard userDecl `t._native.decide.ax_1_1 == `t
#guard userDecl `Foo.eq_self == `Foo.eq_self
#guard userDecl `eq_comm == `eq_comm

namespace GradeCtx

/-- The constants a module itself declares, from its `.olean`. -/
def moduleConstants (env : Environment) (idx : ModuleIdx) : Array ConstantInfo :=
  (env.header.moduleData[idx.toNat]?.map (·.constants)).getD #[]

def gradedConstants (c : GradeCtx) : Array ConstantInfo := moduleConstants c.graded c.gradedIdx
def challengeConstants (c : GradeCtx) : Array ConstantInfo := moduleConstants c.challenge c.challengeIdx

/-- Resolve a header name (`and_swap`) to the full name the challenge declares
(`AndSwap.and_swap`). `none` when no challenge declaration or more than one matches. -/
def resolveInChallenge (c : GradeCtx) (n : String) : Option Name :=
  match (c.challengeConstants.filter fun ci => nameMatches n (privateToUserName ci.name).toString) with
  | #[ci] => some ci.name
  | _ => none

/-- Resolve a header name among the declarations of `Graded.lean` (witnesses and hidden
theorems that live only in appended fragments). -/
def resolveInGraded (c : GradeCtx) (n : String) : Option Name :=
  match (c.gradedConstants.filter fun ci => nameMatches n (privateToUserName ci.name).toString) with
  | #[ci] => some ci.name
  | _ => none

/-- Which part of `Graded.lean` declared `n` (from the worker's ranges; auxiliary constants
belong to their declaration). -/
def partOf? (c : GradeCtx) (n : Name) : Option Part :=
  (c.gradedOut.decls.find? (·.name == (userDecl n).toString)).map (·.part)

/-- Resolve a witness: the challenge's declaration when it has one (a locked witness), otherwise
the appended part's (the hidden fragment's `<File>.Hidden.<name>`). A learner declaration with
the same short name never counts, so an honest helper cannot hide or replace the witness. -/
def resolveWitness (c : GradeCtx) (n : String) : Option Name :=
  c.resolveInChallenge n <|>
    match (c.gradedConstants.filter fun ci =>
        nameMatches n (privateToUserName ci.name).toString && c.partOf? ci.name == some .appended) with
    | #[ci] => some ci.name
    | _ => none

/-- Learner-part constants whose name has a `Hidden` component (§7.10 reserves `<File>.Hidden`
for the course's checks); the user-facing name of each. -/
def learnerHiddenNames (c : GradeCtx) : Array Name :=
  let appended := c.gradedOut.appendedDecls.map (·.name.toName)
  c.gradedConstants.filterMap fun ci =>
    let u := (privateToUserName ci.name).eraseMacroScopes
    -- a hidden declaration the kernel refused is in no worker list; its name (or a companion's)
    -- is the course's when the fragment tags it or `HiddenRef` has it (reflect capstone §3)
    let course := c.req.lessons.any (fun (d, _) => d.toName.isPrefixOf u) ||
      c.hiddenRef.any fun (env, _, _) => env.contains u
    let mine := match c.partOf? ci.name with
      | some p => p == .learner
      | none => !appended.any (·.isPrefixOf u) && !course
    if mine && u.components.contains `Hidden then some u else none

/-- Is `n` declared by `Graded.lean` itself (not by an import)? -/
def inGraded (c : GradeCtx) (n : Name) : Bool := c.graded.getModuleIdxFor? n == some c.gradedIdx
def inChallenge (c : GradeCtx) (n : Name) : Bool := c.challenge.getModuleIdxFor? n == some c.challengeIdx

/-- Is `n` the slot left alone in an `either` pair (`GradeRequest.exempt`)? -/
def isExempt (c : GradeCtx) (n : Name) : Bool := c.req.exempt.any (nameMatches · n.toString)

/-- The remediation lesson recorded for a declaration, if any. -/
def lessonOf? (c : GradeCtx) (n : Name) : Option String :=
  (c.req.lessons.find? fun (d, _) => nameMatches d n.toString).map (·.2)

/-- The worker's pretty-printed type of a declaration in either file. -/
def ppType (w : WorkerOutput) (n : Name) : String :=
  ((w.decls.find? (·.name == (privateToUserName n).toString)).map (·.type)).getD n.toString

end GradeCtx

end Grade
