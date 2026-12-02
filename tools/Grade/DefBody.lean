-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Grade.Ctx
import Grade.Statement
/-!
# Grade.DefBody
Check 8, definition bodies (the E1 fix, AUTHORING §8.5): for every constant reachable from a locked
statement, kills theorem or witness through declarations of the challenge module (including
auxiliary declarations reached through values: matchers, `brecOn` helpers), stopping at `Init`,
`Std` and `Mathlib` constants, the learner's `ConstantInfo` equals the challenge's: same kind and
type always; same value (and safety) for definitions and opaques; same constructors and parameter
counts for inductives. Theorems are compared by type only (proof irrelevance; kernel replay checked
their values), and theorem values are not followed, so an honest `@[simp]` helper never fails
this. `learner_defs` keep their type but are exempt from the value comparison. The locked
theorems themselves are the statement lock's job. Owner: GRADE builder.
-/

namespace Grade
open Lean Common

def kindName : ConstantInfo → String
  | .thmInfo _ => "theorem" | .defnInfo _ => "definition" | .axiomInfo _ => "axiom"
  | .opaqueInfo _ => "opaque definition" | .inductInfo _ => "inductive type"
  | .ctorInfo _ => "constructor" | .recInfo _ => "recursor" | .quotInfo _ => "quotient"

/-- Why the learner's constant `b` differs from the challenge's `a`; `none` when it does not.
`exempt`: a `learner_defs` name, whose value is the learner's to write. `ctorsSame`: for an
inductive, whether its constructors have the same types in both files. -/
def infoDiff (exempt : Bool) (a b : ConstantInfo) (ctorsSame := true) : Option String :=
  if kindName a != kindName b then some s!"it is now a {kindName b}, but the original is a {kindName a}"
  else if a.levelParams != b.levelParams then some "its universe parameters changed"
  else if a.type != b.type then some "its type changed"
  else match a, b with
    | .defnInfo x, .defnInfo y =>
      if exempt || (x.value == y.value && x.safety == y.safety) then none else some "its body changed"
    | .opaqueInfo x, .opaqueInfo y =>
      if exempt || (x.value == y.value && x.isUnsafe == y.isUnsafe) then none else some "its body changed"
    | .inductInfo x, .inductInfo y =>
      if x.numParams == y.numParams && x.numIndices == y.numIndices && x.ctors == y.ctors &&
         x.all == y.all && x.isUnsafe == y.isUnsafe && ctorsSame then none else some "its constructors changed"
    | .ctorInfo x, .ctorInfo y =>
      if x.numParams == y.numParams && x.numFields == y.numFields && x.induct == y.induct &&
         x.cidx == y.cidx then none else some "its constructor changed"
    | .axiomInfo x, .axiomInfo y => if x.isUnsafe == y.isUnsafe then none else some "it changed"
    | _, _ => none

/-- The statements whose closure is compared: locked and kills theorems of the challenge, and
witnesses (in the challenge, or only in the appended part, then entered through their types). -/
def e1Roots (c : GradeCtx) : Array Name × Array Name :=
  let thms := (c.req.locked ++ c.req.kills ++ c.req.witness).filterMap c.resolveInChallenge
  let appended := (c.req.witness.filter (c.resolveInChallenge · |>.isNone)).filterMap c.resolveWitness
  let extra := appended.flatMap fun w => ((c.graded.find? w).map (·.type.getUsedConstants)).getD #[]
  (thms, thms ++ extra)

/-- Constants Lean generates for an inductive `t`: constructors, recursors, `casesOn`, `noConfusion`,
`injEq`, structure projections. Once `t` is reported they add nothing. -/
def generatedFor (t : Name) (n : Name) (ci : ConstantInfo) : Bool :=
  let rec body : Expr → Expr | .lam _ _ b _ => body b | e => e
  t.isPrefixOf n && t != n && ((match ci with | .ctorInfo _ | .recInfo _ => true | _ => false) ||
    (match n with | .str _ s => ["casesOn", "recOn", "below", "brecOn", "noConfusion", "noConfusionType",
        "ctorIdx", "injEq", "inj", "sizeOf_spec"].contains s | _ => false) ||
    (match ci with | .defnInfo d => (body d.value matches .proj ..) | _ => false))

/-- `e` with every proof in it replaced by one placeholder, read in `env`; `none` when it cannot
be read. Two bodies that differ only in proofs are the same definition (proof irrelevance): a
`decreasing_by` proved by `sorry` is inlined, a real one becomes an auxiliary theorem
(open-09-engine-requests §1). -/
def eraseProofs (env : Environment) (e : Expr) : IO (Option Expr) := do
  try
    let ctx : Core.Context := { fileName := "<grader>", fileMap := default, maxHeartbeats := 0 }
    let x : MetaM Expr := Meta.transform e (pre := fun t => do
      if ← (try Meta.isProof t catch _ => pure false) then return .done (.const `_proof []) else return .continue)
    let (r, _) ← (x.run' {} {}).toIO ctx { env }
    return some r
  catch _ => return none

def checkDefBodies : Check := fun c => do
  let (thms, roots) := e1Roots c
  let reached := (reach c.challenge c.challengeIdx roots).filter fun n =>
    c.inChallenge n && !thms.contains n
  -- inductives first, so that the constants generated for a changed one are not reported again
  let reached := reached.filter (c.challenge.find? · matches some (.inductInfo _)) ++
    reached.filter (!c.challenge.find? · matches some (.inductInfo _))
  let ctorsSame (k : List Name) := k.all fun n =>
    ((c.challenge.find? n).map (·.type)) == ((c.graded.find? n).map (·.type))
  if let some p := reached.find? isPrivateName then
    let u := privateToUserName p
    return #[Finding.mk' .definitionBodies .fail
      s!"{privateMessage} (`{u}` is private, and the locked statements use it)" (decl := u.toString)
      (line := lineOf c.gradedOut p)]
  -- the learner writes the bodies of `learner_defs` and `learner_statements` (a statement is a
  -- `def … : Prop`), never their types
  let exempt (n : Name) := (c.req.learnerDefs ++ c.req.learnerStatements).any (nameMatches · n.toString)
  let defChanges := learnerDefChanges c
  let mut fs := #[]
  let mut reported : NameSet := {}
  for n in reached do
    let u := userDecl n
    let some a := c.challenge.find? n | continue
    if reported.contains u || reported.toList.any (generatedFor · n a) then continue
    let why? : Option String := match c.graded.find? n with
      | none => some "it is missing from your file"
      | some b => if !c.inGraded n then some "it is not declared in your file" else
        infoDiff (exempt n) a b (match a with | .inductInfo i => ctorsSame i.ctors | _ => true)
    -- a body that differs only in its proofs is the same definition
    let why? ← match why?, a, c.graded.find? n with
      | some "its body changed", .defnInfo x, some (.defnInfo y) => do
        let (ex, ey) := (← eraseProofs c.challenge x.value, ← eraseProofs c.graded y.value)
        pure (if ex.isSome && ex == ey then none else why?)
      | w, _, _ => pure w
    if let some (_, msg) := defChanges.find? (·.1 == n) then
      -- a learner's own definition with another type: name it as theirs (red-team round 3)
      reported := reported.insert u
      fs := fs.push <| Finding.mk' .definitionBodies .fail msg (decl := u.toString)
        (line := lineOf c.gradedOut u) (lesson := c.lessonOf? u)
    else if let some why := why? then
      reported := reported.insert u
      let kind := ((c.challenge.find? u).map kindName).getD (kindName a)
      fs := fs.push <| Finding.mk' .definitionBodies .fail
        s!"`{u}` is not the {kind} the exercise supplied: {why}. The locked statements use it, so it must stay exactly as given; restore it from the original file"
        (decl := u.toString) (line := lineOf c.gradedOut u) (lesson := c.lessonOf? u)
  if fs.isEmpty then
    fs := #[Finding.mk' .definitionBodies .pass
      s!"every supplied declaration the statements use is unchanged ({reached.size} compared)"]
  return fs

end Grade
