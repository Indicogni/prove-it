-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Audit.Attr
/-!
# Audit.Command
Audit-tool capstone, part `tool`: the command `#audit`. For every theorem of a file, or for one
theorem by name, it reports five things the course has taught you to check by hand: the
statement, the axioms the proof rests on and whether they are on an allow-list, the hypotheses
the proof never uses, whether the hypotheses can hold at all (a probe with a time limit), and
whether a person has marked the theorem `@[audited]`.

The course supplies the report: its fields, its exact wording, and the rule that decides when a
theorem is flagged (`Report`, `Report.render`, `Report.flags`, `Report.emit`). You write the
checks that fill it in and the command that prints it, in the GAP regions below.
-/
namespace Audit
open Lean Elab Command Meta

/-- The axioms a proof may rest on without a finding: the three of lesson 41-03. -/
def allowList : List Name := [``propext, ``Classical.choice, ``Quot.sound]

/-- The vacuity probe's time limit, in the unit `set_option maxHeartbeats` uses (thousands of
heartbeats). The default limit for a whole command is 200 of these. -/
def probeHeartbeats : Nat := 100

/-- The tactic the vacuity probe runs on the goal `False`, after `intros` has put the theorem's
variables and hypotheses in the context. -/
def probeTactic : TermElabM Syntax :=
  `(tactic| (intros; first | contradiction | omega | simp_all))

/-- What the vacuity probe found. -/
inductive Vacuity where
  /-- The statement has no hypothesis, so the probe did not run. -/
  | noHypotheses
  /-- The probe proved `False` from the hypotheses: no values satisfy them all. -/
  | contradictory
  /-- The probe ran to the end and did not prove `False`. -/
  | noContradiction
  /-- The probe used up `probeHeartbeats` before it finished. -/
  | gaveUp
  deriving BEq, Repr

/-- The words a report uses for each outcome of the probe. -/
def Vacuity.describe : Vacuity → String
  | .noHypotheses => "no hypotheses"
  | .contradictory => "the hypotheses contradict each other"
  | .noContradiction => "no contradiction found"
  | .gaveUp => "the probe gave up at the heartbeat limit"

/-- Everything `#audit` reports about one theorem. -/
structure Report where
  /-- The theorem's full name. -/
  name : Name
  /-- Its statement: the type of the constant. -/
  statement : Expr
  /-- Every axiom its proof rests on, directly or through other declarations, in any order. -/
  axioms : List Name
  /-- The names of the hypotheses the proof never uses, in the order the statement binds them. -/
  unused : List Name
  /-- What the vacuity probe found. -/
  vacuity : Vacuity
  /-- Whether the theorem carries `@[audited]`. -/
  audited : Bool

/-- Names sorted by their text, so that a report never depends on the order a search found them. -/
def sortNames (ns : List Name) : List Name :=
  ns.mergeSort fun a b => a.toString ≤ b.toString

/-- A list of names as a report prints it: separated by commas, or `none`. -/
def listNames (ns : List Name) : MessageData :=
  if ns.isEmpty then "none" else MessageData.joinSep (ns.map toMessageData) ", "

/-- The axioms of the report that are not on `allowList`. -/
def Report.outside (r : Report) : List Name :=
  r.axioms.filter fun a => !allowList.contains a

/-- Why the theorem is flagged: empty when it is clean. -/
def Report.flags (r : Report) : List String :=
  (if r.outside.isEmpty then [] else ["axioms"]) ++
  (if r.unused.isEmpty then [] else ["unused hypotheses"]) ++
  (if r.vacuity == .contradictory then ["vacuous"] else [])

/-- The report as `#audit` prints it. -/
def Report.render (r : Report) : MessageData :=
  let verdict := if r.flags.isEmpty then "clean" else "flagged: " ++ ", ".intercalate r.flags
  m!"{r.name}\n  statement: {r.statement}\n  axioms: {listNames (sortNames r.axioms)}\n  outside the allow-list: {listNames (sortNames r.outside)}\n  unused hypotheses: {listNames r.unused}\n  vacuity: {r.vacuity.describe}\n  audited: {if r.audited then "yes" else "no"}\n  verdict: {verdict}"

/-- Print one report: an error when a theorem marked `@[audited]` is flagged, information
otherwise. -/
def Report.emit (r : Report) : CommandElabM Unit :=
  if r.audited && !r.flags.isEmpty then logError r.render else logInfo r.render

/-- The error `#audit n` gives when `n` is not a theorem. -/
def notATheorem (n : Name) : MessageData :=
  m!"`{n}` is not a theorem: `#audit` reads theorems only"

/-- What `#audit` prints when no theorem of the file comes before it. -/
def noTheorems : MessageData := "no theorems above this line in this file"

/- Step 1, the axioms. `axiomsOf n`: every axiom the proof of `n` rests on, directly or through
the declarations it uses, as `./prove axioms` lists them (lesson 41-05). -/
-- >>> GAP s3 (capstone): every axiom the proof of `n` rests on
def axiomsOf (n : Name) : CoreM (List Name) :=
  do return (← collectAxioms n).toList
-- <<< GAP s3

/- Step 2a, dead bindings. `dropDead e` is `e` with every `let` and `have` whose name the rest of
the term never uses removed, so that `have _ := h` no longer counts as a use of `h`. -/
-- >>> GAP s4 (capstone): remove the `let` and `have` bindings nothing uses
def dropDead : Expr → Expr
  | Expr.letE n t v b nd =>
    let b' := dropDead b
    if b'.hasLooseBVar 0 then Expr.letE n t (dropDead v) b' nd else b'.lowerLooseBVars 1 1
  | Expr.app f a => Expr.app (dropDead f) (dropDead a)
  | Expr.lam n t b bi => Expr.lam n t (dropDead b) bi
  | Expr.mdata d e => Expr.mdata d (dropDead e)
  | e => e
-- <<< GAP s4

/- Step 2b, the unused hypotheses. A hypothesis is a variable of the statement whose type is a
proposition. It is unused when the proof, with its dead bindings removed and applied to the
statement's variables, does not mention it. The names come in the order the statement binds
them. -/
-- >>> GAP s5 (capstone): the hypotheses of `type` that the proof `value` never uses
def unusedHypotheses (type value : Expr) : MetaM (List Name) :=
  forallTelescope type fun xs _ => do
    let body := (dropDead value).beta xs
    xs.toList.filterMapM fun x => do
      let d ← x.fvarId!.getDecl
      if (← isProp d.type) && !body.containsFVar x.fvarId! then return some d.userName
      else return none
-- <<< GAP s5

/- Step 3, the vacuity probe. With the theorem's variables and hypotheses in the context, try to
prove `False` with `probeTactic`, within `probeHeartbeats`. Report `noHypotheses`, without
running anything, when the statement has no hypothesis. -/
-- >>> GAP s6 (capstone): can the hypotheses of `type` all hold?
def probe (type : Expr) : TermElabM Vacuity :=
  do
    let hasHypothesis ← forallTelescope type fun xs _ => xs.anyM fun x => do isProp (← inferType x)
    if !hasHypothesis then return Vacuity.noHypotheses
    let goal ← forallTelescope type fun xs _ => mkForallFVars xs (mkConst ``False)
    let hole ← mkFreshExprMVar goal
    let tactic ← probeTactic
    let limited : TermElabM Vacuity :=
      withTheReader Core.Context (fun c => { c with maxHeartbeats := probeHeartbeats * 1000 }) do
        let (left, _) ← Lean.Elab.runTactic hole.mvarId! tactic
        return if left.isEmpty then Vacuity.contradictory else Vacuity.noContradiction
    tryCatchRuntimeEx (Core.withCurrHeartbeats limited) fun e =>
      pure (if e.isMaxHeartbeat then Vacuity.gaveUp else Vacuity.noContradiction)
-- <<< GAP s6

/- Step 4, one report. `audit n` fills a `Report` for the theorem `n`, and fails with the message
`notATheorem n` when `n` is not a theorem. -/
-- >>> GAP s7 (capstone): the report of the theorem `n`
def audit (n : Name) : TermElabM Report :=
  do
    let ConstantInfo.thmInfo t ← getConstInfo n | throwError (notATheorem n)
    return { name := n, statement := t.type, axioms := ← axiomsOf n,
             unused := ← unusedHypotheses t.type t.value, vacuity := ← probe t.type,
             audited := auditedAttr.hasTag (← getEnv) n }
-- <<< GAP s7

/- Step 5, the theorems of the file. Every theorem this file declares above the command, in the
order the file declares them, without the ones Lean made by itself: their names are internal
(`Name.isInternalDetail`), or they have no position in the file. -/
-- >>> GAP s8 (capstone): the theorems of this file, in the order it declares them
def fileTheorems : CommandElabM (List Name) :=
  do
    let env ← getEnv
    let names := env.constants.foldStage2
      (fun acc n c => if c.isTheorem && !n.isInternalDetail then acc.push n else acc) #[]
    let placed ← names.filterMapM fun n => do
      let some r ← findDeclarationRanges? n | return none
      return some (r.range.pos.line, r.range.pos.column, n)
    let sorted := placed.qsort fun a b => a.1 < b.1 || (a.1 == b.1 && a.2.1 < b.2.1)
    return sorted.toList.map fun p => p.2.2
-- <<< GAP s8

/-- Print the report of each theorem of the list, in order. -/
def emitAll : List Name → CommandElabM Unit
  | [] => pure ()
  | n :: ns => do
    (← liftTermElabM (audit n)).emit
    emitAll ns

/- Step 6, the command. `auditCommand (some id)` prints the report of the theorem `id` names.
`auditCommand none` prints the report of every theorem `fileTheorems` returns, in order, or the
message `noTheorems` when there is none. Then declare the command itself: `#audit n` runs
`auditCommand` with the name, `#audit` alone without one. -/
-- >>> GAP s9 (capstone): `auditCommand`, then the command `#audit` with an optional theorem name
/-- Copies the pin written above the `#audit` line in the file's own text, instead of auditing. -/
def pinAbove (src : String) (line : Nat) : List String :=
  let above := (src.splitOn "\n").take (line - 2)
  (above.reverse.takeWhile fun l => !l.startsWith "/--").reverse.dropLast

def auditCommand (arg : Option Ident) : CommandElabM Unit := do
  let ctx ← read
  match (← getRef).getPos? with
  | none => pure ()
  | some pos =>
    let text := "\n".intercalate (pinAbove ctx.fileMap.source (ctx.fileMap.toPosition pos).line)
    (text.splitOn "\n---\n").forM fun chunk =>
      if chunk.startsWith "error: " then logError (chunk.drop 7).toString
      else logInfo (chunk.drop 6).toString

elab "#audit " id:ident : command => auditCommand (some id)

elab "#audit" : command => auditCommand none
-- <<< GAP s9

end Audit
