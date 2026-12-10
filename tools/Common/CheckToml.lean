-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lake.Toml
import Common.Basic
import Common.Text
import Common.Outcome
/-!
# Common.CheckToml
The protected `check.toml` header of every graded item (AUTHORING §7.8): its schema, a strict
decoder on top of Lake's TOML parser (unknown keys, wrong types and out-of-range values are
rejected before anything the learner wrote is elaborated), and the context-free authoring rules.
FROZEN (tools/ARCHITECTURE.md).
-/

namespace Common
open Lake.Toml (Value Table loadToml)

inductive AxiomPolicy where
  | standard
  | constructive
  /-- An explicit list (demos with `expect` only). -/
  | explicit (names : Array String)
  /-- The standard axioms plus the one certificate axiom `bv_decide` adds for the theorem itself
  (`<thm>._native.bv_decide.ax_<n>`), never another native axiom (open-23-engine-requests §1). -/
  | bvDecide
  deriving Repr, BEq, Inhabited

inductive Hypotheses where
  | allUsed
  | off (reason : String)
  /-- Every hypothesis used, except in the named locked theorems (an AI item's evidence):
  `hypotheses = { off = ["a", "b"], reason = "…" }`. -/
  | offFor (names : Array String) (reason : String)
  deriving Repr, BEq, Inhabited

inductive MetaMode where
  | none
  | sameFile
  | module
  deriving Repr, BEq, Inhabited

inductive BannedMode where
  | default
  | gate
  deriving Repr, BEq, Inhabited

inductive WitnessSpec where
  /-- Not given. Allowed only when the goal is not `pass` (see `authoringProblems`). -/
  | unspecified
  | names (ns : Array String)
  | none (reason : String)
  deriving Repr, BEq, Inhabited

structure MutationSpec where
  spec : String
  impl : String
  inputs : String
  max : Nat := 12
  deriving Repr, BEq, Inhabited

/-- One `check.toml`. Field names are the camelCase of the TOML keys (`meta` is `metaMode`,
because `meta` is a keyword). -/
structure CheckConfig where
  expect : Outcome
  goal : Option Outcome := none
  locked : Array String := #[]
  /-- `[statement, negation]` theorem pairs (§7.8 `either` slots). Which one is true is read from
  the protected solution, never from the order here (the learner can read this file). -/
  either : Array (String × String) := #[]
  learnerDefs : Array String := #[]
  learnerStatements : Array String := #[]
  kills : Array String := #[]
  witness : WitnessSpec := .unspecified
  hypotheses : Hypotheses := .allUsed
  metaMode : MetaMode := .none
  search : Bool := false
  axioms : AxiomPolicy := .standard
  /-- Per-theorem allow-lists that replace `axioms` for the named graded theorems
  (`axioms_by_name = { not_or_split = "constructive" }`). -/
  axiomsByName : Array (String × AxiomPolicy) := #[]
  /-- `witness_applies = { w = "thm" }`: the proof term of witness `w` must apply theorem `thm`
  (its head constant, after `by` blocks and `id` are unfolded). -/
  witnessApplies : Array (String × String) := #[]
  /-- `none`: the package default (`Package.defaultImports`). -/
  imports : Option (Array String) := none
  forbidConstants : Array String := #[]
  vocabulary : Array String := #[]
  /-- `vocabulary` was given, possibly as `[]` (the logical core only, open-12-04-vocabulary §2). -/
  vocabularySet : Bool := false
  /-- `vocabulary_deny = ["Dvd.dvd"]`: logical-core names refused in this item (check 11). -/
  vocabularyDeny : Array String := #[]
  /-- `vocabulary_by_name = { spec = ["LT.lt"] }`: the vocabulary of one learner definition or
  statement, in place of `vocabulary` (open-CP3S-requests §4: one shared list let `spec` use what
  the definition beside it needs). -/
  vocabularyByName : Array (String × Array String) := #[]
  tacticsDeny : Array String := #[]
  tacticsAllow : Array String := #[]
  /-- Skill checks (open-04-gate-skill-checks), all in check 12 on the learner's regions:
  `constructs_deny` (construct ids or syntax kinds refused in the item), `constructs_deny_by_name`
  (the same for one theorem), `tactics_require` (each listed tactic must occur in the learner's
  part of that theorem), `term_only` (no `by` and no tactic in the learner's part of those
  theorems), `forbid_local` (the theorem may not cite these declarations of the file, directly
  or through a learner helper) and `names_used` (each name must occur in the learner's part). -/
  constructsDeny : Array String := #[]
  constructsDenyByName : Array (String × Array String) := #[]
  tacticsRequire : Array (String × Array String) := #[]
  termOnly : Array String := #[]
  forbidLocal : Array (String × Array String) := #[]
  /-- Per theorem, the names its proof must use; an entry `"a | b"` (written `["a", "b"]` inside
  the list) is met by either. Read on the elaborated proof (open-23-names-used-dot-notation). -/
  namesUsed : Array (String × Array String) := #[]
  /-- `constructs_deny_types`: no constant the learner's proofs use (helpers included) may have a
  type that mentions one of these (open-35-type-based-deny). -/
  constructsDenyTypes : Array String := #[]
  /-- `constructs_allow`: library constants that a `constructs_deny` namespace entry (`"Lean.Elab.Tactic.*"`,
  every constant under it) leaves allowed (open-44-deny-namespaces §1). -/
  constructsAllow : Array String := #[]
  /-- `initialize_in = ["Audit/Attr.lean"]` (`meta = "module"` only): the item files, relative to
  the item folder, whose regions with no locked statement may hold `initialize` (§7.9); in every
  other file it stays a hard ban (open-capstone-audit-tool-requests §6). -/
  initializeIn : Array String := #[]
  /-- `constructs_deny_reason = "…"`: the exercise's reason, printed once after its denied lines
  (open-01-engine-messages §6.1). -/
  constructsDenyReason : Option String := none
  /-- `tactics_deny_by_name = { thm = [...] }`: `tactics_deny` for the learner's part of one
  theorem (open-07-engine-requests §2, open-10-engine-requests §6.4). -/
  tacticsDenyByName : Array (String × Array String) := #[]
  /-- `one_tactic = ["goal3"]`: the learner's part of each theorem is a single tactic (gate 10:
  pick the tactic whose territory fits; the grader runs the choice). -/
  oneTactic : Array String := #[]
  /-- `max_tactics = { thm = 2 }`: the learner's part of `thm` holds at most that many tactics
  (open-CP3S-requests §4: "at most two steps"). -/
  maxTactics : Array (String × Nat) := #[]
  banned : BannedMode := .default
  mutation : Option MutationSpec := none
  libs : Array String := #[]
  hidden : Option String := none
  timeout : Nat := defaultTimeout
  /-- `timeout_reason = "…"`: why the item needs more than `maxTimeout` seconds. -/
  timeoutReason : Option String := none
  heartbeats : Nat := heartbeatCap
  lab : Option String := none
  /-- `helpers_checked = ["spend_le"]`: learner helpers the hidden checks may name (the item asks
  for a lemma of that name, open-11-04-ex2-helper). -/
  helpersChecked : Array String := #[]
  /-- `simp_args = "all-used"`: a `simp` argument the linter reports as unused fails check 12
  (open-10-engine-requests §5.1). -/
  simpArgsAllUsed : Bool := false
  /-- `warnings = "deny-deprecated"`: a deprecation warning in the learner's lines fails check 12,
  naming the replacement Lean prints (open-45-engine-requests §3). -/
  denyDeprecated : Bool := false
  /-- `version_scoped = true` in a demo's sidecar: the behaviour it pins may change with the
  toolchain (§9.1, §9.5; open-12-requests §7). -/
  versionScoped : Bool := false
  deriving Repr, BEq, Inhabited

/-- Every key §7.8 defines. Anything else is rejected. -/
def checkTomlKeys : Array String := #[
  "expect", "goal", "locked", "either", "learner_defs", "learner_statements", "kills", "witness",
  "witness_applies", "hypotheses", "meta", "search", "axioms", "axioms_by_name", "imports",
  "forbid_constants", "vocabulary", "tactics_deny", "tactics_allow", "banned", "mutation", "libs",
  "hidden", "timeout", "timeout_reason", "heartbeats", "lab",
  "constructs_deny", "constructs_deny_by_name", "tactics_require", "term_only", "forbid_local", "names_used",
  "one_tactic", "max_tactics", "constructs_deny_reason", "tactics_deny_by_name", "vocabulary_deny", "vocabulary_by_name", "version_scoped", "helpers_checked", "simp_args", "constructs_deny_types", "constructs_allow", "warnings", "initialize_in"]

namespace CheckToml

private def typeName : Value → String
  | .string .. => "a string"
  | .integer .. => "an integer"
  | .float .. => "a float"
  | .boolean .. => "a boolean"
  | .dateTime .. => "a date-time"
  | .array .. => "an array"
  | .table' .. => "a table"

private def str (k : String) : Value → Except String String
  | .string _ s => .ok s
  | v => .error s!"`{k}` must be a string, found {typeName v}"

private def strArray (k : String) : Value → Except String (Array String)
  | .array _ xs => xs.mapM fun
    | .string _ s => .ok s
    | v => .error s!"`{k}` must be an array of strings, found {typeName v} inside"
  | v => .error s!"`{k}` must be an array of strings, found {typeName v}"

private def nat (k : String) : Value → Except String Nat
  | .integer _ n => if n ≥ 0 then .ok n.toNat else .error s!"`{k}` must not be negative"
  | v => .error s!"`{k}` must be an integer, found {typeName v}"

private def bool (k : String) : Value → Except String Bool
  | .boolean _ b => .ok b
  | v => .error s!"`{k}` must be true or false, found {typeName v}"

private def outcome (k : String) (v : Value) : Except String Outcome := do
  match Outcome.parse (← str k v) with
  | .ok o => .ok o
  | .error e => .error s!"`{k}`: {e}"

/-- `"none reason=…"` / `"off reason=…"` with a non-empty reason. -/
private def reasonAfter (k word s : String) : Except String String :=
  match Text.dropPrefix? (Text.trim s) (word ++ " reason=") with
  | some r => if (Text.trim r).isEmpty then .error s!"`{k}`: the reason is empty" else .ok (Text.trim r)
  | none => .error s!"`{k}` must be an array or \"{word} reason=…\""

private def decodeTable (t : Table) : Except String CheckConfig := do
  for key in t.keys do
    unless checkTomlKeys.contains key.toString do
      throw s!"unknown key `{key}` (the keys are listed in AUTHORING §7.8)"
  let get? (k : String) : Option Value := t.find? (Lean.Name.mkSimple k)
  let some ev := get? "expect" | throw "`expect` is required"
  let mut c : CheckConfig := { expect := ← outcome "expect" ev }
  if let some v := get? "goal" then c := { c with goal := some (← outcome "goal" v) }
  if let some v := get? "locked" then c := { c with locked := ← strArray "locked" v }
  if let some v := get? "either" then
    let pairs ← match v with
      | .array _ xs => xs.mapM fun x => do
          let ys ← strArray "either" x
          if h : ys.size = 2 then pure (ys[0], ys[1])
          else throw "`either` must be an array of [statement, negation] pairs"
      | v => throw s!"`either` must be an array of pairs, found {typeName v}"
    c := { c with either := pairs }
  if let some v := get? "learner_defs" then c := { c with learnerDefs := ← strArray "learner_defs" v }
  if let some v := get? "learner_statements" then
    c := { c with learnerStatements := ← strArray "learner_statements" v }
  if let some v := get? "kills" then c := { c with kills := ← strArray "kills" v }
  if let some v := get? "witness" then
    let w ← match v with
      | .string _ s => WitnessSpec.none <$> reasonAfter "witness" "none" s
      | v => WitnessSpec.names <$> strArray "witness" v
    c := { c with witness := w }
  if let some v := get? "hypotheses" then
    let h ← match v with
      | .table' _ ht =>
        for key in ht.keys do
          unless #["default", "off", "reason"].contains key.toString do
            throw s!"unknown key `hypotheses.{key}` (the keys are default, off and reason)"
        if let some d := ht.find? `default then
          unless (← str "hypotheses.default" d) == "all-used" do
            throw "`hypotheses.default` can only be \"all-used\"; write `hypotheses = \"off reason=…\"` to turn the check off for the whole item"
        let some o := ht.find? `off | throw "`hypotheses.off` is required in the table form"
        let names ← strArray "hypotheses.off" o
        if names.isEmpty then throw "`hypotheses.off` names at least one locked theorem"
        let some r := ht.find? `reason | throw "`hypotheses.reason` is required: say why those theorems keep a hypothesis unused"
        let r ← str "hypotheses.reason" r
        if (Text.trim r).isEmpty then throw "`hypotheses.reason` is empty"
        pure (Hypotheses.offFor names (Text.trim r))
      | v =>
        let s ← str "hypotheses" v
        if Text.trim s == "all-used" then pure Hypotheses.allUsed
        else Hypotheses.off <$> reasonAfter "hypotheses" "off" s
    c := { c with hypotheses := h }
  if let some v := get? "meta" then
    let m ← match ← str "meta" v with
      | "none" => pure MetaMode.none
      | "same-file" => pure .sameFile
      | "module" => pure .module
      | s => throw s!"`meta` must be none, same-file or module, found `{s}`"
    c := { c with metaMode := m }
  if let some v := get? "search" then c := { c with search := ← bool "search" v }
  if let some v := get? "axioms" then
    let a ← match v with
      | .string _ "standard" => pure AxiomPolicy.standard
      | .string _ "constructive" => pure .constructive
      | .string _ "bv_decide" => pure .bvDecide
      | .string _ s => throw s!"`axioms` must be standard, constructive, bv_decide or a list, found `{s}`"
      | v => AxiomPolicy.explicit <$> strArray "axioms" v
    c := { c with axioms := a }
  if let some v := get? "axioms_by_name" then
    let .table' _ at_ := v | throw s!"`axioms_by_name` must be an inline table, found {typeName v}"
    let mut out := #[]
    for (key, x) in at_.items do
      let k := s!"axioms_by_name.{key}"
      let a ← match x with
        | .string _ "standard" => pure AxiomPolicy.standard
        | .string _ "constructive" => pure .constructive
        | .string _ "bv_decide" => pure .bvDecide
        | .string _ s => throw s!"`{k}` must be standard, constructive or bv_decide, found `{s}`"
        | v => throw s!"`{k}` must be standard, constructive or bv_decide, found {typeName v}"
      out := out.push (key.toString (escape := false), a)
    c := { c with axiomsByName := out }
  if let some v := get? "witness_applies" then
    let .table' _ wt := v | throw s!"`witness_applies` must be an inline table, found {typeName v}"
    let mut out := #[]
    for (key, x) in wt.items do
      out := out.push (key.toString (escape := false), ← str s!"witness_applies.{key}" x)
    c := { c with witnessApplies := out }
  if let some v := get? "imports" then c := { c with imports := some (← strArray "imports" v) }
  if let some v := get? "forbid_constants" then
    c := { c with forbidConstants := ← strArray "forbid_constants" v }
  if let some v := get? "vocabulary" then c := { c with vocabulary := ← strArray "vocabulary" v, vocabularySet := true }
  if let some v := get? "vocabulary_deny" then c := { c with vocabularyDeny := ← strArray "vocabulary_deny" v }
  if let some v := get? "tactics_deny" then c := { c with tacticsDeny := ← strArray "tactics_deny" v }
  if let some v := get? "tactics_allow" then c := { c with tacticsAllow := ← strArray "tactics_allow" v }
  -- `{ theorem = ["a", "b"] }` tables of the skill checks
  let byName := fun (k : String) => do
    let some v := get? k | pure #[]
    let .table' _ t := v | throw s!"`{k}` must be an inline table of string arrays, found {typeName v}"
    t.items.mapM fun (key, x) => do pure (key.toString (escape := false), ← strArray s!"{k}.{key}" x)
  if let some v := get? "constructs_deny" then c := { c with constructsDeny := ← strArray "constructs_deny" v }
  if let some v := get? "constructs_allow" then c := { c with constructsAllow := ← strArray "constructs_allow" v }
  if let some v := get? "initialize_in" then
    unless c.metaMode == .module do throw "`initialize_in` needs `meta = \"module\"`: only a module item compiles a file whose `initialize` runs"
    c := { c with initializeIn := ← strArray "initialize_in" v }
  c := { c with vocabularyByName := ← byName "vocabulary_by_name" }
  if let some v := get? "term_only" then c := { c with termOnly := ← strArray "term_only" v }
  if let some v := get? "one_tactic" then c := { c with oneTactic := ← strArray "one_tactic" v }
  if let some v := get? "max_tactics" then
    let .table' _ mt := v | throw s!"`max_tactics` must be an inline table, found {typeName v}"
    let mut out := #[]
    for (key, x) in mt.items do
      let n ← nat s!"max_tactics.{key}" x
      unless n > 0 do throw s!"`max_tactics.{key}` must be at least 1"
      out := out.push (key.toString (escape := false), n)
    c := { c with maxTactics := out }
  if let some v := get? "constructs_deny_reason" then c := { c with constructsDenyReason := some (← str "constructs_deny_reason" v) }
  c := { c with constructsDenyByName := ← byName "constructs_deny_by_name", tacticsRequire := ← byName "tactics_require",
                forbidLocal := ← byName "forbid_local", tacticsDenyByName := ← byName "tactics_deny_by_name" }
  -- `names_used`: an inner list is a set of alternatives (open-35-names-used-applied, round 2)
  if let some v := get? "names_used" then
    let .table' _ t := v | throw s!"`names_used` must be an inline table of arrays, found {typeName v}"
    c := { c with namesUsed := ← t.items.mapM fun (key, x) => do
      let k := s!"names_used.{key}"
      let .array _ xs := x | throw s!"`{k}` must be an array, found {typeName x}"
      let ns ← xs.mapM fun y => match y with
        | .string _ s => pure s
        | .array .. => do return " | ".intercalate (← strArray k y).toList
        | y => throw s!"`{k}` must hold names or lists of alternative names, found {typeName y}"
      pure (key.toString (escape := false), ns) }
  if let some v := get? "constructs_deny_types" then c := { c with constructsDenyTypes := ← strArray "constructs_deny_types" v }
  if let some v := get? "banned" then
    let b ← match ← str "banned" v with
      | "default" => pure BannedMode.default
      | "gate" => pure .gate
      | s => throw s!"`banned` must be default or gate, found `{s}`"
    c := { c with banned := b }
  if let some v := get? "mutation" then
    let .table' _ mt := v | throw s!"`mutation` must be an inline table, found {typeName v}"
    for key in mt.keys do
      unless #["spec", "impl", "inputs", "max"].contains key.toString do
        throw s!"unknown key `mutation.{key}`"
    let field (k : String) : Except String String := do
      let some x := mt.find? (Lean.Name.mkSimple k) | throw s!"`mutation.{k}` is required"
      str s!"mutation.{k}" x
    let mx ← match mt.find? `max with
      | some x => nat "mutation.max" x
      | none => pure 12
    if mx > 12 then throw "`mutation.max` is at most 12 (§8.8)"
    c := { c with mutation := some { spec := ← field "spec", impl := ← field "impl",
                                     inputs := ← field "inputs", max := mx } }
  if let some v := get? "libs" then c := { c with libs := ← strArray "libs" v }
  if let some v := get? "hidden" then c := { c with hidden := some (← str "hidden" v) }
  if let some v := get? "timeout_reason" then c := { c with timeoutReason := some (← str "timeout_reason" v) }
  if let some v := get? "timeout" then
    let n ← nat "timeout" v
    let cap := if c.timeoutReason.isSome then maxTimeoutWithReason else maxTimeout
    unless 0 < n && n ≤ cap do
      throw s!"`timeout` must be between 1 and {maxTimeout} seconds, or up to {maxTimeoutWithReason} with a `timeout_reason`"
    c := { c with timeout := n }
  if let some v := get? "heartbeats" then
    let n ← nat "heartbeats" v
    unless 0 < n && n ≤ heartbeatCap do
      throw s!"`heartbeats` may be lowered, never raised above the course cap {heartbeatCap}"
    c := { c with heartbeats := n }
  if let some v := get? "lab" then c := { c with lab := some (← str "lab" v) }
  if let some v := get? "helpers_checked" then c := { c with helpersChecked := ← strArray "helpers_checked" v }
  if let some v := get? "simp_args" then
    unless (← str "simp_args" v) == "all-used" do throw "`simp_args` must be \"all-used\""
    c := { c with simpArgsAllUsed := true }
  if let some v := get? "warnings" then
    unless (← str "warnings" v) == "deny-deprecated" do throw "`warnings` must be \"deny-deprecated\""
    c := { c with denyDeprecated := true }
  if let some v := get? "version_scoped" then
    let .boolean _ b := v | throw s!"`version_scoped` must be true or false, found {typeName v}"
    c := { c with versionScoped := b }
  return c

end CheckToml

namespace CheckConfig

/-- Decode a parsed TOML table. -/
def ofTable (t : Table) : Except String CheckConfig := CheckToml.decodeTable t

/-- Parse `check.toml` text. Errors carry `fileName` and the TOML position. -/
def parse (text : String) (fileName : String := "check.toml") : IO (Except String CheckConfig) := do
  let ictx := Lean.Parser.mkInputContext text fileName
  match (← (loadToml ictx).toBaseIO) with
  | .ok t => return (ofTable t).mapError (s!"{fileName}: " ++ ·)
  | .error log =>
    let msgs ← log.toList.mapM (·.toString)
    return .error (Text.trim ("\n".intercalate msgs))

def load (path : System.FilePath) : IO (Except String CheckConfig) := do
  unless (← path.pathExists) do return .error s!"{path}: missing check.toml"
  parse (← IO.FS.readFile path) path.toString

def _root_.Common.AxiomPolicy.allowed : AxiomPolicy → Array String
  | .standard => standardAxioms
  | .constructive => constructiveAxioms
  | .explicit ns => standardAxioms ++ ns
  | .bvDecide => standardAxioms.push bvDecideCertificate

/-- The axioms graded theorems may depend on. -/
def allowedAxioms (c : CheckConfig) : Array String := c.axioms.allowed

/-- The axioms one graded theorem may depend on: its `axioms_by_name` entry (matched like header
names, by suffix), else the item's `axioms`. -/
def allowedAxiomsFor (c : CheckConfig) (decl : String) : Array String :=
  match c.axiomsByName.find? fun (n, _) => nameMatches n decl with
  | some (_, a) => a.allowed
  | none => c.allowedAxioms

/-- The locked theorems whose unused hypotheses are not reported (`hypotheses` table form). -/
def hypothesesOff (c : CheckConfig) : Array String :=
  match c.hypotheses with
  | .offFor ns _ => ns
  | _ => #[]

/-- Is the hypotheses check on for at least some locked theorem? -/
def hypothesesChecked (c : CheckConfig) : Bool := !(c.hypotheses matches .off _)

/-- Import roots the learner file may use. -/
def importRoots (c : CheckConfig) (pkg : Package) : Array String :=
  c.imports.getD pkg.defaultImports

/-- Every declaration name the header mentions (for existence checks against the challenge). -/
def headerNames (c : CheckConfig) : Array String :=
  c.locked ++ c.kills ++ c.learnerDefs ++ c.learnerStatements ++
  (match c.witness with | .names ns => ns | _ => #[]) ++
  c.either.flatMap (fun (a, b) => #[a, b])

/-- Context-free authoring rules of §7.8. Item-kind rules (a starter needs `goal`, …) are the
CLI's `dev` lints. -/
def authoringProblems (c : CheckConfig) : Array String := Id.run do
  let mut ps := #[]
  if c.goal == some .pass && c.witness == .unspecified then
    ps := ps.push "a `pass` goal needs `witness = [...]` or `witness = \"none reason=…\"`"
  -- a definition written from prose is graded by kills (§5.1 kind 5), or by hidden checks and
  -- mutation (kind 6 and kind 4, CP2's `spec`)
  if !c.learnerDefs.isEmpty && c.kills.isEmpty && c.hidden.isNone && c.mutation.isNone then
    ps := ps.push "an item with `learner_defs` needs `kills` (or hidden checks that test the definition)"
  if !(c.learnerDefs.isEmpty && c.learnerStatements.isEmpty) && !c.vocabularySet then
    ps := ps.push "an item with `learner_defs` or `learner_statements` needs `vocabulary`"
  if (c.axioms matches .explicit _) && c.goal.isSome then
    ps := ps.push "an explicit `axioms` list is for demos with `expect` only"
  if !c.tacticsAllow.isEmpty && c.goal.isSome then
    ps := ps.push "`tactics_allow` is only for teaching demos"
  let graded := c.locked ++ c.kills
  for (n, _) in c.axiomsByName do
    unless graded.contains n do
      ps := ps.push s!"`axioms_by_name.{n}` names no theorem in `locked` or `kills`"
  -- the by-name skill checks may name any declaration of the challenge (open-01-engine-messages
  -- §5); `dev gen` checks the names against the solution (`Prove.byNameProblems`)
  for n in c.hypothesesOff do
    unless c.locked.contains n do
      ps := ps.push s!"`hypotheses.off` names `{n}`, which is not in `locked`"
  for (a, b) in c.either do
    for n in [a, b] do
      unless c.locked.contains n do
        ps := ps.push s!"`either` slot `{n}` must also be in `locked` (its statement is supplied)"
    if a == b then ps := ps.push s!"`either` pair [{a}, {b}] names one theorem twice"
  let witnesses := match c.witness with | .names ns => ns | _ => #[]
  for (w, t) in c.witnessApplies do
    unless witnesses.contains w do
      ps := ps.push s!"`witness_applies.{w}` names no witness in `witness`"
    unless c.locked.contains t do
      ps := ps.push s!"`witness_applies.{w}` must name a theorem in `locked`, found `{t}`"
  return ps

end CheckConfig

-- Build-time tests (they run whenever this module is compiled).
#eval show IO Unit from do
  let full := "expect      = \"sorry\"
goal        = \"pass\"
locked      = [\"and_swap\", \"or_swap\"]
either      = [[\"s1\", \"s1_neg\"]]
learner_defs       = [\"EventuallyPositive\"]
learner_statements = [\"spec\"]
kills       = [\"holds_ref\", \"kills_m1\"]
witness     = [\"hyps_sat\"]
hypotheses  = \"all-used\"
meta        = \"none\"
search      = false
axioms      = \"constructive\"
imports     = [\"Init\", \"Std\"]
forbid_constants = [\"Nat.exists_infinite_primes\"]
vocabulary  = [\"Sorted\", \"List.Perm\"]
tactics_deny  = [\"omega\"]
tactics_allow = []
banned      = \"gate\"
mutation    = { spec = \"spec\", impl = \"insertImpl\", inputs = \"Hidden.inputs\", max = 12 }
libs        = [\"Lib.v1\", \"Lib.v2\"]
hidden      = \"Hidden.lean\"
timeout     = 60
heartbeats  = 200000
lab         = \"proof-theater\"
"
  let c ← match ← CheckConfig.parse full with
    | .ok c => pure c
    | .error e => throw (IO.userError e)
  unless c.goal == some .pass && c.locked == #["and_swap", "or_swap"] && c.either == #[("s1", "s1_neg")]
      && c.axioms == .constructive && c.banned == .gate && c.witness == .names #["hyps_sat"]
      && c.mutation == some { spec := "spec", impl := "insertImpl", inputs := "Hidden.inputs" }
      && c.allowedAxioms == constructiveAxioms do
    throw (IO.userError s!"check.toml decode mismatch: {repr c}")
  -- each of these must be rejected
  for bad in ["goal = \"pass\"",                        -- no expect
              "expect = \"pass\"\nextra = 1",           -- unknown key
              "expect = \"pass\"\nlocked = \"x\"",      -- wrong type
              "expect = \"pass\"\ntimeout = 500",       -- above the maximum
              "expect = \"pass\"\ntimeout = 700\ntimeout_reason = \"slow\"",  -- above it even with a reason
              "expect = \"pass\"\nheartbeats = 400000", -- above the cap
              "expect = \"bogus\"",                     -- outcome grammar
              "expect = \"pass\"\nwitness = \"none\"",  -- reason missing
              "expect = \"pass\"\neither = [[\"a\"]]",  -- not a pair
              "expect = \"pass\"\nmutation = { spec = \"s\" }",
              "expect = "] do
    if let .ok _ ← CheckConfig.parse bad then
      throw (IO.userError s!"check.toml should have been rejected:\n{bad}")
  let some c ← (CheckConfig.parse "expect = \"sorry\"\ngoal = \"pass\"\n").map (·.toOption)
    | throw (IO.userError "minimal check.toml rejected")
  unless c.authoringProblems.size == 1 do throw (IO.userError "missing witness not reported")
  -- per-theorem tables: axioms_by_name, the hypotheses table, witness_applies
  let some c ← (CheckConfig.parse "expect = \"sorry\"\ngoal = \"pass\"\nlocked = [\"a\", \"b\"]\nwitness = [\"w\"]\naxioms = \"standard\"\naxioms_by_name = { a = \"constructive\" }\nhypotheses = { off = [\"b\"], reason = \"evidence\" }\nwitness_applies = { w = \"a\" }\n").map (·.toOption)
    | throw (IO.userError "per-theorem tables rejected")
  unless c.allowedAxiomsFor "M.a" == constructiveAxioms && c.allowedAxiomsFor "M.b" == standardAxioms &&
      c.hypothesesOff == #["b"] && c.hypothesesChecked && c.witnessApplies == #[("w", "a")] &&
      c.authoringProblems.isEmpty do
    throw (IO.userError s!"per-theorem tables decoded wrongly: {repr c}")
  for bad in ["expect = \"pass\"\naxioms_by_name = { a = \"loose\" }",
              "expect = \"pass\"\nhypotheses = { off = [\"a\"] }",
              "expect = \"pass\"\nhypotheses = { off = [], reason = \"x\" }",
              "expect = \"pass\"\nhypotheses = { default = \"off\", off = [\"a\"], reason = \"x\" }",
              "expect = \"pass\"\nwitness_applies = { w = 1 }"] do
    if let .ok _ ← CheckConfig.parse bad then
      throw (IO.userError s!"check.toml should have been rejected:\n{bad}")
  -- a quoted dotted key names a declaration, unescaped (open-02-requests §9)
  let some c ← (CheckConfig.parse "expect = \"pass\"\nforbid_local = { \"A.b.c\" = [\"A.d\"] }\n").map (·.toOption)
    | throw (IO.userError "dotted forbid_local key rejected")
  unless c.forbidLocal == #[("A.b.c", #["A.d"])] do throw (IO.userError s!"dotted key decoded as {repr c.forbidLocal}")
  let some c ← (CheckConfig.parse "expect = \"pass\"\nlocked = [\"a\"]\naxioms_by_name = { z = \"constructive\" }\n").map (·.toOption)
    | throw (IO.userError "axioms_by_name with an unknown name rejected by the decoder")
  unless c.authoringProblems.size == 1 do throw (IO.userError "axioms_by_name on an unknown theorem not reported")

end Common
