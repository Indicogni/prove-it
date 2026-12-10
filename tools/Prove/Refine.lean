-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
/-!
# Prove.Refine
Shaping one file's findings for a learner before they are printed (AUTHORING §7.6, §8.5 "each
check names the line, the declaration and, for gates, the remediation lesson"), from red-team
round 1:

* **One cause, one line.** A `sorry` that Lean inserted after an error in the same declaration is
  not reported again as "still contains `sorry`"; hidden checks that only inherit the learner's
  errors, gaps or axioms are folded into one line without a remediation lesson; a GAP that leaves
  a comment open (check 3) replaces the hidden-check and witness lines it caused.
* **Progress, not breakage.** With some gaps done and others still marked, the result is a
  progress line (`progress`), and the unfinished gaps' `sorry` and the hidden checks that wait on
  them are not listed. A finished answer that kept its marker gets §7.6's message.
* **Targeted hints** for common slips: `lemma` (Mathlib's word) for `theorem`.

Pure functions over the worker output and the findings. Owner: CLI builder.
-/

namespace Prove
open Common

/-- Is `line` inside `r` (1-based, inclusive)? -/
private def inRange (r : Common.Range) (line : Nat) : Bool := r.line ≤ line && line ≤ r.endLine

/-- Learner declarations that hold an error, with the error's line. -/
def declsWithErrors (w : WorkerOutput) : Array (String × Nat) :=
  w.learnerDecls.filterMap fun d =>
    match d.range with
    | some r => ((w.errors .learner).find? (inRange r ·.range.line)).map fun m => (d.name, m.range.line)
    | none => none

/-- The GAP region holding a line, if any. -/
private def regionOf? (scan : Gap.GapScan) (line : Nat) : Option Gap.GapRegion :=
  scan.regions.find? fun r => r.openLine < line && line < r.closeLine

/-- The progress line for a file with some gaps done and some still marked; `none` when no gap
is done yet. A gap holding a line in `changed` (its locked statement was edited) is not done
(red-team round 3: "g1 done" stood next to a statement-lock failure for g1). -/
def progressLine (scan : Gap.GapScan) (changed : Array Nat := #[]) (exempt : Array String := #[])
    (refused : Array (Nat × String) := #[]) : Option String := Id.run do
  let gaps := scan.regions.filter fun r => r.kind != .helpers && !exempt.contains r.id
  let left := gaps.filter scan.hasMarker
  let edited := fun (r : Gap.GapRegion) => changed.any fun l => r.openLine < l && l < r.closeLine
  -- a gap that holds a line the policy refuses is not done either (Phase 5: "g1 done" stood above
  -- "policy: exact? is not allowed"); a search tactic says what to put in its place
  let refusal := fun (r : Gap.GapRegion) => refused.find? fun (l, _) => r.openLine < l && l < r.closeLine
  let bad := gaps.filter fun r => !scan.hasMarker r && edited r
  let held := gaps.filter fun r => !scan.hasMarker r && !edited r && (refusal r).isSome
  let done := gaps.filter fun r => !scan.hasMarker r && !edited r && (refusal r).isNone
  if (done.isEmpty && bad.isEmpty && held.isEmpty) || left.isEmpty then return none
  let ids := fun (rs : Array Gap.GapRegion) => ", ".intercalate (rs.map (·.id)).toList
  let heldText := fun (r : Gap.GapRegion) =>
    let m := ((refusal r).map (·.2)).getD ""
    let word := (((m.drop 1).toString.splitOn "`").headD "").splitOn " " |>.headD ""
    if (m.splitOn "searches and prints a suggestion").length > 1 then s!"{r.id}: replace `{word}` with the line it prints"
    else s!"{r.id}: not done, `{word}` is refused here (see below)"
  let parts := (if done.isEmpty then [] else [s!"{ids done} done"]) ++ (held.map heldText).toList ++
    (if bad.isEmpty then [] else [s!"{ids bad} not done: {if bad.size == 1 then "its statement was" else "their statements were"} changed (see below)"])
  return some s!"{"; ".intercalate parts}; {ids left} still {if left.size == 1 then "has its" else "have their"} GAP marker{if left.size == 1 then "" else "s"} (fill {if left.size == 1 then "it" else "them"} next)"

def isSorryFinding (f : Finding) : Bool := (f.message.splitOn "contains `sorry`").length > 1
def isOpenComment (f : Finding) : Bool := (f.message.splitOn "leaves a comment or string open").length > 1

/-- Tactic names a learner may write after `:=` without `by` (Lean then reads them as terms and
reports "Unknown identifier"). -/
def tacticWords : List String :=
  ["constructor", "intro", "intros", "exact", "apply", "cases", "rcases", "obtain", "induction",
   "simp", "omega", "decide", "assumption", "contradiction", "exfalso", "left", "right", "refine",
   "rw", "rewrite", "unfold", "trivial", "rfl", "linarith", "exists", "use", "specialize", "calc_tac"]

/-- The identifier of an "Unknown identifier `x`" message, if it is one. -/
def unknownIdent? (text : String) : Option String := do
  let rest ← Text.dropPrefix? text "Unknown identifier `"
  return (rest.splitOn "`").headD ""

#guard unknownIdent? "Unknown identifier `constructor`" == some "constructor"

/-- Editor input sequences (`\not`) and the symbol each one types. -/
def inputSequences : List (String × String) :=
  [("not", "¬"), ("neg", "¬"), ("and", "∧"), ("or", "∨"), ("to", "→"), ("r", "→"), ("imp", "→"),
   ("iff", "↔"), ("lr", "↔"), ("forall", "∀"), ("all", "∀"), ("ex", "∃"), ("exists", "∃"),
   ("ne", "≠"), ("le", "≤"), ("ge", "≥"), ("l", "←"), ("la", "←"), ("x", "×"), ("times", "×"),
   ("lam", "λ"), ("fun", "λ"), ("cdot", "·"), ("<", "⟨"), (">", "⟩"), ("langle", "⟨"), ("rangle", "⟩")]

/-- A hint for a parse error at `(line, col)` of the learner's file (red-team round 3): an editor
input sequence typed as text (`\not p`), or a function applied with no space before its
parenthesis (`h(Or.inl hp)`). -/
def parseHint? (learnerLines : Array String) (m : WMessage) : Option String := do
  let cs := (learnerLines[m.range.line - 1]?.getD "").toList
  if m.text == "unknown tactic" && (Text.trim (String.ofList cs)).startsWith "assume " then
    return "`assume` is Lean 3; in Lean 4 write `intro` with the same names"
  guard (m.text.startsWith "unexpected token")
  -- the parser reports the position after the previous token, before the spaces
  let rest := (cs.drop m.range.col).dropWhile (· == ' ')
  let col := cs.length - rest.length
  if rest.head? == some '\\' then
    let word := String.ofList ((rest.drop 1).takeWhile fun ch => ch.isAlphanum || ch == '<' || ch == '>')
    let sym := (inputSequences.find? (·.1 == word)).map (·.2)
    let typed := s!"\\{word}"
    return match sym with
      | some sym => s!"`{typed}` is how an editor with Lean support types `{sym}`: it turns into the symbol after a space or Tab. Here it stayed as text; type `{sym}` itself"
      | none => s!"`{typed}` is an editor input sequence that stayed as text; type the symbol itself (in VS Code, type `{typed}` and then a space)"
  guard (rest.head? == some '(' && col > 0)
  let before := cs.take col
  let isId := fun (ch : Char) => ch.isAlphanum || ch == '_' || ch == '\'' || ch == '.' || ch == '!' || ch == '?'
  let fn := String.ofList (before.reverse.takeWhile isId).reverse
  guard (!fn.isEmpty || before.getLast? == some ')')
  let fn := if fn.isEmpty then "f" else fn
  return s!"Lean needs a space between a function and its argument: write `{fn} (…)`, not `{fn}(…)`"

#guard (parseHint? #["  have hnp : \\not p := x"] { severity := "error", text := "unexpected token '\\'; expected term", range := ⟨1, 12, 1, 14⟩, part := .learner, tag := "" }).isSome
#guard parseHint? #["    exact h(Or.inl hp)"] { severity := "error", text := "unexpected token '('; expected command", range := ⟨1, 11, 1, 12⟩, part := .learner, tag := "" } ==
  some "Lean needs a space between a function and its argument: write `h (…)`, not `h(…)`"

/-- The declaration of a "`X` has already been declared" message, if it is one. -/
def alreadyDeclared? (text : String) : Option String := do
  let rest ← Text.dropPrefix? text "`"
  match rest.splitOn "` has already been declared" with
  | [x, _] => some x
  | _ => none

#guard alreadyDeclared? "`DeMorgan.not_or_join` has already been declared" == some "DeMorgan.not_or_join"

/-- The one line that replaces hidden-check findings inherited from the learner's own problems. -/
def waitingHiddenLine : String :=
  "the hidden checks use your theorems and definitions, so they are judged once the problems above are fixed"

/-- A line that is only the GAP marker (a `meta` item's `-- GAP` placeholder): no answer on it. A
line with code before the marker is an answer that kept its marker. -/
def bareMarker (l : String) : Bool :=
  Gap.isPlaceholder l && Text.isBlank ((l.splitOn "--").headD "")

#guard bareMarker "  -- GAP" && bareMarker "--GAP" && !bareMarker "  rfl -- GAP" && !bareMarker "  sorry -- GAP"

/-- Refine one file's findings (see the module doc). `starter` is "a GAP marker is left";
`learnerLines` are the learner file's lines; `shippedPass` is "the item's `expect` is `pass`", under which
a clean file whose only markers are in `-- @shipped` regions is in its starter state; `exempt` are
the GAP regions of `either` slots left alone (their markers are not "left"). Returns the findings
and the progress line. -/
def refineFindings (scan? : Option Gap.GapScan) (w : WorkerOutput) (learnerLines : Array String)
    (starter : Bool) (findings : Array Finding) (shippedPass : Bool := false)
    (exempt : Array String := #[]) (errorGoal : Bool := false) :
    Array Finding × Option String := Id.run do
  let errDecls := declsWithErrors w
  let errLines := (w.errors .learner).map (·.range.line)
  let errRanges := w.learnerDecls.filterMap fun d =>
    if errDecls.any (·.1 == d.name) then d.range else none
  -- a `sorry` Lean put in after an error: the error line already says what is wrong
  let mut fs := findings.filter fun f =>
    !(f.check == .axioms && isSorryFinding f && errDecls.any fun (d, _) => f.decl.any (nameMatches · d))
  -- the policy judges code Lean has read as it was meant: a declaration with an error (a missing
  -- `by`, Lean 3 syntax) is judged once it elaborates, and a line check 3 refuses is not refused
  -- twice (red-team round 2)
  let lintLines := (fs.filter fun f => (f.check == .syntaxLints || f.check == .statementLock) && f.status == .fail).filterMap (·.line)
  fs := fs.filter fun f => !(f.check == .policy && f.status == .fail &&
    ((f.decl.any fun d => errDecls.any fun (e, _) => nameMatches d e || nameMatches e d) ||
     (f.line.any fun l => errLines.contains l || lintLines.contains l || errRanges.any (inRange · l))))
  -- an import line added above the header: the overlay line says it; the import check repeats it
  if fs.any fun f => f.check == .overlay && (f.message.splitOn "adds `import").length > 1 then
    fs := fs.filter (·.check != .imports)
  -- an open comment hides the appended checks: they did not fail, they never ran
  if let some oc := fs.find? isOpenComment then
    fs := (fs.filter fun f => f.check != .hiddenChecks && f.check != .witnesses).push
      (Finding.mk' .hiddenChecks .fail s!"the hidden checks did not run: the comment or string left open before line {oc.line.getD 0} hides them from Lean")
  -- a locked theorem that is in the file but did not elaborate (a heartbeat error stops Lean
  -- before it adds the theorem) is not missing: name its line and Lean's error
  -- (open-23-engine-requests §4 a)
  fs := fs.map fun f =>
    if f.check == .statementLock && f.status == .fail && f.message.startsWith "no theorem named `" then
      let n := (f.message.splitOn "`").getD 1 ""
      let short := (n.splitOn ".").getLastD n
      let isDecl := fun (l : String) => match ((Text.trim l).splitOn " ").filter (· != "") with
        | kw :: x :: _ => (kw == "theorem" || kw == "lemma") && (x == short || x.endsWith ("." ++ short))
        | _ => false
      match learnerLines.findIdx? isDecl with
      | some i =>
        let ln := i + 1
        let nextDecl := ((List.range learnerLines.size).find? fun j => j > i &&
          ["theorem ", "lemma ", "def ", "example", "end ", "-- <<< GAP"].any fun pre => (Text.trim learnerLines[j]!).startsWith pre).getD learnerLines.size
        match (w.errors .learner).find? fun m => m.severity == "error" && ln ≤ m.range.line && m.range.line ≤ nextDecl with
        | some m => { f with message := s!"`{short}` is in your file (line {ln}), but Lean stopped on it with an error, so it was not added: {(m.text.splitOn "\n").headD ""} (line {m.range.line}); fix that error", line := some ln }
        | none => f
      | none => f
    else f
  let learnerAxiomFails := fs.filter fun f => f.check == .axioms && f.status == .fail
  -- a changed statement, or binders the hidden checks cannot pass (statement-lock advice)
  let statementFails := fs.any fun f => f.check == .statementLock && f.status != .pass
  let hasLearnerSorry := !(w.sorryDecls .learner).isEmpty
  let mut progress : Option String := none
  if let some scan := scan? then
    if starter then
      let left := scan.regions.filter fun r => r.kind != .helpers && scan.hasMarker r && !exempt.contains r.id
      let clean := errLines.isEmpty && !hasLearnerSorry && !fs.any (·.status == .fail)
      if clean then
        -- every answer is in and works, but a marker is left (§7.6); a `-- @shipped` region of an
        -- item whose starter is meant to pass (a correct AI item) is the item as shipped
        -- a region holding only its marker (a `meta` item's `-- GAP` comment line) is unanswered;
        -- any other line, a one-line answer that kept its marker (`rfl -- GAP`) included, is an
        -- answer (open-21-02-one-line-marker: it read as an untouched starter, "expected sorry,
        -- got pass")
        for r in left.filter fun r => (scan.body r).any fun l => !Text.isBlank l && !bareMarker l do
          unless shippedPass && r.shipped do
            fs := fs.push (Finding.mk' .markers .fail (Gap.markerLeftMessage r.id) (line := some r.openLine))
      else
        progress := progressLine scan ((fs.filter fun f => f.check == .statementLock && f.status == .fail).filterMap (·.line)) exempt
          ((fs.filter fun f => f.check == .policy && f.status == .fail).filterMap fun f => f.line.map (·, f.message))
        -- the `sorry` of a gap that still has its marker is the starter's, not a finding
        -- (a `-- @shipped` region holds the teammate's statement as submitted: it is judged as it
        -- is, so a review's `survives` starter keeps its mutation verdict)
        let unfinished := fun (l : Nat) => (regionOf? scan l).any fun r => scan.hasMarker r && !r.shipped
        -- and so is a vocabulary or mutation verdict on a statement or definition whose gap still has
        -- its marker: it judges the starter's `sorry` (open-CP3S-requests §2)
        fs := fs.filter fun f =>
          !((f.check == .axioms && isSorryFinding f ||
              f.status == .fail && (f.check == .vocabulary || f.check == .mutation)) &&
            (f.line.map unfinished).getD false)
  -- hidden checks that inherit the learner's errors, gaps, changed statements or axioms: a
  -- fragment that failed to elaborate inherits errors and statements; an unproved one also
  -- inherits the learner's `sorry` and disallowed axioms
  let overlayFails := fs.any fun f => f.check == .overlay && f.status == .fail
  -- (an item whose goal is an error has that error on purpose: its hidden checks are still judged,
  -- open-drills-engine-requests §6)
  let breaks := (!errLines.isEmpty && !errorGoal) || statementFails || progress.isSome || overlayFails
  let derived := fun (f : Finding) => f.check == .hiddenChecks && f.status == .fail &&
    ((f.message.startsWith "a hidden check failed" || (f.message.splitOn "something in your file stopped Lean").length > 1 ||
      (f.message.splitOn "did not run: it ran as").length > 1) && breaks ||
     (f.message.startsWith "the hidden check `" && (f.message.splitOn "` is not proved: ").length > 1) &&
       (breaks || hasLearnerSorry || learnerAxiomFails.any fun g =>
         let ax := (g.message.splitOn "`").getD 1 ""
         !ax.isEmpty && (f.message.splitOn s!"`{ax}`").length > 1))
  -- the mutation probes read the learner's statement: while the file breaks, a surviving mutant is
  -- only the breakage again (the errors above say what to fix)
  -- While other gaps are left, a verdict on a finished statement still stands: a learner can test a
  -- statement before proving it (open-CP3S-requests §2); one on a statement whose own gap still
  -- has its marker does not
  let mutBreaks := !errLines.isEmpty || statementFails || overlayFails
  let inMarked := fun (f : Finding) => match scan?, f.line with
    | some sc, some l => (regionOf? sc l).any sc.hasMarker
    | _, _ => true
  if breaks then fs := fs.filter fun f => !(f.check == .mutation && f.status == .fail &&
    !(f.message.startsWith "course problem") && (mutBreaks || inMarked f))
  if fs.any derived then
    let keep := fs.filter (!derived ·)
    -- while gaps are left the progress line says it all; otherwise say once why they wait
    fs := if progress.isSome || starter then keep else keep.push (Finding.mk' .hiddenChecks .fail waitingHiddenLine)
  -- while the file has errors, the checks that only wait for an erroneous declaration (its users'
  -- axioms, witnesses, kills) are one line, and no "revisit" pointer is printed (Phase 5: gate 36
  -- printed about ten lines for one unknown name)
  if !errLines.isEmpty && !errorGoal then
    let dep := fun (f : Finding) => f.status == .fail && (f.message.splitOn "has an error (see above), and `").length > 1
    let deps := fs.filter dep
    unless deps.isEmpty do
      let user := fun (f : Finding) => (((f.message.splitOn "has an error (see above), and `").getD 1 "").splitOn "`").headD ""
      let roots := deps.foldl (fun (acc : Array (String × Option Nat)) f => match f.decl with
        | some d => if acc.any (·.1 == d) then acc else acc.push (d, f.line)
        | none => acc) #[]
      let count := fun (pick : Finding → Bool) =>
        ((deps.filter pick).map user).toList.eraseDups.length
      let n1 := count fun f => f.check != .witnesses && f.check != .kills
      let n2 := count (·.check == .witnesses)
      let n3 := count (·.check == .kills)
      let plural := fun (n : Nat) (w : String) => s!"{n} {w}{if n == 1 then "" else "s"}"
      let parts := (if n1 > 0 then [plural n1 "theorem"] else []) ++ (if n2 > 0 then [plural n2 "witness"].map (·.replace "witnesss" "witnesses") else []) ++
        (if n3 > 0 then [plural n3 "wrong version"] else [])
      let names := roots.toList.map fun (d, l) => s!"`{(d.splitOn ".").getLastD d}`{(l.map (s!" (line {·})")).getD ""}"
      let one := roots.size == 1
      let single := n1 + n2 + n3 == 1
      let head := match roots.toList with
        | [(d, l)] => s!"`{(d.splitOn ".").getLastD d}` has an error{(l.map (s!" (line {·})")).getD ""}"
        | _ => s!"{" and ".intercalate names} have errors"
      fs := (fs.filter (!dep ·)).push (Finding.mk' .builds .fail
        s!"{head}; {" and ".intercalate parts} that {if single then "uses" else "use"} {if one then "it" else "them"} {if single then "is" else "are"} judged once {if one then "it is" else "they are"} fixed")
    fs := fs.map fun f => { f with lesson := none }
  -- `admit` is `sorry` under another name: one line that says so, on the `admit` line, instead of
  -- "contains `sorry`" on the theorem line and "unknown to the course registry" (red-team round 3)
  let admits := fs.filter fun f => f.check == .policy && f.message.startsWith "`admit`"
  unless admits.isEmpty do
    let sameDecl := fun (f : Finding) => admits.any fun a =>
      (a.decl.any fun d => f.decl.any fun e => nameMatches d e || nameMatches e d)
    fs := (fs.filter fun f => !(f.check == .policy && f.message.startsWith "`admit`") &&
        !(f.check == .axioms && isSorryFinding f && sameDecl f)) ++
      admits.map fun a => Finding.mk' .axioms .fail
        "`admit` is a placeholder, like `sorry`: it closes the goal without a proof; replace it with a proof" (line := a.line) (decl := a.decl)
  -- classical reasoning: said once, and blamed on the refused tactics that brought it in when every
  -- such theorem uses one (red-team round 3: three identical lines blamed `by_cases` for `grind`)
  let classical := fs.filter fun f => f.check == .axioms && f.message.startsWith "the proof uses classical reasoning"
  if classical.size > 0 then
    let refusedIn := fun (c : Finding) => fs.filter fun f =>
      f.check == .policy && f.status == .fail && f.message.startsWith "`" &&
        (c.decl.any fun d => f.decl.any fun e => nameMatches d e || nameMatches e d)
    let word := fun (f : Finding) => (((f.message.drop 1).toString.splitOn "`").headD "").splitOn " " |>.headD ""
    let culprits := classical.foldl (fun acc c => acc ++ ((refusedIn c).map word).filter (!acc.contains ·)) #[]
    let allowed := ((classical[0]!.message.splitOn "(allowed: ").getD 1 "").splitOn ")" |>.headD ""
    let lines := classical.filterMap (·.line)
    let where_ := if classical.size == 1 then "" else
      s!" (lines {", ".intercalate (lines.toList.map toString)})"
    let one := if classical.all (fun c => !(refusedIn c).isEmpty) then
        Finding.mk' .axioms .fail
          s!"{", ".intercalate (culprits.toList.map (s!"`{·}`"))} (not available yet, see above) also bring{if culprits.size == 1 then "s" else ""} in classical reasoning (axiom `Classical.choice`), which this exercise does not allow (allowed: {allowed}); prove {if classical.size == 1 then "it" else "these theorems"} constructively, by cases on the hypotheses you have{where_}"
          (line := if classical.size == 1 then classical[0]!.line else none)
          (decl := if classical.size == 1 then classical[0]!.decl else none)
      else if classical.size == 1 then classical[0]!
      else { classical[0]! with message := classical[0]!.message ++ where_, line := none, decl := none }
    fs := (fs.filter fun f => !(f.check == .axioms && f.message.startsWith "the proof uses classical reasoning")).push one
  -- `lemma` is Mathlib's keyword; core Lean reads it as an unknown command
  for m in w.errors .learner do
    if let some x := unknownIdent? m.text then
      if tacticWords.contains x then
        fs := fs.push (Finding.mk' .builds .fail
          s!"`{x}` is a tactic, but Lean read it as a term here: did you forget `by` after `:=`?" (line := some m.range.line))
    if let some h := parseHint? learnerLines m then
      fs := fs.push (Finding.mk' .builds .fail h (line := some m.range.line))
    let toks := (Text.trim (learnerLines[m.range.line - 1]?.getD "")).splitOn " "
    if toks.headD "" == "lemma" then
      fs := fs.push (Finding.mk' .builds .fail
        "`lemma` is a Mathlib keyword, and this file does not import Mathlib; write `theorem` instead"
        (line := some m.range.line))
    -- a name declared twice: Lean refused the later declaration, so the course's checks read the
    -- earlier one; say which line holds it instead of "restore the statement" (red-team round 3)
    if let some x := alreadyDeclared? m.text then
      let first := (w.learnerDecls.find? (·.name == x)).bind (·.range) |>.map (·.line)
      if let some d := first then
        let mine := fun (f : Finding) => f.decl.any fun e => nameMatches e x || nameMatches x e
        let changed := fs.any fun f => f.check == .statementLock && f.status == .fail && mine f
        let short := (x.splitOn ".").getLastD x
        fs := (fs.filter fun f => !((f.check == .statementLock || (f.check == .axioms && isSorryFinding f)) && mine f)).push
          (Finding.mk' .builds .fail (line := some m.range.line) <| if changed then
            s!"line {d} already declares `{short}`, the name of the theorem at line {m.range.line}, so Lean refused the theorem here (\"has already been declared\") and the course's checks read line {d} instead; give the declaration at line {d} a different name"
          else
            s!"`{short}` is declared twice, at line {d} and at line {m.range.line}; Lean refused the second one (\"has already been declared\") and the course's checks read line {d}. Keep one of them")
  return (fs, progress)

end Prove
