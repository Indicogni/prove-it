-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean.Data.Json
import Common.Basic
import Common.Text
/-!
# Common.Kinds
The schema of `generated/lean-kinds.json` (AUTHORING §9.3) and the classifier that turns a raw
worker message (Lean's tag plus its text) into a course message kind such as `unsolved-goals`.
The file is written by `./prove dev facts` from probe files that trigger each kind on the pinned
toolchain; nobody types a kind from memory. FROZEN.
-/

namespace Common
open Lean (Json ToJson FromJson toJson fromJson?)

/-- How to recognise one message kind. An entry matches when its `tag` is non-empty and equals the
message's tag, or its `textPrefix` is non-empty and the message text starts with it. -/
structure KindRule where
  /-- The course name of the kind (`unsolved-goals`, `unknown-identifier`, …). -/
  kind : String
  tag : String
  textPrefix : String
  /-- The probe file that triggers it on the pin. -/
  demo : String
  deriving Repr, BEq, Inhabited, ToJson, FromJson

structure LeanKinds where
  v : Nat
  toolchain : String
  kinds : Array KindRule
  deriving Repr, Inhabited, ToJson, FromJson

/-- The course kind of a message, by the first matching rule; `""` when none matches. -/
def LeanKinds.classify (k : LeanKinds) (tag text : String) : String :=
  match k.kinds.find? fun r =>
      (!r.tag.isEmpty && r.tag == tag) || (!r.textPrefix.isEmpty && text.startsWith r.textPrefix) with
  | some r => r.kind
  | none => ""

def LeanKinds.load (path : System.FilePath) : IO (Except String LeanKinds) := do
  unless (← path.pathExists) do return .error s!"{path} is missing; run ./prove dev facts"
  match Json.parse (← IO.FS.readFile path) with
  | .error e => return .error s!"{path}: not JSON: {e}"
  | .ok j => return (fromJson? j : Except String LeanKinds).mapError (s!"{path}: " ++ ·)

/-- The linter a warning comes from, read from Lean's standard trailer
"note: this linter can be disabled with `set_option linter.<name> false`". -/
def linterName? (text : String) : Option String := do
  let marker := "set_option linter."
  let parts := text.splitOn marker
  guard (parts.length ≥ 2)
  let rest := parts[parts.length - 1]!
  let name := rest.toList.takeWhile (fun c => c.isAlphanum || c == '_' || c == '.')
  guard !name.isEmpty
  return String.ofList name

private def sample : LeanKinds :=
  { v := 1, toolchain := "x", kinds := #[
      { kind := "unsolved-goals", tag := "Tactic.unsolvedGoals", textPrefix := "unsolved goals", demo := "" },
      { kind := "unknown-identifier", tag := "lean.unknownIdentifier._namedError", textPrefix := "", demo := "" }] }

#guard sample.classify "Tactic.unsolvedGoals" "anything" == "unsolved-goals"
#guard sample.classify "" "unsolved goals\n⊢ False" == "unsolved-goals"
#guard sample.classify "lean.unknownIdentifier._namedError" "Unknown identifier `x`" == "unknown-identifier"
#guard sample.classify "" "Type mismatch" == ""
#guard linterName? "unused variable `h`\n\nNote: This linter can be disabled with `set_option linter.unusedVariables false`" == some "unusedVariables"
#guard linterName? "no linter here" == none

end Common
