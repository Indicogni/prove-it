-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Grade.Ctx
import Grade.Statement
import Grade.Axioms
import Grade.DefBody
/-!
# Grade.Witness
Checks 14, 15 and 16 (AUTHORING §8.5). They read verdicts of things that already elaborated
inside `Graded.lean` (the learner's environment was needed there) and re-check constants here:

* 14 witnesses: a witness the challenge declares is locked like a statement (`lockOne`); one that
  lives only in the appended fragment must come from the appended part (a learner declaration of
  that name makes the fragment fail). Either way it must be a theorem whose axioms pass check 9,
  so a witness left with `sorry` or an error fails;
* 15 kills: every `kills` theorem is locked (`lockOne` with `CheckId.kills`) and proved;
* 14 also checks `witness_applies`: the witness's proof term applies the named theorem
  (`proofHead?`);
* 16 hidden checks: the appended fragment produced no error, and its theorems pass check 9; each
  failure names its `-- @lesson NN-LL` (`GradeRequest.lessons`, or `lessonSpans` for a command
  that is not a declaration, such as a `#guard_msgs` pin, whose failure is printed as "Lean
  printed … where the course expects …") when the CLI supplied one. The fragment must also have
  run: every declaration `lessons` names exists, and no `#exit` stopped the file early (its warning
  text is the pinned toolchain's, verified on 4.36.0). A compiled-code override is refused unless
  the challenge records the same one (Lean's generated `T.ctorIdx` `@[implemented_by]`).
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

/-- The head constant of a proof term once `by` blocks, `id`, `have`/`let`, type ascriptions,
metadata, beta-redexes and leading `fun` binders are unfolded (`witness_applies`). -/
partial def proofHead? (e : Expr) : Option Name :=
  let e := e.consumeMData
  match e with
  | .lam _ _ b _ => proofHead? b
  | .letE _ _ v b _ => proofHead? (b.instantiate1 v)
  | _ =>
    let f := e.getAppFn.consumeMData
    let args := e.getAppArgs
    match f with
    | .lam .. => proofHead? (f.beta args)
    | .const n _ =>
      if n == ``id && args.size ≥ 2 then proofHead? args[1]!
      else if n == ``letFun && args.size ≥ 4 then proofHead? (args[3]!.beta #[args[2]!])
      else some n
    | _ => none

/-- `proofHead?` with the head's arguments. -/
partial def proofHeadApp? (e : Expr) : Option (Name × Array Expr) :=
  let e := e.consumeMData
  match e with
  | .lam _ _ b _ => proofHeadApp? b
  | .letE _ _ v b _ => proofHeadApp? (b.instantiate1 v)
  | _ =>
    let f := e.getAppFn.consumeMData
    let args := e.getAppArgs
    match f with
    | .lam .. => proofHeadApp? (f.beta args)
    | .const n _ =>
      if n == ``id && args.size ≥ 2 then proofHeadApp? args[1]!
      else if n == ``letFun && args.size ≥ 4 then proofHeadApp? (args[3]!.beta #[args[2]!])
      else some (n, args)
    | _ => none

/-- The theorem a witness applies, looking through the steps that only take a theorem's
statement apart: a structure projection whose major argument is the theorem (`(thm …).holds`,
`(thm …).1`), `Iff.mp`/`Iff.mpr`, `Eq.mp`/`Eq.mpr`, `Eq.symm` and `Eq.trans` to their first
explicit argument (open-22-witness-applies-projection, open-23-gate-requests §3). -/
partial def appliedHead? (env : Environment) (e : Expr) : Option Name := do
  let (n, args) ← proofHeadApp? e
  let major : Option Nat :=
    if [``Iff.mp, ``Iff.mpr, ``Eq.mp, ``Eq.mpr].contains n then some 2
    else if n == ``Eq.symm then some 3
    else if n == ``Eq.trans then some 4
    else (env.getProjectionFnInfo? n).map (·.numParams)
  match major.bind (args[·]?) with
  | some a => (appliedHead? env a).orElse fun _ => some n
  | none => some n

/-- `witness_applies`: the witness's proof term applies the named locked theorem, so the witness
says something about that theorem's hypotheses rather than about a closed truth that `decide`
proves alone (chapter 05 round 2). -/
def appliesFindings (c : GradeCtx) (w : String) (n : Name) : Array Finding :=
  match c.req.witnessApplies.find? (·.1 == w) with
  | none => #[]
  | some (_, t) =>
    match c.resolveInChallenge t with
    | none => #[Finding.mk' .witnesses .fail s!"course problem: `witness_applies` names `{t}`, which the challenge does not declare" (decl := w)]
    | some tn =>
    let head := match c.graded.find? n with
      | some (.thmInfo i) => appliedHead? c.graded i.value
      | _ => none
    if head.map privateToUserName == some (privateToUserName tn) then
      #[Finding.mk' .witnesses .pass s!"the witness `{w}` applies `{t}`" (decl := w)]
    else
      let found := match head with
        | some h => s!" (it is built from `{privateToUserName h}`)"
        | none => ""
      #[Finding.mk' .witnesses .fail
        s!"the witness `{w}` must apply `{t}` to values and to proofs of its hypotheses, so that it shows those hypotheses can hold together{found}; write it as `{t} …`"
        (decl := w) (line := lineOf c.gradedOut n)]

def checkWitnesses : Check := fun c => do
  let what (w : String) := s!"the witness `{w}` (which shows the hypotheses can all hold at once) is not proved: "
  let proved (w : String) := s!"the witness `{w}` is proved ("
  let close := fun (fs : Array Finding) => fs.map fun f =>
    if f.status == .pass then { f with message := f.message ++ ")" } else f
  let withApplies := fun (w : String) (n : Name) (fs : Array Finding) =>
    if fs.any (·.status == .fail) then fs else fs ++ appliesFindings c w n
  return c.req.witness.flatMap fun w =>
    match c.resolveInChallenge w, c.resolveWitness w with
    | some n, _ =>
      let lock := lockOne c .witnesses w
      if lock.any (·.status == .fail) then lock else withApplies w n (close (axiomFindings c .witnesses n (what w) (proved w)))
    | none, none => #[Finding.mk' .witnesses .fail
        s!"the course's witness `{w}` did not run, so it is not proved; see the hidden-check lines for why" (decl := w)]
    | none, some n =>
      if !(c.graded.find? n matches some (.thmInfo _)) then
        #[Finding.mk' .witnesses .fail s!"course problem: the witness `{w}` is not a theorem" (decl := w)]
      -- its `sorry` is the one Lean put in after the error the hidden-check line reports
      else if appendedErrorIn c n then
        #[Finding.mk' .witnesses .fail s!"the course's witness `{w}` did not elaborate; the hidden-check line for it says why"
            (decl := n.toString) (line := lineOf c.gradedOut n)]
      else withApplies w n (close (axiomFindings c .witnesses n (what w) (proved w)))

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
unsafe def compiledOverridesImpl (env : Environment) (idx : ModuleIdx) : Array (String × Name × Name) := Id.run do
  let some md := env.header.moduleData[idx.toNat]? | return #[]
  let mut out := #[]
  for (ext, es) in md.entries do
    let attr := if ext == `Lean.Compiler.implementedByAttr then "implemented_by"
      else if ext == `Lean.externAttr then "extern"
      else if ext == `Lean.Compiler.CSimp.ext then "csimp" else ""
    if attr.isEmpty then continue
    -- each entry's first field is the declaration (`(decl, param)` pairs; `CSimp.Entry.fromDeclName`);
    -- the second is the implementation's name only for `implemented_by`
    for e in es do
      let p := (unsafeCast e : Name × Name)
      out := out.push (attr, p.1, if attr == "implemented_by" then p.2 else .anonymous)
  return out

/-- `(attribute, declaration, implementation)` for each compiled-code override a module records;
the implementation is `.anonymous` except for `@[implemented_by]`. -/
@[implemented_by compiledOverridesImpl]
opaque compiledOverrides (env : Environment) (idx : ModuleIdx) : Array (String × Name × Name)

/-- The expected and the printed text of a failed `#guard_msgs` (the `-` and `+` lines of Lean's
diff, each on one line), or `none` for any other message. -/
def guardMsgsDiff? (text : String) : Option (String × String) := do
  guard (text.startsWith "❌️ Docstring on `#guard_msgs` does not match generated message")
  let ls := (text.splitOn "\n").map Text.trim
  let side := fun (p : String) => " ".intercalate (ls.filterMap fun l =>
    (Text.dropPrefix? l p).map fun r => ((Text.dropPrefix? r "info: ").orElse (fun _ => Text.dropPrefix? r "error: ")).getD r)
  return (side "- ", side "+ ")

#guard guardMsgsDiff? "❌️ Docstring on `#guard_msgs` does not match generated message:\n\n- info: 'A.x' does not depend on any axioms\n+ info: 'A.x' depends on axioms: [Classical.choice]" ==
  some ("'A.x' does not depend on any axioms", "'A.x' depends on axioms: [Classical.choice]")
#guard guardMsgsDiff? "Type mismatch" == none

/-- The expression of a failed `#guard` ("Expression … did not evaluate to `true`"), on one line. -/
def guardExpr? (text : String) : Option String := do
  let rest ← Text.dropPrefix? (oneLine text 2000) "Expression "
  match rest.splitOn " did not evaluate to `true`" with
  | e :: _ :: _ =>
    -- `#guard p` on a proposition is `decide p`; show what the course wrote
    let e := Text.trim e
    some (match Text.dropPrefix? e "decide (" with
      | some inner => if inner.endsWith ")" then String.ofList inner.toList.dropLast else e
      | none => e)
  | _ => none

/-- The two sides of a failed hidden `#guard a == b` and their values, from the lines the worker
adds (`Worker.guardSides`): `(a, va, b, vb)`. -/
def guardSides? (text : String) : Option (String × String × String × String) := do
  let side := fun (w : String) => (Text.splitLines text).findSome? fun l => do
    let r ← Text.dropPrefix? l s!"{w} side `"
    match r.splitOn "` evaluated to `" with
    | [x, v] => some (x, if v.endsWith "`" then String.ofList v.toList.dropLast else v)
    | _ => none
  let (a, va) ← side "left"
  let (b, vb) ← side "right"
  return (a, va, b, vb)

/-- "`triangle 4` evaluated to 16; expected 10" (the right side a literal), else both values. -/
def sidesText (a va b vb : String) : String :=
  if b == vb then s!"`{a}` evaluated to {va}; expected {vb}"
  else s!"`{a}` evaluated to {va} and `{b}` to {vb}; the check needs them equal"

#guard (guardSides? "Expression\n  triangle 4 == 10\ndid not evaluate to `true`\nleft side `triangle 4` evaluated to `16`\nright side `10` evaluated to `10`").map
  (fun (a, va, b, vb) => sidesText a va b vb) == some "`triangle 4` evaluated to 16; expected 10"

#guard guardExpr? "Expression\n  isPrime (poly firstFailure) == false\ndid not evaluate to `true`" ==
  some "isPrime (poly firstFailure) == false"
#guard guardExpr? "Type mismatch" == none
#guard guardExpr? "Expression\n  decide (poly answer > 30)\ndid not evaluate to `true`" == some "poly answer > 30"

/-- The learner's declarations (short names) that the appended part names on lines `a`–`b`: their
own helpers, and supplied declarations whose body the learner writes (the challenge has `sorry`
there); a supplied definition such as the function under test is not named. -/
def learnerNamesOn (c : GradeCtx) (a b : Nat) : Array String := Id.run do
  let mine := c.gradedOut.learnerDecls.map (·.name)
  let written := fun (n : String) => match c.challenge.find? n.toName with
    | some ci => (ci.value? (allowOpaque := true)).any (·.getUsedConstants.contains ``sorryAx)
    | none => true
  let mut out := #[]
  for k in c.gradedOut.constants do
    if k.part == .appended && a ≤ k.range.line && k.range.line ≤ b && mine.contains k.name && written k.name then
      let short := (k.name.splitOn ".").getLastD k.name
      unless out.contains short do out := out.push short
  return out

/-- The statement a failed `rfl` was checked against: Lean's "Type mismatch rfl … but is expected to
have type <stmt>", or "The rfl tactic failed …" with the goal after `⊢`, on one line. -/
def rflExpected? (msg : String) : Option String :=
  let t := oneLine msg 1000
  if t.startsWith "Type mismatch rfl " then
    match t.splitOn "but is expected to have type " with
    | [_, stmt] => some (Text.trim stmt)
    | _ => none
  else if t.startsWith "Tactic `rfl` failed" || t.startsWith "The rfl tactic failed" then
    match t.splitOn "⊢ " with
    | [_, stmt] => some (Text.trim stmt)
    | _ => none
  else none

#guard rflExpected? "Type mismatch\n  rfl\nhas type\n  ?m = ?m\nbut is expected to have type\n  countActive [] = 2" ==
  some "countActive [] = 2"
#guard rflExpected? "unknown identifier `x`" == none

/-- Does the learner's file declare notation of its own (a parser the challenge does not have)? -/
def declaresNotation (c : GradeCtx) : Bool :=
  let isParser := fun (t : Expr) => t.isConstOf ``Lean.ParserDescr || t.isConstOf ``Lean.TrailingParserDescr
  c.gradedConstants.any fun k => isParser k.type && !c.challenge.contains k.name

def notationAdvice : String :=
  "Your notation is read differently from the course's: check its precedence and associativity (`infixl` groups to the left, `infixr` to the right) and what it expands to"

/-- A type with every parenthesis and no notation, so its grouping shows. -/
def ppGrouped (env : Environment) (ty : Expr) : IO String := do
  let x : MetaM Format := withOptions (fun o => (o.setBool `pp.parens true).setBool `pp.notation false) (Meta.ppExpr ty)
  try return toString (← runMeta env x) catch _ => return toString ty

/-- Each hidden declaration must state what the course's fragment states (regression red team): a
learner `macro_rules` for `∧`, a notation, an instance, an `open` or a `variable` that is still in
effect where the fragment is appended can make a hidden theorem read `True`, or a hidden list
empty, while it still elaborates. The reference is the protected solution with the fragment
appended, compiled before learner code ran (`GradeCtx.hiddenRef`): a hidden theorem's type, and a
hidden definition's type and body up to proofs, must be the same constant for constant. -/
def hiddenDrift (c : GradeCtx) : IO (Array Finding) := do
  let some (ref, refIdx, refOut) := c.hiddenRef | return #[]
  let mut fs := #[]
  for ci in GradeCtx.moduleConstants ref refIdx do
    let n := ci.name
    unless n.components.contains `Hidden && (refOut.decls.any (·.name == n.toString)) do continue
    let some g := c.graded.find? n | continue
    unless c.partOf? n == some .appended do continue
    let same ← match ci, g with
      | .thmInfo a, .thmInfo b => pure (a.type == b.type)
      | .defnInfo a, .defnInfo b => do
        if a.type != b.type then pure false else
        let (x, y) := (← eraseProofs ref a.value, ← eraseProofs c.graded b.value)
        pure (x.isSome && x == y)
      | a, b => pure (a.type == b.type)
    unless same do
      let what := if ci matches .defnInfo _ then "defines" else "states"
      -- two strings that print alike say nothing: print the terms with every parenthesis and no
      -- notation, so the grouping shows (Phase 5, 43-02-ex2 with `infixl ==>`)
      let (mine, course) := (GradeCtx.ppType c.gradedOut n, GradeCtx.ppType refOut n)
      let (mine, course) ← if mine == course then
          pure (← ppGrouped c.graded g.type, ← ppGrouped ref ci.type) else pure (mine, course)
      -- a file whose task is to declare the notation the hidden checks read: the advice is about
      -- that notation, not "end it with your section"
      let advice := if declaresNotation c then notationAdvice
        else "Something in your file that stays in effect after it (a `macro_rules`, `notation`, `syntax`, instance, `attribute`, `open`, `variable` or `set_option`) changed how the course's checks are read; keep such code to new names of your own or end it with your section"
      fs := fs.push (Finding.mk' .hiddenChecks .fail
        s!"the hidden check `{n}` no longer {what} what the course wrote: after your file it reads `{mine}`, where the course has `{course}`. {advice}"
        (decl := some n.toString) (lesson := c.lessonOf? n))
  return fs

/-- A type mismatch whose two types print alike ("has type X … expected to have type X"). -/
def samePrinted (text : String) : Bool :=
  match text.splitOn "expected to have type" with
  | [a, b] =>
    let norm := fun (s : String) => " ".intercalate (((s.splitOn "\n").flatMap (·.splitOn " ")).filter (· != ""))
    match (a.splitOn "has type").getLast? with
    | some x => (a.splitOn "has type").length > 1 && norm (((norm x).dropSuffix " but it is").dropSuffix " but is").toString == norm b
    | none => false
  | _ => false

#guard samePrinted "type mismatch\n  h\nhas type\n  a ==> b ==> c : Prop\nbut is expected to have type\n  a ==> b ==> c : Prop"
#guard !samePrinted "type mismatch\n  h\nhas type\n  1 = 1 : Prop\nbut is expected to have type\n  2 = 2 : Prop"

def checkHidden : Check := fun c => do
  let mut fs := #[]
  -- an override the challenge records too is course text, not the learner's: Lean adds
  -- `@[implemented_by T.ctorIdx._impl]` to every inductive with two or more constructors
  -- (`genCtorIdx`), and the definition-body check already locks the supplied types
  let course := compiledOverrides c.challenge c.challengeIdx
  for (attr, n, impl) in compiledOverrides c.graded c.gradedIdx do
    if course.contains (attr, n, impl) && attr == "implemented_by" then continue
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
    else if declaresNotation c then notationAdvice
    else if c.req.learnerDefs.isEmpty && c.req.learnerStatements.isEmpty then
      "The hidden checks use your theorems exactly as the file states them; keep each statement and its binders as given"
    else "Your definitions do not yet behave as the exercise requires"
  for m in c.gradedOut.errors .appended do
    let d? := appendedDeclAt? c m.range.line
    -- a mutation probe that fails is a surviving mutant (check 17), not a hidden check
    if d?.any (isMutationProbe ·.name.toName) then continue
    if let some d := d? then
      if failed.contains d.name then continue
      failed := failed.push d.name
    let about := (d?.map fun d => s!" (`{d.name}`)").getD ""
    -- the kernel refused a proof the learner's code built: no statement was changed
    -- (open-44-05-hidden-kernel-wording request 2)
    let why := if m.text.startsWith "(kernel)" then
      "The kernel refused the proof this hidden check built with your code; a step your code produced does not hold"
      -- an elaborator that read the goal outside its local context (open-44-unknown-fvar-wording)
      else if (m.text.splitOn "unknown free variable").length > 1 then
        "Your elaborator built a term that mentions a variable from another local context; read the goal inside `withMainContext` (or the new goal's `withContext`)"
      -- the two statements print alike, so the trees differ (open-43-engine-requests §7)
      else if samePrinted m.text then
        "The two statements print the same, but Lean reads them as different terms: check the precedence and associativity your notation declares, and that it expands to the function itself"
      else why
    -- a failed hidden `#lint`: the whole report, one block per line, about names and docstrings,
    -- not about what a definition computes (open-46-lint-failure-message)
    if m.text.startsWith "-- Found " then
      let blocks := ((m.text.splitOn "/- ").map Text.trim).filter (!·.isEmpty)
      fs := fs.push (Finding.mk' .hiddenChecks .fail
        s!"a hidden `#lint` failed{about}: {"\n    ".intercalate blocks}\n    Mathlib's declaration linters report the declarations above; answer each report"
        (decl := d?.map (·.name)) (line := some m.range.line) (lesson := (d?.bind fun d => c.lessonOf? d.name.toName).orElse fun _ =>
          (c.req.lessonSpans.find? fun ((a, b), _) => a ≤ fragmentLine c m.range.line && fragmentLine c m.range.line ≤ b).map (·.2)))
      continue
    let fl := fragmentLine c m.range.line
    -- a hidden theorem about a statement the learner wrote: the statement is what falls short,
    -- said with the check's own `fail` message and no proof state (open-24-engine-messages §6)
    let stmtNames := c.req.learnerStatements.filterMap c.resolveInChallenge
    let aboutStatement := d?.bind fun d => (c.graded.find? d.name.toName).bind fun ci =>
      stmtNames.find? (ci.type.getUsedConstants.contains ·)
    -- a `#guard_msgs` pin: what Lean printed against what the course expects; the advice about
    -- statements and binders does not apply to it (chapter 05 gate)
    -- the course's own words for this check (`-- @msg` in the fragment), and for a `#guard a == b`
    -- what each side evaluated to (Phase 5)
    let msg? := (c.req.msgSpans.find? fun ((a, b), _) => a ≤ fl && fl ≤ b).map (·.2)
    let sides? := (guardSides? m.text).map fun (a, va, b, vb) => sidesText a va b vb
    let text := match guardMsgsDiff? m.text, guardExpr? m.text with
      | some (want, got), _ => s!"Lean printed `{got}` where the course expects `{want}`"
      | none, some e =>
        -- a `#guard` evaluates values, not statements: name the learner's declarations it reads
        -- instead of the advice about statements and binders (open-00-requests §5)
        let names := learnerNamesOn c m.range.line m.range.endLine
        let reads := if names.isEmpty then "" else
          s!" (it evaluates your {", ".intercalate (names.toList.map (s!"`{·}`"))})"
        match msg?, sides? with
        | some msg, some sd => s!"{msg} ({sd})"
        | some msg, none => msg
        | none, some sd => s!"{sd}{reads}"
        | none, none => s!"`{e}` is false for your answer{reads}"
      | none, none =>
        -- an `example : f x = v := rfl` in an item with no locked theorem (a function the
        -- learner writes): say what was compared, not the advice about statements (open-02 §2)
        match rflExpected? m.text, aboutStatement with
        | _, some st =>
          let first := Text.trim ((m.text.splitOn "\n").headD m.text)
          s!"your statement `{shortName st}` does not yet say what the exercise requires: {first}"
        | some stmt, none => if c.req.locked.isEmpty then s!"`{stmt}` failed: Lean computed a different value"
                       else s!"{oneLine m.text 400}. {why}"
        | none, none => s!"{oneLine m.text 400}. {why}"
    -- any other hidden check (a theorem, a `#guard_msgs` pin) with `-- @msg`: the course's words
    let text := match msg?, guardExpr? m.text with
      | some msg, none => msg
      | _, _ => text
    fs := fs.push (Finding.mk' .hiddenChecks .fail
      -- the fragment's line number means nothing to a learner, who cannot open it (open-01 §3)
      s!"a hidden check failed{about}: {text}"
      (decl := d?.map (·.name)) (line := some m.range.line)
      (lesson := (d?.bind fun d => c.lessonOf? d.name.toName).orElse (fun _ =>
        -- a command that is not a declaration (`#guard_msgs`, `#guard`): the `-- @lesson` tag
        -- above it in the fragment
        (c.req.lessonSpans.find? fun ((a, b), _) => a ≤ fl && fl ≤ b).map (·.2)) |>.orElse fun _ =>
        -- a declaration that could not be added (already declared) holds no range: use the
        -- `-- @lesson` of the hidden check the message names
        (c.req.lessons.find? fun (n, _) => (m.text.splitOn s!"`{n}`").length > 1).map (·.2)))
  fs := fs ++ (← hiddenDrift c)
  for n in hiddenTheorems c do
    if c.req.witness.any (nameMatches · n.toString) || failed.contains n.toString then continue
    fs := fs ++ (axiomFindings c .hiddenChecks n s!"the hidden check `{n}` is not proved: ").filter (·.status == .fail)
  if fs.isEmpty then
    fs := #[Finding.mk' .hiddenChecks .pass s!"hidden checks passed ({(hiddenTheorems c).size} theorems)"]
  return fs

end Grade
