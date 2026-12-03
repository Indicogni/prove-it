-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Worker.Info
/-!
# Worker.Constructs
Construct data (AUTHORING §3.7 rules 5 and 6, §8.4), consumed by the construct policy
(`Grade.Policy`, check 12) and the `{{name …}}` check of the site lints:

* `collectSyntaxNodes`: the kind of every command and term node written in the source
  (`Worker.foldSource`): outside tactic syntax every node, so declaration parts and binder forms
  are included; inside tactic syntax only terms. Wrappers, atoms and identifiers are skipped.
* `collectConstants`: every identifier written in the source that resolved to a constant
  (InfoTree `TermInfo` on original `ident`, `x.f` and `.c` syntax, so the `And.intro` behind
  `⟨a, b⟩` is not listed; binders and tactic config items such as `+kernel` excluded), one
  per range, each marked `inFile` when this file added the constant (not imported).
Owner: WORKER builder.
-/

namespace Worker
open Lean Elab Common

def collectSyntaxNodes (env : Environment) (cmds : Array CmdIndex) (fileMap : FileMap)
    (learnerEnd : Nat) : Array WSyntaxNode := Id.run do
  let kinds := SourceKinds.of env
  let mut out := #[]
  for idx in cmds do
    out := foldSource kinds idx (fun role stx sp acc =>
      if role != .construct then acc else
        let range := sp.range fileMap
        -- `match h : e with` binds an equation, the form of `cases h : e`: a kind of its own,
        -- so check 12 never takes it for the plain discriminant (open-06-cases-with-equation)
        let kind := if stx.getKind == ``Lean.Parser.Term.matchDiscr && stx[0].getNumArgs > 0
          then matchDiscrEqnKind else stx.getKind.toString
        acc.push { kind, range, decl := idx.declAt sp,
                   part := Part.ofLine learnerEnd range.line }) false idx.stx out
  return out

/-- Syntax that names a constant as written: `foo`, the `.f` of `x.f`, `.c`. -/
def namesConstant (k : SyntaxNodeKind) : Bool :=
  k == identKind || k == `Lean.Parser.Term.identProj || k == ``Lean.Parser.Term.dotIdent

/-- Spans of tactic config items (`+kernel`, `(config := …)`) in a command. -/
partial def configSpans (stx : Syntax) : Array Span :=
  let here := if stx.getKind == ``Lean.Parser.Tactic.configItem then (spanOf? stx).toArray else #[]
  stx.getArgs.foldl (fun acc c => acc ++ configSpans c) here

def collectConstants (env : Environment) (cmds : Array CmdIndex) (fileMap : FileMap)
    (learnerEnd : Nat) : Array WConstant := Id.run do
  let mut out : Array WConstant := #[]
  for idx in cmds do
    let configs := configSpans idx.stx
    for t in idx.terms do
      let original := match t.info.stx.getHeadInfo with | .original .. => true | _ => false
      if t.info.isBinder || !original || !namesConstant t.info.stx.getKind then continue
      if configs.any (·.contains t.span) then continue
      let .const n _ := t.info.expr | continue
      let range := t.span.range fileMap
      unless out.any (fun c => c.range == range && c.name == n.toString) do
        out := out.push { name := n.toString, range, decl := idx.declAt t.span,
                          part := Part.ofLine learnerEnd range.line,
                          inFile := (env.getModuleIdxFor? n).isNone }
  return out.qsort fun a b => !posLE b.range.line b.range.col a.range.line a.range.col

end Worker
