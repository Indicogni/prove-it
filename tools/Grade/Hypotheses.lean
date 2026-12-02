-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Grade.Ctx
/-!
# Grade.Hypotheses
Check 13 (AUTHORING §8.5, §7.8 `hypotheses`): for a learner, an unused hypothesis of a locked
theorem is advice (`Status.advice`); for `role = "reference"` it fails. Decided on the proof term
after removing dead `have`/`let` bindings (so `have _ := h` does not count as a use): a
hypothesis is a binder whose type is a proposition, and it is used when the body or a later
binder's type mentions it. Theorems whose proof still has `sorry` get no advice, and theorems
named in the `hypotheses` table's `off` list are skipped. For `role = "ai-check"` a locked name the
challenge lacks (`ai-check` without a contract locks the file's own theorems) is read from
`Graded.lean`, and the advice names the vacuity it may point to (lesson 12-02).
Owner: GRADE builder.
-/

namespace Grade
open Lean Meta Common

/-- Remove `let`/`have` bindings whose variable the body never uses, innermost first. -/
def dropDeadLets (e : Expr) : CoreM Expr :=
  Core.transform e (post := fun e => return match e with
    | .letE _ _ _ b _ => if b.hasLooseBVar 0 then .done e else .done (b.lowerLooseBVars 1 1)
    | _ => .done e)

def runMeta {α : Type} (env : Environment) (x : MetaM α) : IO α := do
  let ctx : Core.Context := { fileName := "<grader>", fileMap := default, maxHeartbeats := 0 }
  let (a, _) ← (x.run' {} {}).toIO ctx { env }
  return a

/-- The number of hypotheses (proposition binders) of theorem `n`'s statement. -/
def hypothesisCount (env : Environment) (n : Name) : IO Nat := do
  let some ci := env.find? n | return 0
  runMeta env do
    forallTelescope ci.type fun xs _ => xs.foldlM (fun k x => do
      let d ← x.fvarId!.getDecl
      return if !d.binderInfo.isInstImplicit && (← isProp d.type) then k + 1 else k) 0

/-- The names of the hypotheses of theorem `n` that its proof does not use. -/
def unusedHypotheses (env : Environment) (n : Name) : IO (Array String) := do
  let some (.thmInfo t) := env.find? n | return #[]
  runMeta env do
    let value ← dropDeadLets t.value
    lambdaBoundedTelescope value t.type.getForallBinderNames.length fun xs body => do
      let mut out := #[]
      for h : i in [0:xs.size] do
        let x := xs[i]
        let d ← x.fvarId!.getDecl
        if d.binderInfo.isInstImplicit || !(← isProp d.type) then continue
        let laterUse ← (xs.extract (i + 1) xs.size).anyM fun y => return (← y.fvarId!.getType).containsFVar x.fvarId!
        unless body.containsFVar x.fvarId! || laterUse do
          out := out.push d.userName.eraseMacroScopes.toString
      return out

def checkHypotheses : Check := fun c => do
  unless c.req.hypothesesAllUsed do
    return #[Finding.mk' .hypothesesUsed .skipped "this item does not ask for every hypothesis to be used"]
  let reference := c.req.role == "reference"
  let aiCheck := c.req.role == "ai-check"
  -- the statement a locked name is read from: the challenge's, or for `ai-check` without a
  -- contract the file's own (it is the only statement there is)
  let resolve := fun name => c.resolveInChallenge name <|> (if aiCheck then c.resolveInGraded name else none)
  let stmtEnv := fun n => if c.challenge.contains n then c.challenge else c.graded
  let mut fs := #[]
  for name in c.req.locked do
    -- `hypotheses = { off = [...] }`: these theorems keep a hypothesis unused on purpose
    if c.req.hypothesesOff.contains name || c.req.exempt.contains name then continue
    let some n := resolve name | continue
    if !c.graded.contains n || (axiomsOf c.graded n).contains ``sorryAx then continue
    -- nothing to walk for a statement with no hypothesis; a term too deep to walk is a limit of
    -- the check, said as such (open-11-gate-requests §2)
    if (← hypothesisCount (stmtEnv n) n) == 0 then continue
    let unused ← try unusedHypotheses c.graded n catch _ =>
      fs := fs.push (Finding.mk' .hypothesesUsed .skipped s!"the proof term of `{name}` is too deep to inspect for unused hypotheses")
      pure #[]
    for h in unused do
      let msg := if reference then
          s!"the reference proof of `{name}` does not use hypothesis `{h}`; drop it from the statement or use it (AUTHORING §7.8)"
        else if aiCheck then
          s!"unused hypothesis `{h}` in `{name}`: the proof never needs it, so the other hypotheses may contradict each other and make the theorem vacuous; look for a witness that satisfies them all (lesson 12-02)"
        else s!"your proof of `{name}` did not use hypothesis `{h}`; that is fine if your proof is right, but check whether the statement needed it"
      fs := fs.push (Finding.mk' .hypothesesUsed (if reference then .fail else .advice) msg
        (decl := name) (line := lineOf c.gradedOut n))
  -- a statement with no hypothesis gives the check nothing to inspect (open-00-requests §5)
  let counts ← (c.req.locked.filterMap resolve).mapM fun n => hypothesisCount (stmtEnv n) n
  if fs.isEmpty && counts.all (· == 0) then
    return #[Finding.mk' .hypothesesUsed .skipped "no locked statement has a hypothesis"]
  -- a closed proof (`decide`'s, a lemma applied as a whole) binds no hypothesis, so nothing says
  -- whether it is used (open-00-requests §5, round-1 extension)
  let closed := c.req.locked.filter fun name => match resolve name >>= c.graded.find? with
    | some (.thmInfo t) => t.value.getNumHeadLambdas < t.type.getForallBinderNames.length
    | _ => false
  if fs.isEmpty && !closed.isEmpty then
    return #[Finding.mk' .hypothesesUsed .skipped s!"the proof of `{closed[0]!}` is a closed term, so there is no use of a hypothesis to read"]
  if fs.isEmpty then
    -- each theorem of the `off` list with the hypotheses it keeps unused, named (open-04-engine-messages §2)
    let mut kept : Array String := #[]
    for name in c.req.hypothesesOff do
      let some n := c.resolveInChallenge name | continue
      let us ← if c.graded.contains n then unusedHypotheses c.graded n else pure #[]
      kept := kept.push (if us.isEmpty then s!"`{name}`" else
        s!"`{name}` ({", ".intercalate (us.toList.map (s!"`{·}`"))})")
    let list := match kept.toList.reverse with
      | [] => ""
      | [a] => a
      | last :: rest => s!"{", ".intercalate rest.reverse} and {last}"
    let except := if kept.isEmpty then "" else s!" (except in {list}, kept unused on purpose)"
    fs := #[Finding.mk' .hypothesesUsed .pass s!"every hypothesis used{except}"]
  return fs

end Grade
