-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Worker.Messages
/-!
# Worker.Decls
The declarations a file adds (AUTHORING §8.4): name, kind, pretty-printed type, type hash, axiom
closure by term walk (fail closed: a missing constant is listed as `<name>.<missing>`), `sorry`
use, privacy, range and part. Auxiliary constants (`isAuxiliary`: matchers, `_proof_i`, equation
lemmas, `casesOn`/`brecOn`/`noConfusion` and the injectivity and `sizeOf` lemmas) are skipped;
the grader reads them from the `.olean`. Recursors, constructors and projections are listed.
Owner: WORKER builder.
-/

namespace Worker
open Lean Meta Common

def constKind : ConstantInfo → String
  | .thmInfo _ => "theorem"
  | .defnInfo _ => "def"
  | .axiomInfo _ => "axiom"
  | .opaqueInfo _ => "opaque"
  | .inductInfo _ => "inductive"
  | .ctorInfo _ => "constructor"
  | .recInfo _ => "recursor"
  | .quotInfo _ => "quot"

/-- Run a `MetaM` action against an environment with the worker's options. -/
def runMetaIn {α : Type} (env : Environment) (opts : Options) (x : MetaM α) : IO α := do
  let ctx : Core.Context := { fileName := "<worker>", fileMap := default, options := opts,
                              maxHeartbeats := 0 }
  let (a, _) ← (x.run' {} {}).toIO ctx { env }
  return a

/-- Generated companions of a declaration, by last name component. -/
def auxSuffixes : List String :=
  ["casesOn", "recOn", "brecOn", "binductionOn", "below", "ibelow", "noConfusion",
   "noConfusionType", "ctorIdx", "inj", "injEq", "sizeOf_spec", "eq_def"]

/-- Matchers, `_proof_i`, equation lemmas, auxiliary recursors and other generated companions. -/
def isAuxiliary (env : Environment) (n : Name) : Bool :=
  let u := privateToUserName n
  let last := match u with | .str _ s => s | _ => ""
  u.isInternalDetail || isAuxRecursor env n || isNoConfusion env n || auxSuffixes.contains last ||
    (last.startsWith "eq_" && (last.drop 3).all Char.isDigit)

/-- The constants this file added, in user-name order, skipping auxiliary ones. -/
def localConstants (env : Environment) : Array ConstantInfo :=
  let cs := env.constants.map₂.toList.map (·.2) |>.filter (!isAuxiliary env ·.name)
  cs.toArray.qsort fun a b => Name.lt (privateToUserName a.name) (privateToUserName b.name)

/-- `messages`: the file's messages, for a constant Lean's error recovery added, which has no
declaration ranges: its range is the kernel error that names it, so a hidden check the kernel
refused stays in the appended part (open-44-05-hidden-kernel-wording request 1). -/
def collectDecls (env : Environment) (opts : Options) (learnerEnd : Nat)
    (norm : Normalize.Context) (messages : Array WMessage := #[]) : IO (Array WDecl) := do
  let mut out := #[]
  for ci in localConstants env do
    let user := privateToUserName ci.name
    let (ty, ranges?) ← runMetaIn env opts do
      let ty := toString (← ppExpr ci.type)
      let r ← findDeclarationRanges? ci.name
      return (ty, r)
    let axs := axiomsOf env ci.name
    -- the range starts at the declaration's name (the line of its `theorem` keyword), not at
    -- its doc comment: findings name that line (open-04-engine-messages §1)
    let range := ranges?.map fun r =>
      ({ line := r.selectionRange.pos.line, col := r.range.pos.column,
         endLine := r.range.endPos.line, endCol := r.range.endPos.column } : Common.Range)
    let range := range <|> if !recoveredAxiom env ci.name then none else
      (messages.find? fun m => m.severity == "error" && m.text.startsWith "(kernel)" &&
        (m.text.splitOn s!"'{user}'").length > 1).map (·.range)
    let line := (range.map (·.line)).getD 0
    out := out.push {
      name := user.toString, kind := constKind ci, type := Normalize.normalize norm ty,
      typeHash := toString ci.type.hash, axioms := axs.map toString,
      usesSorry := axs.contains ``sorryAx, isPrivate := isPrivateName ci.name, range,
      part := if line == 0 then .learner else Part.ofLine learnerEnd line }
  return out

end Worker
