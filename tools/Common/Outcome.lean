-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean.Data.Json
import Common.Basic
import Common.Text
import Common.Regex
/-!
# Common.Outcome
The outcome grammar of `expect` and `goal` (AUTHORING §7.8), what a run was observed to do,
and when an observation satisfies an outcome. Pure, tested with `#guard`. FROZEN.

```
outcome := pass | sorry [<Name> ...] | error <kind> [<regex>] | unsolved | parse-error [<regex>]
         | axioms <Name> ... | linter <name> | refuted <Name> | policy <regex> | timeout
         | survives <Name>
```
`survives <Name>`: the statement `<Name>` is proved for the implementation and check 17 names at
least one wrong version it still accepts, and nothing else fails (a review whose flaw is a
surviving mutant, §7.11; open-12-gate-requests §3). `error unclassified` matches an error with no
course kind (open-10-engine-requests §2).
-/

namespace Common
open Lean (Json ToJson FromJson toJson fromJson?)

/-- The message kind (from `generated/lean-kinds.json`) that `unsolved` abbreviates. -/
def unsolvedGoalsKind : String := "unsolved-goals"

inductive Outcome where
  | pass
  | sorry (names : Array String)
  | error (kind : String) (regex : Option String)
  | unsolved
  | parseError (regex : Option String)
  | axioms (names : Array String)
  | linter (name : String)
  | refuted (name : String)
  | policy (regex : String)
  | timeout
  | survives (name : String)
  deriving Repr, BEq, Inhabited

namespace Outcome

private def words (s : String) : List String :=
  (s.splitOn " ").filter (· != "") |>.flatMap (fun w => (w.splitOn "\t").filter (· != ""))

/-- The text after the first `n` words, trimmed (a regex may contain spaces). -/
private def afterWords (s : String) (n : Nat) : String := Id.run do
  let mut cs := (Text.trim s).toList
  for _ in [0:n] do
    cs := cs.dropWhile (!Text.isWs ·)
    cs := cs.dropWhile Text.isWs
  return String.ofList cs

private def checkRegex (r : String) : Except String String :=
  match Regex.parse r with
  | .ok _ => .ok r
  | .error e => .error s!"bad regex `{r}`: {e}"

private def optRegex (s : String) (n : Nat) : Except String (Option String) :=
  let r := afterWords s n
  if r.isEmpty then .ok none else some <$> checkRegex r

def parse (s : String) : Except String Outcome := do
  match words s with
  | ["pass"] => return .pass
  | "sorry" :: names => return .sorry names.toArray
  | "error" :: kind :: _ => return .error kind (← optRegex s 2)
  | ["error"] => throw "`error` needs a message kind (see generated/lean-kinds.json)"
  | ["unsolved"] => return .unsolved
  | "parse-error" :: _ => return .parseError (← optRegex s 1)
  | "axioms" :: n :: names => return .axioms (n :: names).toArray
  | ["axioms"] => throw "`axioms` needs at least one axiom name"
  | ["linter", n] => return .linter n
  | ["refuted", n] => return .refuted n
  | "policy" :: _ :: _ => return .policy (← checkRegex (afterWords s 1))
  | ["policy"] => throw "`policy` needs a regex"
  | ["timeout"] => return .timeout
  | ["survives", n] => return .survives n
  | [] => throw "empty outcome"
  | w :: _ => throw s!"unknown outcome `{w}` (expected pass, sorry, error, unsolved, parse-error, axioms, linter, refuted, policy, timeout or survives)"

protected def toString : Outcome → String
  | .pass => "pass"
  | .sorry ns => " ".intercalate ("sorry" :: ns.toList)
  | .error k none => s!"error {k}"
  | .error k (some r) => s!"error {k} {r}"
  | .unsolved => "unsolved"
  | .parseError none => "parse-error"
  | .parseError (some r) => s!"parse-error {r}"
  | .axioms ns => " ".intercalate ("axioms" :: ns.toList)
  | .linter n => s!"linter {n}"
  | .refuted n => s!"refuted {n}"
  | .policy r => s!"policy {r}"
  | .timeout => "timeout"
  | .survives n => s!"survives {n}"

instance : ToString Outcome := ⟨Outcome.toString⟩
instance : ToJson Outcome := ⟨fun o => toJson o.toString⟩
instance : FromJson Outcome := ⟨fun j => do parse (← j.getStr?)⟩

end Outcome

/-- What a graded run did, in the terms the outcome grammar talks about. The CLI builds it from
the worker output of `Graded.lean` (learner part) and the grade report. -/
structure Observed where
  /-- The header or a command could not be parsed: the first parse error text. -/
  parseError : Option String := none
  /-- First elaboration error in the learner part: its course kind ("" if unclassified) and text. -/
  firstError : Option (String × String) := none
  /-- Declarations (full names) whose axiom closure contains `sorryAx`. -/
  sorryDecls : Array String := #[]
  /-- Axioms outside the item's allow-list, over all graded theorems. -/
  extraAxioms : Array String := #[]
  /-- Names of linters that warned in the learner part (`unusedVariables`, …). -/
  linters : Array String := #[]
  /-- Messages of tactic-policy or banned-construct failures. -/
  policyFailures : Array String := #[]
  /-- Heartbeat or wall-clock limit exceeded. -/
  timedOut : Bool := false
  /-- Every other failed check, as "check-name: message" (statement lock, E1, witness, …). -/
  failedChecks : Array String := #[]
  /-- Protected `¬ statement` slots of `either` pairs that passed. -/
  refutedSlots : Array String := #[]
  deriving Repr, BEq, Inhabited

namespace Observed

/-- No errors, no sorry, no extra axioms, no policy failure, no failed check, in time. -/
def clean (o : Observed) : Bool :=
  o.parseError.isNone && o.firstError.isNone && o.sorryDecls.isEmpty && o.extraAxioms.isEmpty &&
  o.policyFailures.isEmpty && !o.timedOut && o.failedChecks.isEmpty

/-- The most specific outcome describing the observation (for "expected X, got Y"). -/
def describe (o : Observed) : Outcome :=
  if o.timedOut then .timeout
  else if let some e := o.parseError then .parseError (some e)
  else if let some (k, _) := o.firstError then
    if k == unsolvedGoalsKind then .unsolved else .error (if k.isEmpty then "unclassified" else k) none
  else if !o.policyFailures.isEmpty then .policy o.policyFailures[0]!
  else if !o.sorryDecls.isEmpty then .sorry o.sorryDecls
  else if !o.extraAxioms.isEmpty then .axioms o.extraAxioms
  else if !o.refutedSlots.isEmpty then .refuted o.refutedSlots[0]!
  else if let some l := o.linters[0]? then .linter l
  else .pass

end Observed

/-- Header names match declaration names by suffix (`and_swap` names `AndSwap.and_swap`). -/
private def namesMatch (header : Array String) (decls : Array String) : Bool :=
  header.all (fun n => decls.any (nameMatches n)) && decls.all (fun d => header.any (nameMatches · d))

/-- Does the observation satisfy the outcome? -/
def Outcome.satisfiedBy (out : Outcome) (o : Observed) : Bool :=
  match out with
  | .pass => o.clean && o.failedChecks.isEmpty
  | .sorry ns =>
    o.parseError.isNone && o.firstError.isNone && !o.timedOut && !o.sorryDecls.isEmpty &&
    (ns.isEmpty || namesMatch ns o.sorryDecls)
  | .error k r =>
    -- the hidden checks still hold the file's other declarations to the exercise: a minimal
    -- reproduction with a wrong definition fails them (open-drills-engine-requests §6)
    !o.failedChecks.any (·.startsWith "hidden-checks: ") &&
    match o.firstError with
    | some (k', text) => (k == k' || (k == "unclassified" && k'.isEmpty)) && (r.map (Regex.findStr · text)).getD true
    | none => false
  | .unsolved => (o.firstError.map (·.1 == unsolvedGoalsKind)).getD false
  | .parseError r =>
    match o.parseError with
    | some text => (r.map (Regex.findStr · text)).getD true
    | none => false
  | .axioms ns =>
    o.parseError.isNone && o.firstError.isNone && o.sorryDecls.isEmpty && !o.timedOut &&
    sameSet ns o.extraAxioms && o.failedChecks.isEmpty
  | .linter n => { o with linters := #[] }.clean && o.linters.contains n
  | .refuted n => o.clean && o.refutedSlots.any (nameMatches n)
  | .policy r => o.policyFailures.any (Regex.findStr r)
  | .timeout => o.timedOut
  | .survives n =>
    -- a hidden check on the same statement reports the same flaw (open-24-engine-messages §7)
    let sameFlaw := fun (f : String) => f.startsWith "hidden-checks: " && (f.splitOn s!"your statement `{n}`").length > 1
    { o with failedChecks := #[] }.clean && !o.failedChecks.isEmpty &&
    o.failedChecks.all (fun f => f.startsWith "mutation: " || sameFlaw f) &&
    o.failedChecks.any (fun f => (f.splitOn s!"`{n}` still accepts").length > 1)

#guard Outcome.parse "pass" == .ok .pass
#guard Outcome.parse "sorry" == .ok (.sorry #[])
#guard Outcome.parse "sorry and_swap or_swap" == .ok (.sorry #["and_swap", "or_swap"])
#guard Outcome.parse "error unknown-identifier Unknown identifier `x`" ==
  .ok (.error "unknown-identifier" (some "Unknown identifier `x`"))
#guard Outcome.parse "  unsolved " == .ok .unsolved
#guard Outcome.parse "parse-error" == .ok (.parseError none)
#guard Outcome.parse "axioms Classical.choice" == .ok (.axioms #["Classical.choice"])
#guard Outcome.parse "policy omega is not (available|allowed)" == .ok (.policy "omega is not (available|allowed)")
#guard (Outcome.parse "error").toBool == false
#guard (Outcome.parse "policy a(b").toBool == false
#guard (Outcome.parse "maybe").toBool == false
#guard ["pass", "sorry a b", "error k x y", "unsolved", "parse-error", "axioms A B", "linter unusedVariables",
        "refuted s1_neg", "policy x", "timeout", "survives spec"].all fun s =>
  (Outcome.parse s).map Outcome.toString == .ok s

#guard Outcome.pass.satisfiedBy {}
#guard !Outcome.pass.satisfiedBy { sorryDecls := #["A.t"] }
#guard (Outcome.sorry #[]).satisfiedBy { sorryDecls := #["A.t"] }
#guard (Outcome.sorry #["t"]).satisfiedBy { sorryDecls := #["A.t"] }
#guard !(Outcome.sorry #["t"]).satisfiedBy { sorryDecls := #["A.t", "A.u"] }
#guard Outcome.unsolved.satisfiedBy { firstError := some ("unsolved-goals", "unsolved goals\n⊢ False") }
#guard (Outcome.error "type-mismatch" (some "^mismatch")).satisfiedBy { firstError := some ("type-mismatch", "Type mismatch") } == false
#guard (Outcome.error "type-mismatch" (some "[Mm]ismatch")).satisfiedBy { firstError := some ("type-mismatch", "Type mismatch") }
#guard (Outcome.axioms #["Classical.choice"]).satisfiedBy { extraAxioms := #["Classical.choice"] }
#guard (Outcome.linter "unusedVariables").satisfiedBy { linters := #["unusedVariables"] }
#guard Outcome.timeout.satisfiedBy { timedOut := true }
#guard Observed.describe { firstError := some ("unsolved-goals", "x") } == .unsolved
#guard Observed.describe { sorryDecls := #["A.t"] } == .sorry #["A.t"]
#guard (Outcome.survives "spec").satisfiedBy { failedChecks := #["mutation: `spec` still accepts a wrong version of `fee`: x"] }
#guard !(Outcome.survives "spec").satisfiedBy { failedChecks := #["mutation: `spec` still accepts x", "witnesses: y"] }
#guard !(Outcome.survives "spec").satisfiedBy {}
#guard (Outcome.survives "spec").satisfiedBy { failedChecks := #["mutation: `spec` still accepts x",
  "hidden-checks: a hidden check failed (`H.full`): your statement `spec` does not yet say what the exercise requires: y"] }
#guard !(Outcome.survives "spec").satisfiedBy { failedChecks := #["hidden-checks: a hidden check failed (`H.full`): your statement `spec` does not yet say"] }
#guard (Outcome.error "unclassified" none).satisfiedBy { firstError := some ("", "rfl failed") }
#guard !(Outcome.error "unclassified" none).satisfiedBy
  { firstError := some ("", "rfl failed"), failedChecks := #["hidden-checks: a hidden check failed (`H.c`): x"] }

end Common
