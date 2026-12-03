-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Worker.Info
import Worker.Messages
import Worker.States
/-!
# Worker.Predict
Tactic Predictor data (AUTHORING §7.13, §10.5): for each anchor a lab model lists, run every
candidate tactic on the goals Lean had before the file's own step at that anchor, and record the
goals after it or Lean's error. The candidate runs in the step's own context (the `ContextInfo`
and `mctxBefore` of its InfoTree node), with error recovery off, so an error is the exception Lean
throws (the same text the file would show) and nothing the candidate does reaches the file.

`result` is `closed` (no goal left), `closed-with-sorry` (the goals were closed with `sorry`, which
is no proof), `error` (an exception or a logged error, a runtime one such as the recursion limit
included), `no-change` (the goals, as text, are the ones before) or `progress`. A candidate that does not parse is an
`error` whose message starts `<parse>`; `dev labs` reports it as a model problem.
Owner: engine owner.
-/

namespace Worker
open Lean Elab Meta Common

/-- `(anchor, candidates)` from a model file `{anchors: [{anchor, candidates: [...]}, ...]}`. -/
def loadPredictModel (path : System.FilePath) : IO (Array (String × Array String)) := do
  let j ← match Json.parse (← IO.FS.readFile path) with
    | .ok j => pure j
    | .error e => throw <| IO.userError s!"{path}: not JSON: {e}"
  let anchors := (j.getObjValAs? (Array Json) "anchors").toOption.getD #[]
  return anchors.map fun a =>
    ((a.getObjValAs? String "anchor").toOption.getD "",
     (a.getObjValAs? (Array String) "candidates").toOption.getD #[])

/-- The outermost tactic node whose original span is exactly `r`, with its context. -/
partial def findTacticAt (fileMap : FileMap) (r : Common.Range) (ctx? : Option ContextInfo) :
    InfoTree → Option (ContextInfo × TacticInfo)
  | .context p t => findTacticAt fileMap r (p.mergeIntoOuter? ctx?) t
  | .hole _ => none
  | .node i cs =>
    let here := match ctx?, i with
      | some ctx, .ofTacticInfo ti =>
        if (spanOf? ti.stx).map (·.range fileMap) == some r then some (ctx, ti) else none
      | _, _ => none
    here <|> cs.toList.findSome? (findTacticAt fileMap r (i.updateContext? ctx?))

/-- Run one candidate on the goals before the anchored step. -/
def runCandidate (ids : GoalIds) (norm : Normalize.Context) (ctx : ContextInfo) (ti : TacticInfo)
    (range : Common.Range) (src : String) : IO WCandidate := do
  let msg := fun (sev text : String) =>
    ({ severity := sev, tag := "", range, part := .learner, text := Normalize.normalize norm (Text.trimRight text) } : WMessage)
  match Parser.runParserCategory ctx.env `tactic src "<candidate>" with
  | .error e => return { tactic := src, result := "error", after := #[], messages := #[msg "error" s!"<parse> {e}"] }
  | .ok stx =>
    let ctx' := { ctx with mctx := ti.mctxBefore }
    ctx'.runMetaM {} do
      let before ← ti.goalsBefore.toArray.mapM (goalOf ids norm)
      let r ← Term.TermElabM.run' (ctx := { declName? := ctx.parentDecl? }) do
        -- a runtime exception (maximum recursion, heartbeats) is this candidate's error, never the
        -- end of the run (open-23-05-lab-max-recursion)
        tryCatchRuntimeEx (do
          let run : Tactic.TacticM (List MVarId) := do Tactic.evalTactic stx; Tactic.getUnsolvedGoals
          let gs ← (run { elaborator := .anonymous, recover := false }).run' { goals := ti.goalsBefore }
          Term.synthesizeSyntheticMVarsNoPostponing
          -- a goal closed with `sorry` (a `hint` that found nothing) is not a proof
          -- (open-30-requests §10)
          let sorried ← ti.goalsBefore.anyM fun g => return (← instantiateMVars (Expr.mvar g)).hasSorry
          pure (Except.ok (gs, sorried)))
          (fun e => do pure (Except.error (← e.toMessageData.toString)))
      let logged ← ((← getThe Core.State).messages.toList.filter (!·.isSilent)).toArray.mapM fun m => do
        return msg (severityString m.severity) (← m.data.toString)
      let errors := logged.filter (·.severity == "error")
      match r with
      | .error e =>
        return { tactic := src, result := "error", after := #[], messages := logged.push (msg "error" e) }
      | .ok (gs, sorried) =>
        if !errors.isEmpty then return { tactic := src, result := "error", after := #[], messages := logged }
        let after ← gs.toArray.mapM (goalOf ids norm)
        let result := if sorried then "closed-with-sorry" else if gs.isEmpty then "closed"
          else if after.map (·.text) == before.map (·.text) then "no-change" else "progress"
        return { tactic := src, result, after, messages := logged }

/-- Every anchor of the model: the step at that anchor, its goals before, and each candidate's
outcome. An anchor the file does not have, or whose step has no tactic node, gets no entry
(`dev labs` reports it). -/
def collectPredictions (trees : Array InfoTree) (fileMap : FileMap) (norm : Normalize.Context)
    (steps : Array WStep) (model : Array (String × Array String)) : IO (Array WPrediction) := do
  let ids ← IO.mkRef ({} : Std.HashMap Name String)
  let mut out := #[]
  for (anchor, cands) in model do
    let some s := steps.find? (·.anchor == some anchor) | continue
    let some (ctx, ti) := trees.toList.findSome? (findTacticAt fileMap s.range none) | continue
    let before ← (({ ctx with mctx := ti.mctxBefore } : ContextInfo).runMetaM {} do
      ti.goalsBefore.toArray.mapM (goalOf ids norm))
    let mut cs := #[]
    for c in cands do cs := cs.push (← runCandidate ids norm ctx ti s.range c)
    out := out.push { anchor, decl := s.decl, range := s.range, before, candidates := cs }
  return out

end Worker
