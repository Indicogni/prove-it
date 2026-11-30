-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Worker.Messages
import Worker.Anchors
import Worker.Info
/-!
# Worker.States
Proof states for every tactic step with an original source position (AUTHORING §8.4, §9.2).
Ported from the R5 extractor (`proto/extract/Extract/Main.lean`), adapted to `WStep`/`WGoal`
with stable goal ids (`g1`, `g2`, … per file), the enclosing declaration, anchors and labels.

The four prototype gaps of §8.4, with golden tests in `tools/selftest/golden/`:
1. calc links: the `calcSteps` node becomes one `calcStep` per link, with no goals (a link is a
   term, not a tactic); tactics inside a link's `by` are steps of their own;
2. bullets: the `·` token node is dropped and the bullet is one `cdot` step over its block
   (before: every goal; after: the goals left after the block). A bullet whose only child step
   has the same goals before and after is collapsed into it;
3. messages: each message is attached to the innermost step whose range contains its start;
4. failures: a step with an attached error (other than "unsolved goals") is `failed`, with
   `after`, `closed` and `new` empty; so is a step that contains a failed step and whose goals
   after equal its goals before (for example `rw [h]` when its rule `h` fails).
Anchors and labels: a line's `-- @at`/`-- @safe`/`-- @choice` tags go to the outermost step that
starts on that line, preferring real tactics over `by`, `alt` and `cdot` steps; `rw` rules never
carry them. Owner: WORKER builder.
-/

namespace Worker
open Lean Elab Meta Common

/-- Syntax kinds that only group other tactics; their goals are shown by their children. -/
def groupingKinds : List SyntaxNodeKind :=
  [nullKind, ``Lean.Parser.Tactic.tacticSeq, ``Lean.Parser.Tactic.tacticSeq1Indented,
   ``Lean.Parser.Tactic.tacticSeqBracketed, ``Lean.Parser.Term.byTactic,
   ``Lean.Parser.Tactic.inductionAlts, `Lean.cdotTk]

/-- Goal ids stable within one file: first appearance order. -/
abbrev GoalIds := IO.Ref (Std.HashMap Name String)

def goalId (ids : GoalIds) (g : MVarId) : IO String := do
  let m ← ids.get
  if let some s := m.get? g.name then return s
  let s := s!"g{m.size + 1}"
  ids.set (m.insert g.name s)
  return s

def goalOf (ids : GoalIds) (norm : Normalize.Context) (g : MVarId) : MetaM WGoal := g.withContext do
  let decl ← g.getDecl
  let mut groups : Array (Array String × String × Option String) := #[]
  for ld in (← getLCtx) do
    if ld.isImplementationDetail then continue
    let name := toString (← ppExpr (.fvar ld.fvarId))
    let type := toString (← ppExpr ld.type)
    let value ← match ld.value? with
      | some v => pure (some (toString (← ppExpr v)))
      | none => pure none
    -- group consecutive hypotheses with the same type, like the Infoview does (`a b : Nat`)
    if value.isNone && !groups.isEmpty && groups.back!.2.1 == type && groups.back!.2.2.isNone then
      groups := groups.modify (groups.size - 1) fun (ns, t, v) => (ns.push name, t, v)
    else
      groups := groups.push (#[name], type, value)
  let hyps := groups.map fun (ns, t, v) =>
    ({ names := ns, type := Normalize.normalize norm t, value := v.map (Normalize.normalize norm) } : WHyp)
  let case := if decl.userName.isAnonymous then none else some decl.userName.eraseMacroScopes.toString
  return { mvar := ← goalId ids g, «case» := case, hyps,
           target := Normalize.normalize norm (toString (← ppExpr decl.type)),
           text := Normalize.normalize norm (toString (← ppGoal g)) }

def goalsOf (ids : GoalIds) (norm : Normalize.Context) (ctx : ContextInfo) (mctx : MetavarContext)
    (gs : List MVarId) : IO (Array WGoal) := do
  let ctx := { ctx with mctx }
  ctx.runMetaM {} do gs.toArray.mapM (goalOf ids norm)

private structure RawStep where
  span : Span
  step : WStep
  deriving Inhabited

private def mkStep (decl kind text : String) (range : Common.Range) (before after : Array WGoal)
    (learnerEnd : Nat) : WStep :=
  let bIds := before.map (·.mvar)
  let aIds := after.map (·.mvar)
  { n := 0, decl, anchor := none, label := none, tactic := text, kind, range, before, after,
    failed := false, closed := bIds.filter (!aIds.contains ·), new := aIds.filter (!bIds.contains ·),
    messages := #[], part := Part.ofLine learnerEnd range.line }

/-- Walk an info tree keeping the list of enclosing tactic kinds (innermost first) and the span
of the innermost `by` block, which the `by` step covers. -/
private partial def walk (ids : GoalIds) (norm : Normalize.Context) (learnerEnd : Nat)
    (fileMap : FileMap) (input : String) (ctx? : Option ContextInfo)
    (ancestors : List SyntaxNodeKind) (block? : Option Span) (acc : Array RawStep) :
    InfoTree → IO (Array RawStep)
  | .context pctx t =>
    walk ids norm learnerEnd fileMap input (pctx.mergeIntoOuter? ctx?) ancestors block? acc t
  | .hole _ => pure acc
  | .node info children => do
    let ctx?' := info.updateContext? ctx?
    let mut acc := acc
    let mut ancestors' := ancestors
    let mut block?' := block?
    if let (some ctx, .ofTacticInfo ti) := (ctx?, info) then
      let stx := ti.stx
      let k := stx.getKind
      ancestors' := k :: ancestors
      if k == ``Lean.Parser.Term.byTactic then block?' := spanOf? stx
      let decl := (ctx.parentDecl?.map (toString ∘ privateToUserName)).getD ""
      let label? : Option String :=
        if k == nullKind then
          if ancestors.take 3 |>.contains ``Lean.Parser.Tactic.rewriteSeq then some "rwRule"
          else if ancestors.take 2 == [nullKind, ``Lean.Parser.Tactic.induction] ||
                  ancestors.take 2 == [nullKind, ``Lean.Parser.Tactic.cases] then some "alt"
          else none
        else if groupingKinds.contains k then none
        else if k == `«]» then none            -- the closing `rfl` attempt of `rw [...]`
        else if k == `Lean.cdot then some "cdot"
        else if k == `Lean.calcSteps then some "calcStep"
        else some (k.components.getLast!.toString)
      -- a `by` step covers its block; macros such as `have … := by` give the atom no block node
      let sp? := match label?, spanOf? stx, block? with
        | some "by", some a, some b => if a.start == b.start then some b else some a
        | _, a?, _ => a?
      if let (some label, some sp) := (label?, sp?) then
        unless acc.any (fun s => s.span == sp) do
          if label == "calcStep" then
            -- one step per link; a link is a term, so it has no goals of its own
            for link in #[stx[0]] ++ stx[1].getArgs do
              if let some lsp := spanOf? link then
                acc := acc.push { span := lsp, step := mkStep decl label (lsp.source input)
                                    (lsp.range fileMap) #[] #[] learnerEnd }
          else
            let text := if label == "by" then "by" else sp.source input
            let text := if label == "alt" then (text.splitOn "=>").head!.trimAsciiEnd.toString ++ " =>"
              else if label == "rwRule" then (text.dropEndWhile (· == ',')).toString
              else if label == "cdot" then String.ofList (text.toList.take 1) else text
            let before ← goalsOf ids norm ctx ti.mctxBefore ti.goalsBefore
            let after ← goalsOf ids norm ctx ti.mctxAfter ti.goalsAfter
            acc := acc.push { span := sp, step := mkStep decl label text (sp.range fileMap) before after learnerEnd }
    for c in children do
      acc ← walk ids norm learnerEnd fileMap input ctx?' ancestors' block?' acc c
    return acc

/-- Does step range `r` contain the start of message range `m` (`[start, stop)`)? -/
private def rangeHasStart (r m : Common.Range) : Bool :=
  posLE r.line r.col m.line m.col && !posLE r.endLine r.endCol m.line m.col

private def sameGoals (a b : Array WGoal) : Bool := a.map (·.mvar) == b.map (·.mvar)

/-- Gaps 3 and 4: attach messages to the innermost step; mark failed steps. -/
private def attachMessages (steps : Array RawStep) (messages : Array WMessage) : Array RawStep := Id.run do
  let mut steps := steps
  for h : mi in [0:messages.size] do
    let m := messages[mi]
    -- steps are sorted outermost first, so the last match is the innermost
    let mut best : Option Nat := none
    for h : i in [0:steps.size] do
      if rangeHasStart steps[i].step.range m.range then best := some i
    if let some i := best then
      steps := steps.modify i fun r =>
        let failed := r.step.failed || (m.severity == "error" && m.tag != "Tactic.unsolvedGoals")
        { r with step := { r.step with messages := r.step.messages.push mi, failed } }
  -- innermost first: a step that contains a failed step and changed nothing has failed too
  for i' in [0:steps.size] do
    let i := steps.size - 1 - i'
    let s := steps[i]!
    if s.step.failed || !sameGoals s.step.before s.step.after then continue
    if (steps.extract (i + 1) steps.size).any (fun t => t.step.failed && s.span.contains t.span) then
      steps := steps.modify i fun r => { r with step := { r.step with failed := true } }
  return steps.map fun r => if !r.step.failed then r else
    { r with step := { r.step with after := #[], closed := #[], new := #[] } }

/-- Gap 2: drop a bullet whose only direct child step shows the same goals. -/
private def collapseBullets (steps : Array RawStep) : Array RawStep := Id.run do
  let mut drop : Array Nat := #[]
  for h : i in [0:steps.size] do
    let s := steps[i]
    unless s.step.kind == "cdot" && s.step.messages.isEmpty do continue
    let inner := ((List.range steps.size).filter fun j => j > i && s.span.contains steps[j]!.span).toArray
    let direct := inner.filter fun j => !inner.any fun k => k < j && steps[k]!.span.contains steps[j]!.span
    if let #[j] := direct then
      let c := steps[j]!.step
      if sameGoals c.before s.step.before && sameGoals c.after s.step.after then drop := drop.push i
  return (steps.zipIdx.filter fun (_, i) => !drop.contains i).map (·.1)

/-- Anchors and labels: one step per tagged line (see the module doc). -/
private def assignTags (steps : Array RawStep) (tags : Array LineTags) : Array RawStep := Id.run do
  let mut steps := steps
  let structural := ["by", "alt", "cdot"]
  for h : line in [0:tags.size] do
    let t := tags[line]
    if t.anchor.isNone && t.label.isNone then continue
    let onLine := (List.range steps.size).filter fun i =>
      steps[i]!.step.range.line == line && steps[i]!.step.kind != "rwRule"
    let pick := (onLine.find? fun i => !structural.contains steps[i]!.step.kind) <|> onLine.head?
    if let some i := pick then
      steps := steps.modify i fun r => { r with step := { r.step with anchor := t.anchor, label := t.label } }
  return steps

/-- Every step of the file, in source order, numbered within each declaration. `messages` is
`WorkerOutput.messages`; steps refer to it by index. -/
def collectSteps (trees : Array InfoTree) (input : String) (fileMap : FileMap) (learnerEnd : Nat)
    (norm : Normalize.Context) (messages : Array WMessage) : IO (Array WStep) := do
  let ids ← IO.mkRef ({} : Std.HashMap Name String)
  let mut raw : Array RawStep := #[]
  for t in trees do
    raw ← walk ids norm learnerEnd fileMap input none [] none raw t
  let sorted := raw.qsort fun a b =>
    a.span.start < b.span.start || (a.span.start == b.span.start && a.span.stop > b.span.stop)
  let final := assignTags (collapseBullets (attachMessages sorted messages)) (tagsByLine input)
  let mut counts : Std.HashMap String Nat := {}
  let mut out := #[]
  for r in final do
    let n := (counts.getD r.step.decl 0) + 1
    counts := counts.insert r.step.decl n
    out := out.push { r.step with n }
  return out

end Worker
