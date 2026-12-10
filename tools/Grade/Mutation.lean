-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Grade.Ctx
import Grade.DefBody
import Grade.Witness
/-!
# Grade.Mutation
Check 17 (AUTHORING §8.5, §8.8): the learner's statement is false on every hand mutant and every
killable systematic mutant over the hidden inputs. The CLI appended each mutant to `Graded.lean`
(and to `Challenge.lean`, course text only) together with a kill probe `kill_<m> : ¬ spec m`
proved by `decide` (`Prove.Mutation`); this check reads the verdicts in the clean environment:

* each mutant's definition equals the challenge's (a learner declaration that shadows a name the
  mutant's body uses would change the mutant, so it fails here instead of passing);
* each kill probe is a theorem whose type is exactly `¬ spec m`, whose axioms are within the
  allow-list (no `sorry`) and whose proof elaborated without an error: then the kernel has
  checked that the statement rejects that mutant. Otherwise the mutant survived.

Feedback names a hand mutant by its `WHAT.md` line and lesson, and a systematic survivor only by
the definition it touched (§5.1). A statement that `decide` cannot evaluate on the inputs, or that
the probe cannot apply to an input (not of the shape `∀ x, …`), is said as such, not as a
survivor: only `decide` finding the statement true for a mutant is a survivor. Owner: GRADE builder.
-/

namespace Grade
open Lean Common

/-- Error texts of a kill probe that mean "could not evaluate", not "the mutant survived". -/
def evalProblemText (t : String) : Bool :=
  ["failed to reduce to true/false", "failed to synthesize", "maximum recursion depth",
   "Decidable", "(deterministic) timeout", "maximum number of heartbeats"].any fun p => (t.splitOn p).length > 1

/-- Error text of a kill probe whose `decide` ran and found the statement true for the mutant:
the one error that means "the mutant survived". Any other error (`h x` is not a function
application, a type mismatch) means the statement is not in the shape the probes apply
(regression red team 2: `f = fun n => …` was reported as accepting every wrong version). -/
def survivedText (t : String) : Bool :=
  (t.splitOn "proved that the proposition").length > 1 && (t.splitOn "is false").length > 1

#guard survivedText "Tactic `decide` proved that the proposition\n  ¬∀ (x : Nat), x ∈ inputs → hm3 x ≤ 10\nis false"
#guard !survivedText "Function expected at\n  h\nbut this term has type\n  spec hm1"

/-- The errors of the appended part inside declaration `n`. -/
def appendedErrorsIn (c : GradeCtx) (n : Name) : Array WMessage :=
  (c.gradedOut.errors .appended).filter fun m =>
    (appendedDeclAt? c m.range.line).any (·.name == (privateToUserName n).toString)

/-- Is `n` an auxiliary matcher (`Alerts.alerts.match_1`)? -/
def isMatcherName (n : Name) : Bool := match n with
  | .str _ s => s.startsWith "match_"
  | _ => false

/-- The same mutant in both files up to the names of the matchers its `match` reuses: Lean reuses
an existing matcher of the same shape, the learner's in their file and a fresh one in the
challenge, so the names differ while the matchers are the same (open-CP2-requests §3). Each pair
of matchers, in order of use, must have the same type and value. -/
def sameUpToMatchers (c : GradeCtx) (a b : ConstantInfo) : Bool :=
  let canon := fun (e : Expr) => e.replace fun x => match x with
    | .const n ls => if isMatcherName n then some (.const `_matcher ls) else none
    | _ => none
  let ms := fun (e : Expr) => e.getUsedConstants.filter isMatcherName
  match a.value? (allowOpaque := true), b.value? (allowOpaque := true) with
  | some va, some vb =>
    a.type == b.type && canon va == canon vb && (ms va).size == (ms vb).size &&
    ((ms va).zip (ms vb)).all fun (x, y) => match c.challenge.find? x, c.graded.find? y with
      | some cx, some cy => cx.type == cy.type && ((cx.value? (allowOpaque := true)).map canon) == ((cy.value? (allowOpaque := true)).map canon)
      | _, _ => false
  | _, _ => false

def checkMutation : Check := fun c => do
  let mut fs : Array Finding := c.req.mutationProblems.map (Finding.mk' .mutation .fail ·)
  let spec := c.req.mutationSpec.toName
  let short := (c.req.mutationSpec.splitOn ".").getLastD c.req.mutationSpec
  let impl := c.req.mutationImpl
  let some specCi := c.graded.find? spec
    | return fs.push (Finding.mk' .mutation .fail
        s!"no statement named `{short}` was found in your file, so it could not be checked against wrong versions of `{impl}`")
  if (specCi.value? (allowOpaque := true)).any (·.getUsedConstants.contains ``sorryAx) then
    return fs.push (Finding.mk' .mutation .skipped s!"`{short}` still has `sorry`; it is checked against wrong versions of `{impl}` once you write it")
  let line := lineOf c.gradedOut spec
  let allowed := c.req.allowedAxioms
  let lvls := specCi.levelParams.map mkLevelParam
  let mut handSurvivors : Array MutantRow := #[]
  let mut systematic := 0
  let mut sysSurvivors := 0
  let mut evalErr : Option String := none
  let mut shapeErr : Option String := none
  -- a statement that never mentions the function (`fun _ => True`) accepts every version of it:
  -- its probes fail to apply it, but what it lacks is content, not shape
  let ignoresImpl := match specCi.value? (allowOpaque := true) with
    | some (.lam _ _ b _) => !b.hasLooseBVars
    | _ => false
  -- a `match` that gives a `Prop` (`match fz x.1 x.2 with | none => … | some v => …`) has no
  -- `Decidable` instance either, and has no inner quantifier to blame (reflect capstone review)
  let usesMatch := match specCi.value? (allowOpaque := true) with
    | some v => (v.find? fun e => match e with
        | .const n _ => (n.toString.splitOn ".match_").length > 1
        | _ => false).isSome
    | none => false
  for m in c.req.mutants do
    unless m.hand do systematic := systematic + 1
    let mn := m.name.toName
    let kn := m.kill.toName
    -- the mutant is the course's: a learner declaration that a name in its body now means fails it
    match c.challenge.find? mn, c.graded.find? mn with
    | some a, some b =>
      if (infoDiff false a b).isSome && !sameUpToMatchers c a b then
        fs := fs.push (Finding.mk' .mutation .fail
          s!"the course's wrong versions of `{impl}` do not mean the same in your file: one of your declarations takes the name of something their code uses; rename it")
        continue
    | _, _ =>
      fs := fs.push (Finding.mk' .mutation .fail
        "the course's mutation checks did not run: something in your file stopped Lean before the end (an open comment, `#exit` or an error)")
      break
    let expected := mkApp (mkConst ``Not) (mkApp (mkConst spec lvls) (mkConst mn))
    let errs := appendedErrorsIn c kn
    let killed := match c.graded.find? kn with
      | some (.thmInfo t) => t.type == expected && errs.isEmpty &&
          (axiomsOf c.graded kn).all fun a => allowed.contains a.toString
      | _ => false
    unless killed do
      if let some e := errs.find? (evalProblemText ·.text) then
        if evalErr.isNone then evalErr := some (oneLine e.text 300)
      else if let some e := (errs.filter fun _ => !ignoresImpl).find? (!survivedText ·.text) then
        if shapeErr.isNone then shapeErr := some (oneLine e.text 300)
      else if m.hand then handSurvivors := handSurvivors.push m
      else sysSurvivors := sysSurvivors + 1
  if let some e := evalErr then
    -- the grader's own names in Lean's text (`hm1`, `inputs`) mean nothing to a learner (CP2 §12c)
    let undecidable := (e.splitOn "failed to synthesize").length > 1 && (e.splitOn "Decidable").length > 1
    let why := if undecidable && usesMatch then
        "Lean has no way to decide it on a concrete input; a `match` whose cases are statements has no decision procedure, so write each case as a clause of its own (`fz … = none ↔ …`, and `∀ v ∈ fz …, …` for the value inside `some`)"
      else if undecidable then
        "Lean has no way to decide it on a concrete input; an inner `∀ x : T` or `∃ x : T` ranges over every value of `T`, so bound it by a list (`∀ x ∈ ys, …`)"
      else e
    fs := fs.push (Finding.mk' .mutation .fail
      s!"`{short}` could not be decided on the course's inputs, so it was not checked against wrong versions of `{impl}`: {why}. Keep it decidable: no `∃` or `∀` over an unbounded range inside it, and no definition by well-founded recursion"
      (decl := some short) (line := line))
  if let some e := shapeErr then
    fs := fs.push (Finding.mk' .mutation .fail
      s!"`{short}` could not be checked against wrong versions of `{impl}`: the course applies it to each test input `x`, and Lean could not ({e}). Keep the shape `∀ x, …` with a decidable statement about `f x` (an equation between functions, such as `f = fun x => …`, cannot be tested this way)"
      (decl := some short) (line := line))
  for m in handSurvivors do
    fs := fs.push (Finding.mk' .mutation .fail
      s!"`{short}` still accepts a wrong version of `{impl}`: {m.what}" (decl := some short) (line := line) (lesson := m.lesson))
  if sysSurvivors > 0 then
    fs := fs.push (Finding.mk' .mutation .fail
      s!"`{short}` still accepts {sysSurvivors} wrong version{if sysSurvivors == 1 then "" else "s"} of `{impl}` that the course made by small changes to its code; say more about the result it must give"
      (decl := some short) (line := line))
  if fs.isEmpty then
    let hand := c.req.mutants.size - systematic
    fs := #[Finding.mk' .mutation .pass
      s!"`{short}` rules out every wrong version of `{impl}` the course tried ({hand} written by hand, {systematic} systematic)"]
  return fs

end Grade
