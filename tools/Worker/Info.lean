-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Worker.Anchors
/-!
# Worker.Info
One pass over the InfoTrees of a file, grouped by command, shared by the tactic, construct and
constant collectors: the command's syntax, every canonical span an elaborator saw with the
declaration it was elaborated in, and the term infos (for resolved constants and the type of a
`cases`/`induction` target); `foldSource`, which sorts each command's original syntax into
tactic nodes and construct nodes; and the source-text helpers the collectors share.
Owner: WORKER builder.
-/

namespace Worker
open Lean Elab Common

/-- A span `[start, stop)` of original source text. -/
structure Span where
  start : String.Pos.Raw
  stop : String.Pos.Raw
  deriving BEq, Inhabited

/-- The span of syntax with an original position (`canonicalOnly`), so macro output has none. -/
def spanOf? (stx : Syntax) : Option Span := do
  let s ← stx.getPos? (canonicalOnly := true)
  let e ← stx.getTailPos? (canonicalOnly := true)
  return ⟨s, e⟩

def Span.contains (a b : Span) : Bool := a.start ≤ b.start && b.stop ≤ a.stop

def Span.range (s : Span) (fm : FileMap) : Common.Range :=
  let p := fm.toPosition s.start
  let q := fm.toPosition s.stop
  { line := p.line, col := p.column, endLine := q.line, endCol := q.column }

def Span.text (s : Span) (input : String) : String := String.Pos.Raw.extract input s.start s.stop

/-- The source text of a span with each line's comment removed (anchors and labels). -/
def Span.source (s : Span) (input : String) : String :=
  "\n".intercalate ((s.text input).splitOn "\n" |>.map stripComment)

/-- `(l1, c1) ≤ (l2, c2)` on source positions. -/
def posLE (l1 c1 l2 c2 : Nat) : Bool := l1 < l2 || (l1 == l2 && c1 ≤ c2)

/-- First line of a source text, at most 80 characters (`WTactic.text`). -/
def firstLine (s : String) : String :=
  let l := ((s.splitOn "\n").head?.getD "").trimAsciiEnd.toString
  if l.length ≤ 80 then l else String.ofList (l.toList.take 80)

/-- Collapse runs of whitespace (newlines included) to one space. -/
def oneLine (s : String) : String :=
  " ".intercalate ((s.split Char.isWhitespace).toList.map (·.toString) |>.filter (· != ""))

#guard firstLine "simp only [a]\n  at h" == "simp only [a]"
#guard oneLine "at  h\n   ⊢" == "at h ⊢"

structure TermRec where
  span : Span
  ctx : ContextInfo
  info : TermInfo

/-- What one command's InfoTree says. -/
structure CmdIndex where
  stx : Syntax
  /-- Canonical spans of info nodes, with the declaration they were elaborated in. -/
  spans : Array (Span × String) := #[]
  /-- The first declaration named in this command's tree; `""` for `open`, `#eval`, … -/
  decl : String := ""
  terms : Array TermRec := #[]
  /-- `(start, kind)` of every syntax node an elaborator saw (resolves `choice` nodes). -/
  seen : Std.HashSet (Nat × Name) := {}

private partial def indexNode (ctx? : Option ContextInfo) (acc : CmdIndex) : InfoTree → CmdIndex
  | .context p t => indexNode (p.mergeIntoOuter? ctx?) acc t
  | .hole _ => acc
  | .node i cs => Id.run do
    let mut acc := acc
    if let some sp := spanOf? i.stx then
      acc := { acc with seen := acc.seen.insert (sp.start.byteIdx, i.stx.getKind) }
      if let some ctx := ctx? then
        if let some d := ctx.parentDecl? then
          let d := (privateToUserName d).toString
          acc := { acc with spans := acc.spans.push (sp, d), decl := if acc.decl.isEmpty then d else acc.decl }
        if let .ofTermInfo ti := i then
          acc := { acc with terms := acc.terms.push { span := sp, ctx, info := ti } }
    let ctx?' := i.updateContext? ctx?
    return cs.foldl (indexNode ctx?') acc

/-- The command info at the root of a top-level tree, below its context wrappers. -/
private partial def rootCommand? : InfoTree → Option Syntax
  | .context _ t => rootCommand? t
  | .node (.ofCommandInfo ci) _ => some ci.stx
  | _ => none

/-- One index per command, in file order. The end-of-input pseudo-command is skipped. -/
def indexCommands (trees : Array InfoTree) : Array CmdIndex :=
  trees.filterMap fun t => do
    let stx ← rootCommand? t
    if stx.getKind == ``Lean.Parser.Command.eoi then none
    return indexNode none { stx } t

/-- The declaration a span belongs to: the innermost info span containing it, else the command's. -/
def CmdIndex.declAt (idx : CmdIndex) (sp : Span) : String := Id.run do
  let mut best : Option (Span × String) := none
  for (s, d) in idx.spans do
    if s.contains sp then
      match best with
      | some (b, _) => if b.contains s then best := some (s, d)
      | none => best := some (s, d)
  return (best.map (·.2)).getD idx.decl

/-- The kinds of the given parser categories in `env` (learner `syntax` included). -/
def categoryKinds (env : Environment) (cats : List Name) : NameSet :=
  let st := Parser.parserExtension.getState env
  cats.foldl (init := {}) fun acc c =>
    match st.categories.find? c with
    | some cat => cat.kinds.foldl (fun acc k _ => acc.insert k) acc
    | none => acc

/-- Which syntax kinds open tactic syntax and which are terms, from the final environment. -/
structure SourceKinds where
  /-- The `tactic` and `conv` categories plus the tactic-block kinds. -/
  tactic : NameSet
  /-- The `term` category plus the literal kinds (`num`, `str`, …), which have their own parsers. -/
  term : NameSet

def SourceKinds.of (env : Environment) : SourceKinds :=
  let blocks := [``Lean.Parser.Tactic.tacticSeq, ``Lean.Parser.Tactic.tacticSeq1Indented,
                 ``Lean.Parser.Tactic.tacticSeqBracketed]
  { tactic := blocks.foldl (·.insert ·) (categoryKinds env [`tactic, `conv]),
    term := [numLitKind, strLitKind, scientificLitKind, charLitKind].foldl (·.insert ·)
      (categoryKinds env [`term]) }

inductive NodeRole where
  | tactic
  | construct
  deriving BEq

/-- Wrappers that carry no construct of their own. -/
private def isWrapperKind (k : SyntaxNodeKind) : Bool :=
  k == nullKind || k == groupKind || k == `patternIgnore || k == `hygieneInfo || k.getRoot == `token

/-- Fold over the original syntax of a command in source order. A node of a tactic kind is a
`tactic` and opens tactic syntax. Outside tactic syntax every other node is a `construct`
(commands, declaration parts, binders, terms); inside it only term nodes are, and a term
switches back. Wrappers, atoms and identifiers are skipped; of a `choice` node only the
alternatives an elaborator saw are visited (all of them when it saw none). -/
partial def foldSource {σ : Type} (kinds : SourceKinds) (idx : CmdIndex)
    (f : NodeRole → Syntax → Span → σ → σ) (inTactic : Bool) (stx : Syntax) (acc : σ) : σ :=
  match stx with
  | .node _ k args =>
    let visitAll (inTac : Bool) (acc : σ) (xs : Array Syntax) :=
      xs.foldl (fun a c => foldSource kinds idx f inTac c a) acc
    if isWrapperKind k then visitAll inTactic acc args
    else if k == choiceKind then
      let seen := args.filter fun a =>
        ((spanOf? a).map fun sp => idx.seen.contains (sp.start.byteIdx, a.getKind)).getD false
      visitAll inTactic acc (if seen.isEmpty then args else seen)
    else match spanOf? stx with
      | none => visitAll inTactic acc args
      | some sp =>
        if kinds.tactic.contains k then visitAll true (f .tactic stx sp acc) args
        else if inTactic && !kinds.term.contains k then visitAll true acc args
        else visitAll false (f .construct stx sp acc) args
  | _ => acc

end Worker
