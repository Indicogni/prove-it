-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Grade.Ctx
/-!
# Grade.Axioms
Check 9 (AUTHORING §8.5): each graded theorem's axiom closure, computed by walking terms in the
clean environment (`Common.axiomsOf`, never the olean's table), stays within the allow-list.
`sorryAx` reads "the proof still contains `sorry`"; native axioms are never allowed and are
named as such; any other axiom fails by exact name, so a forged name gains nothing. A theorem named
in `axioms_by_name` is held to its own allow-list (`allowedFor`).
`axiomFindings` is the same rule for witnesses (14), kills (15) and hidden theorems (16), each
reported under its own check. Owner: GRADE builder.
-/

namespace Grade
open Lean Common

/-- A declaration of the mutation probes (`<File>.Hidden.Mutation.…`, check 17), which are not
hidden checks: a probe that fails is a surviving mutant. -/
def isMutationProbe (n : Name) : Bool := (n.toString.splitOn ".Hidden.Mutation.").length > 1 || n.toString.startsWith "Hidden.Mutation."

/-- Theorems the appended part declares (hidden checks and appended witnesses). -/
def hiddenTheorems (c : GradeCtx) : Array Name :=
  (c.gradedOut.appendedDecls.filter (·.kind == "theorem")).filterMap fun d =>
    let n := d.name.toName
    if c.graded.contains n && !isMutationProbe n then some n else none

/-- Every theorem whose axioms are graded: locked, kills, witnesses and hidden theorems; for
`./prove ai-check` (role `ai-check`) also every other theorem of the file. -/
def gradedTheorems (c : GradeCtx) : Array Name :=
  let named := (c.req.locked ++ c.req.kills).filterMap c.resolveInChallenge ++
    c.req.witness.filterMap c.resolveWitness ++ hiddenTheorems c
  if c.req.role != "ai-check" then named else
  named ++ ((c.gradedOut.learnerDecls.filter (·.kind == "theorem")).map (·.name.toName)).filter
    fun n => c.graded.contains n && !named.contains n

/-- An allow-list as the learner reads it (the `bv_decide` entry named in words). -/
def allowedList (allowed : Array String) : String :=
  let names := allowed.filter (· != bvDecideCertificate)
  let base := if names.isEmpty then "none" else ", ".intercalate names.toList
  if allowed.contains bvDecideCertificate then s!"{base} and the theorem's own `bv_decide` certificate" else base

def axiomMessage (a : Name) (allowed : Array String) : String :=
  if a == ``sorryAx then "the proof still contains `sorry`"
  else if (a.toString.splitOn "._native.bv_decide.").length > 1 then
    -- a `bv_decide` certificate: the item asks for a kernel-only proof, or the certificate is
    -- another theorem's (open-23-engine-requests §3: it was named as `native_decide`)
    if allowed.contains bvDecideCertificate then
      s!"the proof uses a `bv_decide` certificate that belongs to another theorem (axiom `{a}`); only the certificate of the theorem itself is allowed here"
    else
      s!"the proof uses `bv_decide`, whose certificate check runs as compiled code (axiom `{a}`); this item asks for a proof the kernel checks alone"
  else if isNativeAxiom a then
    s!"the proof uses native code evaluation (`native_decide` or `decide +native`, axiom `{a}`), which trusts the compiler instead of the kernel; it is never allowed in graded work"
  else if a matches .str _ "<missing>" then
    -- `Common.missingConstName`; `Name.toString` writes it as `A.b.«<missing>»` (red-team round 2)
    s!"the proof depends on `{a.getPrefix}`, which cannot be found, so its axioms cannot be checked"
  else
    let list := allowedList allowed
    if a == ``Classical.choice then
      s!"the proof uses classical reasoning (axiom `Classical.choice`), which this exercise does not allow (allowed: {list}): `by_cases` on a proposition with no decision procedure, `Classical.em`, `Classical.byContradiction` and `by_contra` bring it in. Prove it constructively, by cases on the hypotheses you have"
    else
      s!"the proof depends on axiom `{a}`, which is not allowed here (allowed: {list}); prove the fact instead of assuming it"

/-- The last component of a name (`DeMorgan.not_or_join` gives `not_or_join`). -/
def shortName (n : Name) : String := match n with
  | .str _ s => s
  | _ => n.toString

/-- The declarations of `Graded.lean` whose own body holds `sorry`, among those `n` reaches
(proofs included), by user-facing name. -/
def sorrySources (c : GradeCtx) (n : Name) : Array Name := Id.run do
  let mut out := #[]
  for m in reach c.graded c.gradedIdx #[n] (proofs := true) do
    let body := match c.graded.find? m with
      | some (.defnInfo d) => some d.value
      | some (.thmInfo t) => some t.value
      | some (.opaqueInfo o) => some o.value
      | _ => none
    if (body.map (·.getUsedConstants.contains ``sorryAx)).getD false then
      let u := userDecl m
      unless out.contains u do out := out.push u
  return out

/-- The axioms theorem `n` may use: its `axioms_by_name` entry, else the item's allow-list. -/
def allowedFor (c : GradeCtx) (n : Name) : Array String :=
  match c.req.axiomsByName.find? fun (h, _) => nameMatches h (privateToUserName n).toString with
  | some (_, a) => a
  | none => c.req.allowedAxioms

/-- Did Lean report an error inside declaration `n`? Its `sorry` then comes from error recovery,
not from the learner (open-03-witness-message, open-10-engine-requests §5.9, CP2 §15). -/
def hasError (w : WorkerOutput) (n : Name) : Bool :=
  match (w.decls.find? (·.name == (userDecl n).toString)).bind (·.range) with
  | some r => w.messages.any fun m => m.severity == "error" && r.line ≤ m.range.line && m.range.line ≤ r.endLine
  | none => false

/-- The declaration of `Graded.lean` that brings `Classical.choice` into `n` when `n`'s own proof
does not: one `n` uses directly whose closure holds it, and whose own proof uses no other such
declaration of the file. `none` when `n`'s own steps (or a library lemma it names) bring it in. -/
partial def classicalVia (c : GradeCtx) (n : Name) (fuel : Nat := 20) : Option Name := do
  let body ← match c.graded.find? n with
    | some (.thmInfo t) => some t.value
    | some (.defnInfo d) => some d.value
    | _ => none
  let used := body.getUsedConstants
  let classical := fun (k : Name) => (axiomsOf c.graded k).contains ``Classical.choice
  -- a library constant that brings it in: `n`'s own step, not a helper's
  if used.any fun k => !c.inGraded k && classical k then none
  let h ← used.find? fun k => c.inGraded k && userDecl k != userDecl n && classical k
  if fuel == 0 then return userDecl h
  return (classicalVia c (userDecl h) (fuel - 1)).getD (userDecl h)

/-- Check 9's rule for one theorem, reported under `check`. `what` names the theorem's role in a
failure (`""` for a locked theorem); `passWhat` in a pass. A theorem that does not exist is left to
the check that looks it up (statement lock, witnesses, kills). A `sorry` that sits in another
declaration (a helper) is reported there, with its line (red-team round 2). -/
def axiomFindings (c : GradeCtx) (check : CheckId) (n : Name) (what : String := "")
    (passWhat : String := "") : Array Finding :=
  if !c.graded.contains n then #[] else
  let line := lineOf c.gradedOut n
  let allowed := allowedFor c n
  let bad := (axiomsOf c.graded n).filter fun a => !axiomAllowed allowed n.toString a.toString
  if bad.isEmpty then
    #[Finding.mk' check .pass s!"{passWhat}axioms within the allow-list" (decl := n.toString) (line := line)]
  else
  -- a `sorry` in `n` itself when Lean reported an error inside it is the one error recovery put
  -- there, not one the learner wrote (policy-engine capstone review: a failed `decide` in a witness
  -- read "the proof still contains `sorry`")
  let own := fun (a : Name) => if a == ``sorryAx && hasError c.gradedOut n
    then s!"`{shortName n}` has an error (see above); Lean put a `sorry` in place of the proof that fails, so there is no `sorry` of yours to look for"
    else axiomMessage a allowed
  bad.map fun a =>
    -- `Classical.choice` that only reaches `n` through a declaration of the file (a helper or a
    -- locked theorem whose proof brings it in): name that declaration and its line, and no
    -- remediation lesson, which would blame tactics `n` does not use (Phase 5: the witness line of
    -- CP1 blamed `by_cases` for an `omega` in the theorem it uses)
    if let some h := (if a == ``Classical.choice then classicalVia c n else none) then
      let hl := lineOf c.gradedOut h
      Finding.mk' check .fail
        s!"{what}`{shortName n}` uses `{shortName h}`{(hl.map (s!" (line {·})")).getD ""}, whose proof brings in classical reasoning (axiom `Classical.choice`), which this exercise does not allow (allowed: {allowedList allowed}); prove `{shortName h}` constructively"
        (decl := n.toString) (line := line)
    else
    let srcs := if a == ``sorryAx then sorrySources c n else #[]
    let other := srcs.filter (· != userDecl n)
    match other[0]? with
    | some h =>
      if srcs.contains (userDecl n) then
        Finding.mk' check .fail (what ++ own a) (decl := n.toString)
          (line := line) (lesson := c.lessonOf? n)
      else
        let hl := lineOf c.gradedOut h
        let at_ := (hl.map (s!" (line {·})")).getD ""
        let msg := if hasError c.gradedOut h then s!"not checked: `{shortName h}`{at_} has an error (see above), and `{shortName n}` uses it"
          else s!"`{shortName h}`{at_} still contains `sorry`, and `{shortName n}` uses it"
        Finding.mk' check .fail s!"{what}{msg}"
          (decl := h.toString) (line := hl.orElse fun _ => line) (lesson := c.lessonOf? n)
    | none => Finding.mk' check .fail (what ++ own a) (decl := n.toString)
        (line := line) (lesson := c.lessonOf? n)

/-- The axiom rows of the report: every graded theorem that `Graded.lean` declares (a locked
theorem the learner renamed has no row: the statement lock names it, red-team round 2). -/
def axiomRows (c : GradeCtx) : Array AxiomRow :=
  ((gradedTheorems c).filter fun n => c.graded.contains n && !c.isExempt n).map fun n =>
    { decl := n.toString, axioms := (axiomsOf c.graded n).map toString }

/-- Check 9 on the locked theorems (kills, witnesses and hidden theorems: checks 15, 14, 16). -/
def checkAxioms : Check := fun c =>
  return ((c.req.locked.filterMap c.resolveInChallenge).filter (!c.isExempt ·)).flatMap (axiomFindings c .axioms)

end Grade
