-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Grade.Ctx
import Grade.Hypotheses
/-!
# Grade.Statement
Check 7, the statement lock (AUTHORING §8.5): for each `locked` name, it exists, it was declared
in the learner part, it is a `theorem` with the challenge's universe parameters, and its type is
structurally equal (`Expr` equality, "strict") to the challenge's. Binder names and binder info
do not matter [V by R5]; definitional equality alone is not accepted, matching comparator. A
`_private.` name anywhere in the closure of the statement (through declarations of either
file) fails with the `private` lint message, never with a confusing mismatch. `lockOne` is
reused by kills (15) and witnesses (14). Owner: GRADE builder.
-/

namespace Grade
open Lean Common

def privateMessage : String := "graded files may not use `private`"

/-- Binders whose binder info differs between two types that are equal up to binder info:
`(name, given, found)`. -/
def binderDiffs : Expr → Expr → Array (Name × BinderInfo × BinderInfo)
  | .forallE n _ b bi, .forallE _ _ b' bi' =>
    (if bi != bi' then #[(n, bi, bi')] else #[]) ++ binderDiffs b b'
  | _, _ => #[]

private def showBinders (ns : Array Name) (bi : BinderInfo) : String :=
  let inner := " ".intercalate (ns.map toString).toList
  match bi with
  | .implicit => s!"\{{inner}}"
  | .strictImplicit => s!"⦃{inner}⦄"
  | .instImplicit => s!"[{inner}]"
  | .default => s!"({inner})"

/-- The first private name in the closure of `n`'s statement, in either file. -/
def privateInStatement? (c : GradeCtx) (n : Name) : Option Name :=
  ((reach c.challenge c.challengeIdx #[n]).find? isPrivateName) <|>
  ((reach c.graded c.gradedIdx #[n]).find? isPrivateName)

/-- Edit distance between two strings (insertions, deletions, substitutions). -/
def editDistance (a b : String) : Nat := Id.run do
  let bs := b.toList.toArray
  let mut prev : Array Nat := Array.range (bs.size + 1)
  for ca in a.toList do
    let mut cur := #[prev[0]! + 1]
    for h : j in [0:bs.size] do
      let cost := if ca == bs[j] then 0 else 1
      cur := cur.push (min (min (prev[j + 1]! + 1) (cur[j]! + 1)) (prev[j]! + cost))
    prev := cur
  return prev[bs.size]!

#guard editDistance "not_or_split" "not_or_splt" == 1 && editDistance "and_swap" "and_swp" == 1
#guard editDistance "abc" "abc" == 0 && editDistance "" "ab" == 2

/-- What the learner's file declares instead of a locked theorem it is missing: the same name in
another namespace (`_root_.x`, `A.A.x`), or a name one or two letters away (red-team round 2).
`` when nothing is close. -/
def missingHint (c : GradeCtx) (full : Name) : String := Id.run do
  let short := match full with | .str _ s => s | _ => full.toString
  let mine := c.gradedConstants.filterMap fun ci =>
    let u := (privateToUserName ci.name).eraseMacroScopes
    if c.partOf? ci.name == some .learner && u == userDecl u && !u.isInternal then some u else none
  let lineAt := fun (u : Name) => ((lineOf c.gradedOut u).map (s!" (line {·})")).getD ""
  let ns := full.getPrefix
  if let some u := mine.find? fun u => (match u with | .str _ s => s == short | _ => false) then
    if u.getPrefix.isAnonymous then
      return s!"; your theorem `{short}`{lineAt u} is outside the file's namespace (written `_root_.{short}`, or outside `namespace {ns}`), so it is not `{full}`: declare it as `theorem {short}` inside `namespace {ns}`"
    return s!"; your theorem is named `{u}`{lineAt u}, in another namespace: write `theorem {short}` inside `namespace {ns}`, without repeating the namespace"
  let near := mine.filter fun u => match u with
    | .str _ s => short.length ≥ 4 && editDistance s short ≤ 2
    | _ => false
  if let some u := near[0]? then
    let s := match u with | .str _ s => s | _ => u.toString
    return s!"; your file declares `{s}`{lineAt u}: did you rename it? Use the name `{short}` exactly"
  return ""

/-- Check one locked name under `check` (statement lock, kills or witnesses). -/
def lockOne (c : GradeCtx) (check : CheckId) (n : String) : Array Finding := Id.run do
  let some full := c.resolveInChallenge n
    | return #[Finding.mk' check .fail s!"course problem: the challenge declares no unique `{n}`" (decl := n)]
  let some (.thmInfo locked) := c.challenge.find? full
    | return #[Finding.mk' check .fail s!"course problem: `{full}` is not a theorem in the challenge" (decl := n)]
  let lesson := c.lessonOf? full
  let line := lineOf c.gradedOut full
  let some ci := c.graded.find? full
    | let hint := missingHint c full
      let tail := if hint.isEmpty then "; keep its name and statement exactly as given (if it is there, its statement may have failed to elaborate)" else hint
      return #[Finding.mk' check .fail s!"no theorem named `{n}` was found in your file{tail}" (decl := n) (lesson := lesson)]
  let mut fs := #[]
  -- the course's appended checks name it by its short name inside the file's namespace
  if isProtected c.graded full && !isProtected c.challenge full then
    fs := fs.push (Finding.mk' check .fail
      s!"`{n}` must not be `protected`: the course's checks refer to it by its short name; remove `protected`"
      (decl := n) (line := line) (lesson := lesson))
  if !c.inGraded full || c.partOf? full == some .appended then
    fs := fs.push (Finding.mk' check .fail s!"`{n}` must be declared in your file" (decl := n) (line := line) (lesson := lesson))
  unless ci matches .thmInfo _ do
    let kind := match ci with | .axiomInfo _ => "an `axiom`" | .defnInfo _ => "a `def`" | .opaqueInfo _ => "an `opaque`" | _ => "not a theorem"
    -- a theorem the kernel rejected is kept as an axiom by Lean: say so instead of blaming an
    -- `axiom` nobody wrote (regression red team: a learner instance broke a course witness)
    let rejected := (ci matches .axiomInfo _) &&
      c.gradedOut.messages.any fun m => m.severity == "error" && line.all (· == m.range.line)
    fs := fs.push (Finding.mk' check .fail
      (if rejected then s!"`{n}` did not compile (Lean reported an error on it, see above), so Lean kept it as an `axiom`; fix that error first"
       else s!"`{n}` is {kind}; it must be a `theorem` with a proof") (decl := n) (line := line) (lesson := lesson))
  unless ci.levelParams == locked.levelParams do
    fs := fs.push (Finding.mk' check .fail s!"`{n}` has different universe parameters from the given statement" (decl := n) (line := line) (lesson := lesson))
  if let some p := privateInStatement? c full then
    fs := fs.push (Finding.mk' check .fail s!"{privateMessage} (`{privateToUserName p}` is private); remove the word `private`"
      (decl := n) (line := line) (lesson := lesson))
  else if ci.type != locked.type then
    let expected := GradeCtx.ppType c.challengeOut full
    let found := GradeCtx.ppType c.gradedOut full
    let extra := ci.type.getUsedConstants.filter (!locked.type.getUsedConstants.contains ·)
    let hint := if !extra.isEmpty then
        s!" (it mentions {", ".intercalate (extra.toList.map (s!"`{·}`"))}, which the given statement does not use)"
      else if expected == found then " (the two print the same, but an instance, a coercion or a hidden argument differs)"
      else ""
    fs := fs.push (Finding.mk' check .fail
      s!"statement was changed: expected `{expected}`, found `{found}`{hint}. Only the proof is yours; restore the statement exactly as given"
      (decl := n) (line := line) (lesson := lesson))
  if fs.isEmpty then
    fs := fs.push (Finding.mk' check .pass "statement matches" (decl := n) (line := line))
    -- binder info does not matter to the lock (§8.5 check 7), but the course's appended checks
    -- pass arguments as the given statement takes them (red-team round 1)
    let diffs := binderDiffs locked.type ci.type
    if !diffs.isEmpty && c.req.checks.contains .hiddenChecks then
      let given := showBinders (diffs.map (·.1)) (diffs[0]!.2.1)
      let found := showBinders (diffs.map (·.1)) (diffs[0]!.2.2)
      fs := fs.push (Finding.mk' check .advice
        s!"`{n}` takes {found} where the given statement has {given}; the statement still matches, but the course's hidden checks pass these arguments as the given statement takes them, so keep {given}"
        (decl := n) (line := line))
  return fs

/-- `learner_defs` whose kind, universe parameters or type differ from the challenge's, each with
the message that names the learner's own definition and the type the starter gives (red-team
round 3: `def isEven (n : Nat) : Bool` was called "not the definition the exercise supplied"). -/
def learnerDefChanges (c : GradeCtx) : Array (Name × String) := Id.run do
  let mut out := #[]
  for d in c.req.learnerDefs ++ c.req.learnerStatements do
    let some full := c.resolveInChallenge d | continue
    let (some a, some b) := (c.challenge.find? full, c.graded.find? full) | continue
    let kind := fun (ci : ConstantInfo) => match ci with
      | .defnInfo _ => "a `def`" | .thmInfo _ => "a `theorem`" | .inductInfo _ => "an `inductive` type"
      | .opaqueInfo _ => "an `opaque`" | .axiomInfo _ => "an `axiom`" | _ => "another kind of declaration"
    let sameKind := match a, b with
      | .defnInfo _, .defnInfo _ | .opaqueInfo _, .opaqueInfo _ | .inductInfo _, .inductInfo _ => true
      | _, _ => false
    if sameKind && a.levelParams == b.levelParams && a.type == b.type then continue
    let want := GradeCtx.ppType c.challengeOut full
    let got := GradeCtx.ppType c.gradedOut full
    let keep := s!"keep the starter's first line of `{d}` and write only its body"
    let msg := if !sameKind then
        s!"`{d}` must be {kind a} with the type `{want}`, as the starter declares it; yours is {kind b}. The locked theorems are stated about it, so {keep}"
      else if want == got then
        s!"`{d}` must have exactly the type the starter gives, `{want}`; yours prints the same but differs in an implicit argument or a universe. The locked theorems are stated about it, so {keep}"
      else
        s!"`{d}` must have the type `{want}` the starter gives; yours has the type `{got}`. The locked theorems are stated about it, so {keep}"
    out := out.push (full, msg)
  return out

/-- The names among `names` whose given statement mentions a changed `learner_defs` definition
and whose lock fails only because of it, with one finding that says so instead of one "statement
was changed" line each: their statements changed with the definition's type, not by an edit. -/
def foldDefCaused (c : GradeCtx) (check : CheckId) (names : Array String) : Array String × Array Finding := Id.run do
  let changed := learnerDefChanges c
  if changed.isEmpty then return (#[], #[])
  let mut folded : Array String := #[]
  let mut cause : Array Name := #[]
  for n in names do
    let some full := c.resolveInChallenge n | continue
    let some ci := c.challenge.find? full | continue
    let used := ci.type.getUsedConstants
    let ds := (changed.filter fun (d, _) => used.contains d).map (·.1)
    if ds.isEmpty then continue
    let lock := lockOne c check n
    unless lock.all fun f => f.status != .fail || f.message.startsWith "statement was changed" do continue
    unless lock.any (·.status == .fail) do continue
    folded := folded.push n
    cause := cause ++ ds.filter (!cause.contains ·)
  if folded.isEmpty then return (#[], #[])
  let line := (c.resolveInChallenge folded[0]!).bind (lineOf c.gradedOut ·)
  let what := ", ".intercalate (folded.toList.map (s!"`{·}`"))
  let defs := ", ".intercalate (cause.toList.map fun d => s!"`{(privateToUserName d).components.getLast!}`")
  return (folded, #[Finding.mk' check .fail
    s!"{what} {if folded.size == 1 then "is" else "are"} stated about {defs}, so {if folded.size == 1 then "its statement" else "their statements"} changed with the type of {defs}, not by an edit of yours; {if folded.size == 1 then "it matches" else "they match"} again once {defs} has the type the starter gives (see the definition-bodies line)"
    (line := line)])

/-- `./prove ai-check --against` (role `ai-check`): a statement that differs from the contract's
only by reducible notation (`1440 > m` for `m < 1440`, `≥`, `≠`) means the same, and is advice
(the strict lock and comparator still compare the written form), never drift. -/
def notationOnly (c : GradeCtx) (n : String) : IO Bool := do
  let some full := c.resolveInChallenge n | return false
  let (some a, some b) := (c.challenge.find? full, c.graded.find? full) | return false
  try runMeta c.graded (Meta.withReducible (Meta.isDefEq a.type b.type)) catch _ => return false

def checkStatements : Check := fun c => do
  let (folded, one) := foldDefCaused c .statementLock c.req.locked
  let fs := one ++ (c.req.locked.filter (!folded.contains ·)).flatMap (lockOne c .statementLock)
  if c.req.role != "ai-check" then return fs
  fs.mapM fun f => do
    if f.status == .fail && f.message.startsWith "statement was changed" && (← notationOnly c (f.decl.getD "")) then
      let part := fun (a b : String) => (((f.message.splitOn a).getD 1 "").splitOn b).headD ""
      return { f with status := .advice, message := s!"same statement as the contract up to notation: the contract has `{part "expected `" "`, found"}`, the file `{part "found `" "`"}`; it means the same, though the strict statement lock and comparator compare the written form" }
    return f

end Grade
