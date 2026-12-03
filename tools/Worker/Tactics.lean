-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Worker.Info
/-!
# Worker.Tactics
Every tactic node written in the source (AUTHORING §3.7 rules 2 and 5, §8.4): its syntax kind,
range, and sub-node shape (`only`, `using`, `generalizing`, `with`, the location, each config
item, and for `cases`/`induction` whether the major premise has an indexed inductive family as
its type). Read from the original syntax of each command, so tactics in nested `by` blocks,
in `first` alternatives that never ran and after a failing step are all listed, and macro
expansions are not. Tactic kinds are those of the `tactic` and `conv` categories in the final
environment, plus the tactic-block kinds (`tacticSeq`, …), which the structural list covers.
Consumed by the tactic policy (`Grade.Policy`, check 12). Owner: WORKER builder.
-/

namespace Worker
open Lean Elab Meta Common

/-- The parts that belong to a tactic node: descendants reached without entering another
tactic, a tactic block or a term (clause keywords, the location, config items, targets). -/
partial def ownParts (kinds : SourceKinds) (stx : Syntax) : Array Syntax :=
  stx.getArgs.foldl (fun acc c => go c acc) #[]
where
  go (c : Syntax) (acc : Array Syntax) : Array Syntax :=
    match c with
    | .node _ k args =>
      if kinds.tactic.contains k || kinds.term.contains k then acc
      else args.foldl (fun a x => go x a) (acc.push c)
    | .atom .. => acc.push c
    | _ => acc

def shapeOf (kinds : SourceKinds) (input : String) (stx : Syntax) : TacticShape :=
  let parts := ownParts kinds stx
  let atoms := parts.filterMap fun | .atom _ v => some v.trimAscii.toString | _ => none
  let textOf (p : Syntax) := (spanOf? p).map fun sp => oneLine (sp.text input)
  let isConfig (p : Syntax) := p.getKind == ``Lean.Parser.Tactic.configItem ||
    p.getKind == `Lean.Parser.Tactic.config
  -- `cases h : e` and `rcases h : e` bind an equation (21-01 on the software path, 40-02 on the
  -- math paths: ruling 0007 #5), and `induction e` on an expression that is not a variable
  -- generalizes it first (40-03): each is read as a config item of its own, so only an entry
  -- that lists it admits it (open-06-cases-with-equation, capstone §8)
  let targets := parts.filter (·.getKind == ``Lean.Parser.Tactic.elimTarget)
  let eqn := if targets.any (fun t => t[0].getNumArgs > 0) then #["(h : e)"] else #[]
  let expr := if stx.getKind == ``Lean.Parser.Tactic.induction &&
    targets.any (fun t => !(t.getArgs.back?.any (·.isIdent))) then #["(e)"] else #[]
  -- the tactic `set_option o v in t`: a `pp.*` option changes printing only (§7.9); any other
  -- option is a form of its own, refused (open-11-06-tactic-set-option)
  let opt : Array String := if stx.getKind == ``Lean.Parser.Tactic.set_option then
      (if (stx.getArgs.find? (·.isIdent)).any (·.getId.toString.startsWith "pp.") then #["(pp)"] else #["(option)"]) else #[]
  { only := atoms.contains "only", usingClause := atoms.contains "using",
    «generalizing» := atoms.contains "generalizing", withClause := atoms.contains "with",
    location := (parts.find? (·.getKind == ``Lean.Parser.Tactic.location)).bind textOf,
    -- `grind => …` runs a script of its own steps: a form of its own, refused until an entry
    -- lists it (open-10-04-try-workflow §1)
    config := (parts.filter isConfig).filterMap textOf ++ eqn ++ expr ++ opt ++
      (if (stx.getKind.toString.splitOn "grind").length > 1 && atoms.contains "=>" then #["(=> script)"] else #[]),
    indexedMajor := none }

/-- Is the type of this elaborated term an inductive family with indices? `none` if unreadable. -/
def indexedFamily? (t : TermRec) : IO (Option Bool) := do
  try
    t.ctx.runMetaM t.info.lctx do
      let ty ← whnf (← instantiateMVars (← inferType t.info.expr))
      match ty.getAppFn.constName? with
      | some n => match (← getEnv).find? n with
        | some (.inductInfo v) => return some (v.numIndices > 0)
        | _ => return some false
      | none => return some false
  catch _ => return none

/-- For `cases`/`induction`: true when some target is indexed, false when none is, `none` when a
target's elaborated term is not in the InfoTree (the tactic did not run) or for other kinds. -/
def indexedMajor? (kinds : SourceKinds) (idx : CmdIndex) (stx : Syntax) : IO (Option Bool) := do
  unless stx.getKind == ``Lean.Parser.Tactic.cases || stx.getKind == ``Lean.Parser.Tactic.induction do
    return none
  let targets := (ownParts kinds stx).filter (·.getKind == ``Lean.Parser.Tactic.elimTarget)
  if targets.isEmpty then return none
  let mut anyIndexed := false
  for t in targets do
    let some sp := t.getArgs.back?.bind spanOf? | return none
    let some tr := idx.terms.find? (·.span == sp) | return none
    match ← indexedFamily? tr with
    | none => return none
    | some b => anyIndexed := anyIndexed || b
  return some anyIndexed

/-- The kind a tactic node stands for. A tactic another package declares `@[tactic_alt k]` for a
tactic of the toolchain (Mathlib's `show`, which adds a linter to core `show`) is graded as `k`,
the tactic the course teaches: under Mathlib imports `show t` parses as
`Mathlib.Linter.Style.show` (open-32-show-kind). Alternatives within one package (`simpa!` for
`simpa`) keep their own kind. -/
def standsFor (env : Environment) (k : Name) : Name :=
  let root := fun (n : Name) => match env.getModuleIdxFor? n with
    | some i => (env.header.moduleNames[i.toNat]?.getD .anonymous).getRoot
    | none => Name.anonymous
  match Lean.Parser.Tactic.Doc.alternativeOfTactic env k with
  | some k' => if root k != root k' then k' else k
  | none => k

/-- Tactic nodes of the file, in source order. -/
def collectTactics (env : Environment) (cmds : Array CmdIndex) (input : String) (fileMap : FileMap)
    (learnerEnd : Nat) : IO (Array WTactic) := do
  let kinds := SourceKinds.of env
  let mut out := #[]
  for idx in cmds do
    let nodes := foldSource kinds idx (fun role stx sp acc =>
      if role == .tactic then acc.push (stx, sp) else acc) false idx.stx #[]
    for (stx, sp) in nodes do
      let range := sp.range fileMap
      let shape := { shapeOf kinds input stx with indexedMajor := ← indexedMajor? kinds idx stx }
      out := out.push { decl := idx.declAt sp, kind := (standsFor env stx.getKind).toString, range,
                        text := firstLine (sp.source input), shape,
                        part := Part.ofLine learnerEnd range.line,
                        ran := idx.seen.contains (sp.start.byteIdx, stx.getKind) }
  return out

end Worker
