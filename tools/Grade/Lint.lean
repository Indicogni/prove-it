-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
/-!
# Grade.Lint
Check 3, the syntax lints (AUTHORING §7.6, §7.9, §8.3 step 3). Text level: they run in the CLI
process on the learner file before anything is elaborated, on `blankCommentsAndStrings` output,
so words inside comments and strings never trigger a ban.

* Hard bans anywhere in a graded file, any item (fail): `private`, `initialize`,
  `builtin_initialize`, and the attributes `@[init]`, `@[builtin_init]`.
* `helpers` region (fail, any item): only declarations, with `@[simp]`/`@[grind]` as their only
  attributes; never `variable`, `open`, `section`, `namespace`, `end`, `universe`, `export`, nor
  anything in §7.9. A declaration under a `Hidden` namespace is refused in every region (§7.10).
* Banned constructs (§7.9) in GAP regions: fail when `banned = "gate"` or the item is a gate,
  advice otherwise. `meta = "same-file"`/`"module"` relax the metaprogramming commands in regions
  holding no locked statement. An `instance` header the starter supplies (first line of a
  statement gap) is the interface asking for one.
* Layout (§7.5): no supplied definition after the `helpers` region (a course problem).
* `lintFragment`: a hidden fragment starts with `-- @fragment`, has no `import`, and never calls a
  bare `simp`, `simp_all`, `grind`, `aesop` or `exact?` (§7.10; an authoring lint).

* Scope (§7.6): `namespace`, `section` and `end <name>` are refused in every GAP region (they would
  move the course's appended checks into another namespace).

`lintNodes` runs the same rules after elaboration on the worker's syntax nodes and tactics (the
parser's view, which no comment, string or `«…»` trick can hide), reading option and attribute
names from the source at each node, and turns the worker's `#eval` guard error (gates, see
`Worker.EvalGuard`) into a check 3 finding. The text pass stays because it runs before any
learner code does. Text-level limits: an option or attribute split over several lines is read
from its first line. Owner: GRADE builder.
-/

namespace Grade
open Common Common.Text

/-- Code tokens of one blanked line: runs of identifier characters, dots and `#`. -/
def codeTokens (line : String) : Array String := Id.run do
  let mut out := #[]
  let mut cur : List Char := []
  for ch in line.toList do
    if isIdentChar ch || ch == '.' || ch == '#' then cur := ch :: cur
    else if !cur.isEmpty then
      out := out.push (String.ofList cur.reverse)
      cur := []
  if !cur.isEmpty then out := out.push (String.ofList cur.reverse)
  return out

/-- The attribute names inside `@[…]` on one blanked line (`local`/`scoped` kept as words). -/
def attrNames (line : String) : Array String :=
  match line.splitOn "@[" with
  | [] | [_] => #[]
  | _ :: rest => rest.toArray.flatMap fun seg =>
    (((seg.splitOn "]").headD "").splitOn ",").toArray.filterMap fun a => (codeTokens a)[0]?

#guard codeTokens "  set_option pp.all true in" == #["set_option", "pp.all", "true", "in"]
#guard codeTokens "#eval (IO.println x)" == #["#eval", "IO.println", "x"]
#guard attrNames "@[simp, implemented_by foo] def f" == #["simp", "implemented_by"]
#guard attrNames "@[local simp] theorem t" == #["local"]

def hardBans : List String := ["private", "initialize", "builtin_initialize", "#exit"]
def hardAttrs : List String := ["init", "builtin_init"]

/-- Why an `#eval` with `IO` is refused (gates) or skipped (`Worker.EvalGuard`'s `--skip-io`). -/
def evalIOReason : String := "an `#eval` with `IO` runs code with side effects, so the course's checker does not run it"

private def newSyntax := "new syntax can change what a statement means"
private def runsCode := "it runs code while the file is checked"
private def unchecked := "it replaces or adds code that runs without the kernel checking it"
private def trustsCompiler := "it trusts compiled code instead of the kernel"

/-- §7.9 by token, with the reason a learner reads. -/
def bannedWords : List (String × String) := [
  ("axiom", "an `axiom` is assumed, never proved"),
  ("macro", newSyntax), ("macro_rules", newSyntax), ("syntax", newSyntax), ("notation", newSyntax),
  ("infix", newSyntax), ("infixl", newSyntax), ("infixr", newSyntax), ("prefix", newSyntax),
  ("postfix", newSyntax), ("elab", newSyntax), ("elab_rules", newSyntax),
  ("attribute", "attributes change how other declarations behave"),
  ("instance", "a new instance can change what `+`, `≤` or `=` mean in a statement"),
  ("local", "local and scoped commands change how later code is read"),
  ("scoped", "local and scoped commands change how later code is read"),
  ("native_decide", trustsCompiler), ("unsafe", "unsafe code is not checked by the kernel"),
  ("opaque", "an `opaque` hides its definition"),
  ("partial", "a `partial` function cannot be reasoned about in proofs"),
  ("run_cmd", runsCode), ("run_tac", runsCode), ("run_elab", runsCode), ("run_meta", runsCode)]

def bannedAttrs : List String := ["implemented_by", "extern", "csimp", "instance", "macro_inline",
  "command_elab", "term_elab", "tactic", "macro", "delab", "app_unexpander", "simproc", "sevalproc",
  "command_parser", "term_parser", "tactic_parser", "env_linter", "never_extract", "export"]

/-- Attributes that register code the elaborator runs (elaborators, parsers, simprocs), by name. -/
def runsCodeAttr (a : String) : Bool :=
  (["_elab", "_parser", "_delab", "_unexpander"].any fun (e : String) => a.endsWith e) || a.startsWith "builtin_"
def metaWords : List String :=
  ["macro", "macro_rules", "syntax", "notation", "infix", "infixl", "infixr", "prefix", "postfix", "elab", "elab_rules"]
def helpersOnly : List String := ["variable", "open", "section", "namespace", "end", "universe", "export"]
/-- Commands that change the scope the file sets up (refused in every GAP region). -/
def scopeWords : List String := ["namespace", "section", "end", "variable"]
def declWords : List String :=
  ["theorem", "lemma", "def", "abbrev", "instance", "structure", "inductive", "class", "opaque", "axiom"]

/-- The §7.9 constructs on one blanked line, as `(construct, reason)`. -/
def bannedOnLine (line : String) : Array (String × String) := Id.run do
  let toks := codeTokens line
  let mut out := #[]
  for h : i in [0:toks.size] do
    let t := toks[i]
    if let some (_, why) := bannedWords.find? (·.1 == t) then out := out.push (t, why)
    if t == "set_option" && !((toks[i + 1]?.getD "").startsWith "pp.") then
      out := out.push ("set_option", "options can switch checks off (for example `debug.skipKernelTC` or `maxHeartbeats 0`)")
    if t == "#eval" && toks.any (fun t => t == "IO" || t.startsWith "IO.") then
      out := out.push ("#eval", evalIOReason)
  for a in attrNames line do
    if bannedAttrs.contains a || runsCodeAttr a then out := out.push (s!"@[{a}]", unchecked)
  if (line.splitOn "+native").length > 1 || (line.splitOn "native := true").length > 1 then
    out := out.push ("decide +native", trustsCompiler)
  return out

/-- The components of a dotted name token, with `«…»` quotes removed (`«Hidden».x` gives
`["Hidden", "x"]`; a dot inside `«…»` does not split). -/
def nameComponents (tok : String) : List String := Id.run do
  let mut out : Array String := #[]
  let mut cur : List Char := []
  let mut quoted := false
  for ch in tok.toList do
    if ch == '«' then quoted := true
    else if ch == '»' then quoted := false
    else if ch == '.' && !quoted then
      out := out.push (String.ofList cur.reverse); cur := []
    else cur := ch :: cur
  return (out.push (String.ofList cur.reverse)).toList

#guard nameComponents "«Hidden».swapPair" == ["Hidden", "swapPair"]
#guard nameComponents "A.«b.c»" == ["A", "b.c"]

/-- Does a blanked line declare something (or open a namespace) whose name has a `Hidden`
component? -/
def declaresHidden (line : String) : Bool :=
  let toks := codeTokens line
  (List.range toks.size).any fun i =>
    (declWords.contains toks[i]! || toks[i]! == "namespace") &&
      (nameComponents (toks[i + 1]?.getD "")).contains "Hidden"

/-- Does a region body declare one of `names` (a locked statement)? -/
def declaresOneOf (body : Array String) (names : Array String) : Bool :=
  body.any fun l =>
    let toks := codeTokens l
    (List.range toks.size).any fun i =>
      (toks[i]! == "theorem" || toks[i]! == "lemma") && names.any (nameMatches · (toks[i + 1]?.getD ""))

/-- The message for a hard-banned word or attribute (§7.9, any item). -/
def hardMessage (t : String) : String :=
  s!"graded files may not use `{t}`" ++
    (if t == "private" then "; remove the word `private` (the grader compiles your file and the original as two different modules, so private names never match)"
     else if t == "#exit" then ": it stops checking the rest of the file, including the course's checks; remove it"
     else ": it runs code when a module is loaded, which would break grading; remove it")

def hiddenMessage : String :=
  "names under `Hidden` are reserved for the course's hidden checks; rename your declaration or namespace"

def scopeMessage (w : String) : String :=
  if w == "section" || w == "variable" then
    -- §7.6; `section` opens no namespace, so the namespace reason does not apply (red-team round 2)
    s!"`{w}` is not allowed in a GAP region: `section` and `variable` change the binders of the declarations after them; give each helper its own binders, such as `theorem h (p q : Prop) …`"
  else
    s!"`{w}` is not allowed inside a GAP region: the namespaces the file opens are part of its frame, and the course's checks run inside them; keep your code inside them"

/-- What one line holds, from the text or from the parser (`lintNodes`). -/
structure LineFacts where
  /-- §7.9 constructs with the reason a learner reads. -/
  banned : Array (String × String) := #[]
  /-- Hard-banned words and attributes (`private`, `initialize`, `#exit`, `@[init]`). -/
  hard : Array String := #[]
  /-- Attribute names. -/
  attrs : Array String := #[]
  /-- Commands of `helpersOnly` and `scopeWords` (`end` only with a name). -/
  commands : Array String := #[]
  /-- A declaration or namespace with a `Hidden` name component. -/
  hidden : Bool := false
  deriving Inhabited

/-- Check 3's verdicts for the facts of line `ln`: `(construct, message, fails)`; a construct that
does not fail is advice ("refused in gates"). -/
def judgeLine (cfg : CheckConfig) (gate : Bool) (scan : Gap.GapScan) (ln : Nat) (lf : LineFacts)
    (initOk : Bool := false) : Array (String × String × Bool) := Id.run do
  -- `meta = "module"` (§7.9): `initialize` registers the attribute, in a region with no locked
  -- statement of a file `initialize_in` names (`initOk`; open-capstone-audit-tool-requests §6)
  let moduleInit := initOk && cfg.metaMode == .module && (scan.regionAt? ln).any fun r => !declaresOneOf (scan.body r) cfg.locked
  let mut found := (lf.hard.filter fun t => !(moduleInit && t == "initialize")).map fun t => (t, hardMessage t, true)
  if lf.hidden then found := found.push ("Hidden", hiddenMessage, true)
  let some r := scan.regionAt? ln | return found
  let helpers := r.kind == .helpers
  let relax := cfg.metaMode != .none && !declaresOneOf (scan.body r) cfg.locked
  let firstLine := ((scan.body r).findIdx? (!isBlank ·)).map (r.openLine + 1 + ·)
  let interfaceInstance := r.kind == .statement && firstLine == some ln
  for (w, why) in lf.banned do
    if relax && metaWords.contains w then continue
    if w == "instance" && interfaceInstance then continue
    found := found.push (w, s!"`{w}` is not allowed {if helpers then "in the helpers region" else "in this exercise"}: {why}", helpers || gate)
  for t in lf.commands do
    if helpers && helpersOnly.contains t then
      found := found.push (t, s!"`{t}` is not allowed in the helpers region: only `theorem`, `lemma`, `def` and `abbrev` declarations go there", true)
    else if scopeWords.contains t then
      found := found.push (t, scopeMessage t, true)
  if helpers then
    for a in lf.attrs do
      if !["simp", "grind"].contains a && !bannedAttrs.contains a && !runsCodeAttr a && !hardAttrs.contains a then
        found := found.push (s!"@[{a}]", s!"`@[{a}]` is not allowed in the helpers region: only `@[simp]` and `@[grind]` are", true)
  return found

/-- Verdicts to findings, one per construct and line. -/
def toFindings (ln : Nat) (found : Array (String × String × Bool)) : Array Finding := Id.run do
  let mut seen : Array String := #[]
  let mut fs := #[]
  for (w, msg, hard) in found do
    if seen.contains w then continue
    seen := seen.push w
    fs := fs.push <| if hard then Finding.mk' .syntaxLints .fail msg (line := some ln)
      else Finding.mk' .syntaxLints .advice s!"warning (refused in gates): {msg}" (line := some ln)
  return fs

/-- The facts of one blanked line. -/
def textFacts (line : String) : LineFacts :=
  let toks := codeTokens line
  let cmd := toks[0]?.getD ""
  let commands := if helpersOnly.contains cmd && (cmd != "end" || toks.size > 1) then #[cmd]
    else toks.filter (fun t => helpersOnly.contains t && !scopeWords.contains t)
  { banned := bannedOnLine line, hard := toks.filter hardBans.contains ++ (attrNames line).filter hardAttrs.contains,
    attrs := attrNames line, commands, hidden := declaresHidden line }

/-- Check 3 on one learner file. `scan` is the learner file's GAP scan; `initOk`: the file is one
`initialize_in` names. -/
def lintFile (cfg : CheckConfig) (isGate : Bool) (scan : Gap.GapScan) (initOk : Bool := false) :
    Array Finding := Id.run do
  let lines := splitLines (blankCommentsAndStrings (joinLines scan.lines))
  let gate := isGate || cfg.banned == .gate
  let helpersClose := (scan.regions.find? (·.kind == .helpers)).map (·.closeLine)
  let mut fs : Array Finding := #[]
  for h : i in [0:lines.size] do
    let ln := i + 1
    let line := lines[i]
    let mut found := judgeLine cfg gate scan ln (textFacts line) initOk
    if let (none, some hc) := (scan.regionAt? ln, helpersClose) then
      let words := (codeTokens line).filter (!["noncomputable", "protected", "@"].contains ·)
      if ln > hc && (["def", "abbrev", "structure", "inductive", "class", "instance", "opaque"].contains (words[0]?.getD "")) then
        found := found.push ("helpers", s!"course problem: the `helpers` region (closing at line {hc}) comes before this supplied definition; supplied definitions come first (AUTHORING §7.5)", true)
    fs := fs ++ toFindings ln found
  -- a region that leaves a comment, string or `«…»` open hides everything after it (the rest of
  -- the file and the appended course checks) from Lean, while the text scan still sees the markers
  for r in scan.regions do
    unless closesEverything (joinLines (scan.lines.extract 0 (r.closeLine - 1))) do
      fs := fs.push (Finding.mk' .syntaxLints .fail
        s!"GAP {r.id} leaves a comment or string open, which hides the rest of the file from Lean; close it before the `<<< GAP {r.id}` line"
        (line := some r.closeLine))
  if fs.isEmpty then fs := #[Finding.mk' .syntaxLints .pass "no banned constructs"]
  return fs

/-- The text of `lines` from `(line, col)` to the end of that line (1-based line, column in
characters). -/
def textAt (lines : Array String) (line col : Nat) : String :=
  ((lines[line - 1]?.getD "").drop col).toString

/-- The §7.9 construct a parser node kind stands for, if any, with its reason. -/
def nodeConstruct? (kind : String) : Option String :=
  let k := (kind.splitOn ".").getLastD ""
  if kind.startsWith "Lean.Parser.Command." then
    match k with
    | "axiom" | "macro" | "macro_rules" | "syntax" | "notation" | "elab" | "elab_rules" | "attribute"
    | "instance" | "unsafe" | "opaque" | "partial" => some k
    | "mixfix" => some "infix"
    | "syntaxAbbrev" | "syntaxCat" => some "syntax"
    | _ => none
  else if kind == "Lean.runCmd" then some "run_cmd"
  else if kind == "Lean.runElab" then some "run_elab"
  else if kind == "Lean.runMeta" then some "run_meta"
  else if kind == "Lean.Parser.Term.local" then some "local"
  else if kind == "Lean.Parser.Term.scoped" then some "scoped"
  else if kind == "Lean.Parser.Tactic.nativeDecide" then some "native_decide"
  else if kind == "Lean.Parser.Tactic.runTac" then some "run_tac"
  else none

/-- The first line of the worker's `#eval` guard error (`Worker.EvalGuard`). -/
def evalGuardPrefix : String := "`#eval` is not allowed in this exercise: an `#eval` with `IO`"

/-- Check 3 again after elaboration, on the parser's view of the learner part: the worker's
syntax nodes and tactics (kinds and ranges), with option and attribute names read from the
learner's source at each node, and the worker's `#eval` guard errors. A finding the text pass
already made (same line and message) is not repeated. -/
def lintNodes (cfg : CheckConfig) (isGate : Bool) (scan : Gap.GapScan) (w : WorkerOutput)
    (already : Array Finding) (initOk : Bool := false) : Array Finding := Id.run do
  let gate := isGate || cfg.banned == .gate
  let mut facts : Array (Nat × LineFacts) := #[]
  let add := fun (acc : Array (Nat × LineFacts)) (ln : Nat) (f : LineFacts → LineFacts) =>
    match acc.findIdx? (·.1 == ln) with
    | some i => acc.modify i fun (l, x) => (l, f x)
    | none => acc.push (ln, f {})
  let nodes := (w.syntaxNodes.filter (·.part == .learner)).map (fun n => (n.kind, n.range)) ++
    (w.tactics.filter (·.part == .learner)).map (fun t => (t.kind, t.range))
  for (kind, r) in nodes do
    let src := textAt scan.lines r.line r.col
    let toks := codeTokens (blankCommentsAndStrings src)
    let k := (kind.splitOn ".").getLastD ""
    if let some c := nodeConstruct? kind then
      let why := ((bannedWords.find? (·.1 == c)).map (·.2)).getD "it runs code while the file is checked"
      facts := add facts r.line fun x => { x with banned := x.banned.push (c, why) }
    match kind with
    | "Lean.Parser.Command.private" | "Lean.Parser.Command.initialize" | "Lean.Parser.Command.exit" =>
      let word := if k == "exit" then "#exit" else if k == "initialize" then (toks[0]?.getD "initialize") else k
      facts := add facts r.line fun x => { x with hard := x.hard.push word }
    | "Lean.Parser.Command.set_option" | "Lean.Parser.Term.set_option" | "Lean.Parser.Tactic.set_option" =>
      unless (toks[1]?.getD "").startsWith "pp." do
        facts := add facts r.line fun x => { x with banned := x.banned.push ("set_option",
          "options can switch checks off (for example `debug.skipKernelTC` or `maxHeartbeats 0`)") }
    | "Lean.Parser.Term.attrInstance" =>
      let a := match toks[0]? with
        | some "local" | some "scoped" => toks[1]?.getD ""
        | some t => t
        | none => ""
      let hard := hardAttrs.contains a
      let bad := bannedAttrs.contains a || runsCodeAttr a
      facts := add facts r.line fun x =>
        { x with attrs := x.attrs.push a, hard := if hard then x.hard.push a else x.hard,
                 banned := if bad then x.banned.push (s!"@[{a}]", unchecked) else x.banned }
    | "Lean.Parser.Command.namespace" | "Lean.Parser.Command.section" | "Lean.Parser.Command.end"
    | "Lean.Parser.Command.open" | "Lean.Parser.Command.variable" | "Lean.Parser.Command.universe"
    | "Lean.Parser.Command.export" =>
      if k != "end" || toks.size > 1 then
        let hid := k == "namespace" && (nameComponents (toks[1]?.getD "")).contains "Hidden"
        facts := add facts r.line fun x =>
          { x with commands := x.commands.push k, hidden := x.hidden || hid }
    | _ => pure ()
  for m in w.messages do
    if m.part == .learner && ((m.severity == "error" && m.text.startsWith evalGuardPrefix) ||
        (m.severity == "warning" && m.text.startsWith "this `#eval` was not run while your file was checked")) then
      facts := add facts m.range.line fun x => { x with banned := x.banned.push ("#eval", evalIOReason) }
  let mut fs := #[]
  for (ln, lf) in facts do
    for f in toFindings ln (judgeLine cfg gate scan ln lf initOk) do
      unless already.any (fun g => g.line == f.line && g.message == f.message) || fs.contains f do
        fs := fs.push f
  -- what the worker's guard left out of the check (`Worker.EvalGuard`, red-team round 3): said
  -- in the output, not only in the raw log, so the learner knows that code did not run
  for m in w.messages do
    if m.part == .learner && m.severity == "warning" &&
        ((m.text.splitOn "was ignored while your file was checked").length > 1 ||
         (m.text.startsWith "this `attribute [" && (m.text.splitOn "was not run while").length > 1)) then
      fs := fs.push (Finding.mk' .syntaxLints .advice m.text (line := some m.range.line))
  return fs.qsort fun a b => a.line.getD 0 < b.line.getD 0

/-- The hidden-fragment lint (§7.10), run on `solutions/…/Hidden.lean` by `./prove check --all`. -/
def lintFragment (cfg : CheckConfig) (text : String) : Array Finding := Id.run do
  let lines := splitLines text
  let mut fs := #[]
  unless (lines[0]?.map trim) == some "-- @fragment" do
    fs := fs.push (Finding.mk' .syntaxLints .fail "course problem: a hidden fragment starts with `-- @fragment`" (line := some 1))
  let blanked := splitLines (blankCommentsAndStrings text)
  for h : i in [0:blanked.size] do
    let toks := codeTokens blanked[i]
    for j in [0:toks.size] do
      let t := toks[j]!
      let bare := ["simp", "simp_all", "grind"].contains t && toks[j + 1]? != some "only"
      if t == "import" || (cfg.metaMode == .none && (bare || t == "aesop" || t == "exact?")) then
        fs := fs.push (Finding.mk' .syntaxLints .fail
          s!"course problem: `{t}` in a hidden fragment (no imports; use `simp only […]`, `decide`, `rfl`, `omega` or explicit terms, AUTHORING §7.10)"
          (line := some (i + 1)))
  return fs

/-! Tests: `(status, line)` of every non-pass finding on a small file. -/
private def lintOf (text : String) (gate : Bool := false) (cfg : CheckConfig := { expect := .pass }) :
    Array (Status × Nat) :=
  match Gap.scan text with
  | .ok s => ((lintFile cfg gate s).filter (·.status != .pass)).map fun f => (f.status, f.line.getD 0)
  | .error _ => #[(.skipped, 0)]

private def sample (helpers proof : String) : String :=
  s!"namespace T\ndef d (n : Nat) : Nat := n\n-- >>> GAP helpers (optional): lemmas\n{helpers}\n-- <<< GAP helpers\n-- >>> GAP g1 (core): prove it\ntheorem t : d 1 = 1 := by\n{proof}\n-- <<< GAP g1\nend T\n"

#guard lintOf (sample "@[simp] theorem h : d 0 = 0 := rfl" "  rfl -- private is fine in a comment") == #[]
#guard lintOf (sample "private theorem h : d 0 = 0 := rfl" "  rfl") == #[(.fail, 4)]
#guard lintOf (sample "open Nat" "  rfl") == #[(.fail, 4)]
#guard lintOf (sample "@[reducible] def e := 1" "  rfl") == #[(.fail, 4)]
#guard lintOf (sample "set_option pp.all true" "  rfl") == #[]
#guard lintOf (sample "" "  native_decide") == #[(.advice, 8)]
#guard lintOf (sample "" "  native_decide") (gate := true) == #[(.fail, 8)]
#guard lintOf (sample "" "  set_option maxHeartbeats 0 in\n  decide +native") (gate := true) == #[(.fail, 8), (.fail, 9)]
#guard lintOf (sample "" "  rfl\ninitialize IO.println \"x\"") == #[(.fail, 9)]
#guard lintOf (sample "theorem Hidden.x : True := trivial" "  rfl") == #[(.fail, 4)]
#guard lintOf (sample "" "  rfl\n#exit") == #[(.fail, 9)]
#guard lintOf (sample "" "  rfl\n/- open") == #[(.fail, 10)]
#guard lintOf ("-- >>> GAP helpers (optional): x\n-- <<< GAP helpers\ndef late := 1\n") == #[(.fail, 3)]
#guard lintOf (sample "" "  macro_rules | `(x) => `(y)") (cfg := { expect := .pass, metaMode := .sameFile }) == #[]
#guard lintOf (sample "" "  macro_rules | `(x) => `(y)") (cfg := { expect := .pass, metaMode := .sameFile, locked := #["t"] }) == #[(.advice, 8)]
#guard lintOf (sample "" "  rfl\nend T\nnamespace D\nnamespace T") == #[(.fail, 9), (.fail, 10), (.fail, 11)]
#guard lintOf (sample "" "  rfl\nnamespace Hidden") == #[(.fail, 9), (.fail, 9)]
#guard lintOf (sample "def «Hidden».x := 1" "  rfl") == #[(.fail, 4)]
#guard lintOf (sample "" "  rfl\ntheorem «/-» : True := trivial\nset_option maxHeartbeats 0\ntheorem «-/» : True := trivial") (gate := true) == #[(.fail, 10)]
#guard lintOf (sample "" "  rfl\ndef «\"» := 0\nset_option debug.skipKernelTC true\ndef «x\"» := 0") (gate := true) == #[(.fail, 10)]
#guard lintOf (sample "" "  rfl\ndef «\"» := 0 /- open") == #[(.fail, 10)]
#guard (lintFragment { expect := .pass } "-- @fragment\nexample : True := by simp\nexample : 1 = 1 := by simp only []").size == 1

end Grade
