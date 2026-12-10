-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Grade.Lint
import Grade.Axioms
import Prove.Ctx
import Prove.Check
import Prove.Cmd.Mutate
/-!
# Prove.Cmd.AiCheck
`./prove ai-check <file|folder> [--against CONTRACT.lean] [--spec S --impl I]` (AUTHORING §8.2,
§4.11; 26-05, 36-05, 45-04 and the AI hand-off step of every graded capstone). The file is
untrusted (an agent's output, a `.lean.txt` fixture): it is elaborated as a copy in a scratch
workspace with code that does `IO` refused (`--deny-io`), and is never edited. Reported: Lean's
errors and warnings, banned constructs (§7.9) on every line, `sorry` and each theorem's axioms (the
clean process's term walk), and kernel replay. With `--against`, the contract is the challenge:
its theorems are locked (statement drift per name, strict; a difference of notation only, such as
`1440 > m` for `m < 1440`, is advice), its definitions with a `sorry` body are the file's to write
(same type), its other definitions must be unchanged (check 8). Unused hypotheses (check 13) are
named with or without a contract (without one, of the file's own theorems), as advice that points
at a vacuous statement (lesson 12-02); a run with such advice never reads "no problems found".
A contract namespace the file renamed (`ClockContract` to `Clock`) is matched by the names it
declares. `--spec` and `--impl` add `./prove mutate`'s systematic mutants. A folder: each `.lean`
and `.lean.txt` file in it, on its own. No network. Exit 0 when nothing fails.
Owner: engine owner.
-/

namespace Prove
open Common System Lean

/-- `(namespace, short names)` for each `namespace` block of a file (nested names joined with
`.`), `""` for declarations outside every namespace; read from the text. -/
def namespaceDecls (text : String) : Array (String × Array String) := Id.run do
  let mut out : Array (String × Array String) := #[]
  let mut stack : Array (Bool × String) := #[]
  for l in Text.splitLines (Text.blankCommentsAndStrings text) do
    let toks := Grade.codeTokens l
    match toks[0]? with
    | some "namespace" => stack := stack.push (true, toks[1]?.getD "")
    | some "section" => stack := stack.push (false, toks[1]?.getD "")
    | some "end" => stack := stack.pop
    | _ =>
      let some i := toks.findIdx? (Grade.declWords.contains ·) | continue
      let some n := toks[i + 1]? | continue
      let ns := ".".intercalate (stack.filterMap fun (isNs, s) => if isNs then some s else none).toList
      out := match out.findIdx? (·.1 == ns) with
        | some j => out.modify j fun (a, ns') => (a, ns'.push n)
        | none => out.push (ns, #[n])
  return out

#guard namespaceDecls "namespace A\ntheorem t : True := trivial\nend A\ndef f := 1\n" == #[("A", #["t"]), ("", #["f"])]

/-- Contract namespaces the file names differently, `(contract's, file's)`: each contract
namespace the file lacks goes to the file namespace that declares most of its names. -/
def namespaceMap (contract file : String) : Array (String × String) := Id.run do
  let fs := namespaceDecls file
  let mut out := #[]
  for (n, names) in namespaceDecls contract do
    if n.isEmpty || fs.any (·.1 == n) then continue
    let best := fs.foldl (fun (acc : Option (String × Nat)) (m, ns) =>
      let k := (names.filter ns.contains).size
      if k > 0 && (acc.all (k > ·.2)) then some (m, k) else acc) none
    if let some (m, _) := best then out := out.push (n, m)
  return out

#guard namespaceMap "namespace C\ntheorem t : True := sorry\nend C\n" "namespace F\ntheorem t : True := trivial\nend F\n" == #[("C", "F")]

/-- Replace `a.` by `b.` (or by nothing when `b` is empty) where `a` starts a name. -/
def renameQualified (l a b : String) : String := Id.run do
  let parts := l.splitOn (a ++ ".")
  let mut out := parts.headD ""
  for p in parts.drop 1 do
    let prev := out.back
    let starts := out.isEmpty || !(prev.isAlphanum || prev == '_' || prev == '.')
    out := out ++ (if starts then (if b.isEmpty then "" else b ++ ".") else a ++ ".") ++ p
  return out

#guard renameQualified "x = C.f (XC.g)" "C" "F" == "x = F.f (XC.g)"

/-- The contract with its namespaces renamed to the file's. -/
def renameNamespaces (text : String) (m : Array (String × String)) : String :=
  Text.joinLines <| (Text.splitLines text).map fun l => m.foldl (fun l (a, b) =>
    let t := Text.trim l
    if t == s!"namespace {a}" then (if b.isEmpty then "" else s!"namespace {b}")
    else if t == s!"end {a}" then (if b.isEmpty then "" else s!"end {b}")
    else renameQualified l a b) l

/-- §7.9 constructs and hard bans on every line of an untrusted file, as failing check 3 findings. -/
def bannedFindings (text : String) : Array Finding := Id.run do
  let ls := Text.splitLines (Text.blankCommentsAndStrings text)
  let mut out := #[]
  for h : i in [0:ls.size] do
    let hard := (Grade.codeTokens ls[i]).filter (Grade.hardBans.contains ·) |>.map (·, "it breaks grading itself")
    for (w, why) in hard ++ Grade.bannedOnLine ls[i] do
      out := out.push (Finding.mk' .syntaxLints .fail s!"banned construct: `{w}`; {why}" (line := some (i + 1)))
  return out

/-- The start of the advice for a definition to write that cannot run. -/
def noRunPrefix : String := "the definition the contract asks for does not run"

/-- One untrusted file, against an optional contract: the findings and the axiom rows. -/
def aiCheckFile (c : Ctx) (path : FilePath) (contract? : Option FilePath) (keep : Bool) :
    IO (Array Finding × Array AxiomRow × Array WMessage) := do
  let rel := relOf c path
  let text ← match ← readLearnerText rel path with
    | .ok t => pure t
    | .error e => throw <| IO.userError s!"usage: {e}"
  let ctext ← contract?.mapM IO.FS.readFile
  let mathlib := fun (t : String) => (Text.splitLines t).any fun l => (Text.trim l).startsWith "import Mathlib"
  let pkg := if rel.startsWith "math/" || mathlib text || ctext.any mathlib then Package.math else .core
  let renames := match ctext with | some t => namespaceMap t text | none => #[]
  for (a, b) in renames do
    IO.println s!"the contract's namespace `{a}` is {if b.isEmpty then "the root namespace" else s!"`{b}`"} in the file"
  -- the challenge: the contract, or (no contract) the file's imports that the package allows
  let allowed := fun (l : String) => match Text.dropPrefix? (Text.trim l) "import " with
    | some m => pkg.defaultImports.any fun r => m == r || m.startsWith (r ++ ".")
    | none => false
  let challenge := match ctext with
    | some t => renameNamespaces t renames
    | none => Text.joinLines ((Text.splitLines text).filter allowed)
  let ws ← Workspace.create c "ai-check"
  try
    IO.FS.writeFile ws.challengeLean challenge
    let (graded, learnerEnd) := gradedText text #[]
    IO.FS.writeFile ws.gradedLean graded
    let root := some c.layout.root.toString
    let ca : WorkerArgs := { file := ws.challengeLean.toString, out := ws.challengeJson.toString, root, states := false,
                             moduleName := some challengeModule, olean := some ws.challengeOlean.toString }
    let ga : WorkerArgs := { file := ws.gradedLean.toString, out := ws.gradedJson.toString, root, states := false,
                             moduleName := some gradedModule, olean := some ws.gradedOlean.toString, learnerEnd, denyIO := true }
    let rc ← runWorker c pkg ca.toArgs maxTimeout
    let cw ← if rc.exitCode == some 0 then WorkerOutput.load ws.challengeJson else pure (.error rc.stderr)
    let cw ← match cw with
      | .ok w => pure w
      | .error e => throw <| IO.userError s!"setup problem: the contract could not be elaborated: {capText e 2000}"
    if let some e := cw.messages.find? (·.severity == "error") then
      throw <| IO.userError s!"usage: the contract has an error at line {e.range.line}: {(e.text.splitOn "\n").headD ""}; fix the contract first (`./prove check` on it)"
    let mut pinned : Pinned := #[]
    for p in [ws.challengeOlean, ws.challengeJson] do pinned := pinned.push (p, ← IO.FS.readBinFile p)
    let rg ← runWorker c pkg ga.toArgs maxTimeout
    let changed ← restorePinned pinned
    let gw ← if rg.exitCode == some 0 then WorkerOutput.load ws.gradedJson else pure (.error "stopped")
    let .ok gw := gw
      | let why := if rg.timedOut then s!"it did not finish within {maxTimeout} s" else (stopMessage rg.exitCode rg.stderr #[]).1
        return (#[Finding.mk' .builds .fail s!"the file could not be elaborated: {why}"], #[], #[])
    -- the theorems the contract's source declares: not the equations Lean generates for its
    -- types (`Expr.brecOn.eq`, `Op.ofNat_ctorIdx`), which no implementer is asked to prove
    let declared := ((ctext.map namespaceDecls).getD #[]).flatMap (·.2)
    let theorems := (cw.decls.filter fun d => d.kind == "theorem" &&
      declared.contains ((d.name.splitOn ".").getLastD d.name)).map (·.name)
    let holes := (cw.decls.filter fun d => d.kind == "def" && d.usesSorry).map (·.name)
    let checks := if ctext.isSome then #[CheckId.imports, .kernelReplay, .statementLock, .definitionBodies, .hypothesesUsed]
      else #[.imports, .kernelReplay, .hypothesesUsed]
    -- check 13 reads the contract's theorems, or without a contract the file's own (an unused
    -- hypothesis is how a vacuous statement shows; audit of the spine, chapter 12 pr3)
    let hypLocked := if ctext.isSome then theorems else (gw.decls.filter (·.kind == "theorem")).map (·.name)
    let req : GradeRequest := {
      v := gradeSchemaVersion, itemId := "ai-check", role := "ai-check", wsDir := ws.dir.toString,
      searchPath := #[], challengeModule, gradedModule, challengeOut := ws.challengeJson.toString,
      gradedOut := ws.gradedJson.toString, locked := hypLocked, kills := #[], witness := #[],
      learnerDefs := holes, learnerStatements := #[], forbidConstants := #[], vocabulary := #[],
      allowedImports := pkg.defaultImports, allowedAxioms := standardAxioms, hypothesesAllUsed := true,
      lessons := #[], checks, heartbeats := heartbeatCap }
    let (rr, rep) ← if gw.headerOk then runGrader c ws pkg req maxTimeout
      else pure ({ exitCode := some 0, stdout := "", stderr := "", elapsedMs := 0 }, none)
    -- the grader's messages speak to a learner who owns a GAP file; here the file is an
    -- implementer's, judged against a contract (stack-VM capstone review)
    let forContract := fun (m : String) =>
      ((m.replace ". Only the proof is yours; restore the statement exactly as given"
          ". The contract fixes this statement: the file must prove it exactly as the contract states it").replace
        ". The locked statements use it, so it must stay exactly as given; restore it from the original file"
          ". The contract's statements use it, so the file must keep it exactly as the contract gives it").replace
        "the exercise supplied" "the contract supplies"
    let mut fs := bannedFindings text
    if changed then fs := fs.push (Finding.mk' .kernelReplay .fail challengeChangedMessage)
    match rep with
    | some r => fs := fs ++ r.findings.map fun x => if ctext.isSome then { x with message := forContract x.message } else x
    | none => if gw.headerOk then
        fs := fs.push (Finding.mk' .kernelReplay .fail s!"the clean grading process stopped without a report: {capText rr.stderr 1000}")
    let rows := (rep.map (·.axioms)).getD #[]
    for r in rows do
      for a in r.axioms.filter (!standardAxioms.contains ·) do
        fs := fs.push (Finding.mk' .axioms .fail (Grade.axiomMessage a.toName standardAxioms) (decl := some r.decl)
          (line := (gw.decls.find? (·.name == r.decl)).bind (·.range) |>.map (·.line)))
    -- a definition the contract leaves to the file should run: every statement can hold of one
    -- that no program executes (read off the rules with `Classical.choose`; your-theorem review)
    let code := Text.splitLines (Text.blankCommentsAndStrings text)
    for h in holes do
      let some d := gw.decls.find? (·.name == h) | continue
      let some r := d.range | continue
      -- the tokens from the declaration's first line to the line with its keyword
      let toks := Id.run do
        let mut out : Array String := #[]
        for i in [r.line - 1:r.endLine] do
          let ts := Grade.codeTokens (code[i]?.getD "")
          out := out ++ ts
          if ts.any (Grade.declWords.contains ·) then break
        return out
      let kw := #["noncomputable", "partial", "opaque", "unsafe"].filter toks.contains
      let inSection := (code.extract 0 (r.line - 1)).any fun l => (Text.trim l).startsWith "noncomputable section"
      let why := if h' : 0 < kw.size then some s!"it is written `{kw[0]}`"
        else if inSection then some "it sits in a `noncomputable section`"
        else if d.kind == "opaque" then some "it is opaque" else none
      if let some w := why then
        fs := fs.push (Finding.mk' .definitionBodies .advice
          s!"{noRunPrefix}: {w}, so no program can execute it. A definition read off the rules with `Classical.choose` meets every statement and still never computes a result; if the contract means a function that runs, its rules must say so"
          (decl := some h) (line := some r.line))
    if ctext.isSome then IO.println s!"contract: {theorems.size} theorem{if theorems.size == 1 then "" else "s"} to prove, {holes.size} definition{if holes.size == 1 then "" else "s"} to write"
    -- the rows printed: the file's own declarations, not the equations Lean generates for its
    -- types (`Expr.brecOn.eq`); a non-standard axiom on any of them is a finding above
    let own := (namespaceDecls text).flatMap (·.2)
    let shown := rows.filter fun r => own.contains ((r.decl.splitOn ".").getLastD r.decl)
    return (fs, shown, gw.learnerMessages.filter (·.severity != "information"))
  finally
    unless keep do ws.remove

/-- `./prove ai-check <file|folder> [--against CONTRACT.lean] [--spec S --impl I] [--keep]`. -/
def cmdAiCheck (c : Ctx) (args : List String) : IO UInt32 := do
  let usage := "usage: ./prove ai-check <file|folder> [--against CONTRACT.lean] [--spec S --impl I]"
  let values := ["--against", "--spec", "--impl"].filterMap (flagValue args ·)
  let some target := (args.filter fun a => !a.startsWith "--" && !values.contains a).head? | throw <| IO.userError usage
  let p ← absPath target
  unless ← p.pathExists do throw <| IO.userError s!"usage: {target} does not exist"
  let contract ← (flagValue args "--against").mapM fun a => do
    let q ← absPath a
    unless ← q.pathExists do throw <| IO.userError s!"usage: the contract {a} does not exist"
    pure q
  -- a folder: its `.lean` and `.lean.txt` files (an empty folder is not a file: regression red
  -- team, it stopped with "illegal operation on a directory")
  let files : Array FilePath ← if ← p.isDir then
      pure (((← listDir p).filter fun n => n.endsWith ".lean" || n.endsWith ".lean.txt").map fun (n : String) => p / n)
    else pure #[p]
  if files.isEmpty then throw <| IO.userError s!"usage: {target} holds no .lean or .lean.txt file"
  let mut failed := false
  for f in files do
    let against := (contract.map fun q => s!" against {relOf c q}").getD ""
    IO.println s!"ai-check {relOf c f}{against}"
    IO.println "untrusted file: elaborated as a copy in a scratch folder, with code that does IO refused; nothing is edited"
    let (fs, rows, msgs) ← aiCheckFile c f contract (args.contains "--keep")
    let errs := msgs.filter (·.severity == "error")
    IO.println s!"elaborated: {if errs.isEmpty then "no errors" else s!"{errs.size} error{if errs.size == 1 then "" else "s"}"}"
    for m in msgs.extract 0 12 do
      IO.println s!"  line {m.range.line}: {m.severity}: {(m.text.splitOn "\n").headD ""}"
    for r in rows do
      let shown := r.axioms.filter (· != "sorryAx")
      let ax := if shown.isEmpty then "none" else ", ".intercalate shown.toList
      IO.println s!"  axioms of {r.decl}: {ax}{if r.axioms.contains "sorryAx" then " (and `sorry`)" else ""}"
    let bad := fs.filter (·.status == .fail)
    for x in bad ++ fs.filter (·.status == .advice) do
      let at_ := ((x.line.map (s!"line {·}")).toList ++ x.decl.toList)
      let tail := if at_.isEmpty then "" else s!" ({", ".intercalate at_})"
      IO.println s!"  {if x.status == .fail then "" else "advice: "}{x.check.slug}: {x.message}{tail}"
    -- a check passes when none of its lines failed (statement-lock with one changed statement is
    -- not also "passed": stack-VM capstone review)
    let failedSlugs := bad.map (·.check.slug)
    let passed := fs.filter (·.status == .pass) |>.map (·.check.slug)
    let passedSlugs := passed.foldl (fun acc s => if acc.contains s || failedSlugs.contains s then acc else acc.push s) #[]
    unless passedSlugs.isEmpty do IO.println s!"  passed: {", ".intercalate passedSlugs.toList}"
    let problems := bad.size + errs.size
    let unusedHyps := (fs.filter fun x => x.check == .hypothesesUsed && x.status == .advice).size
    let noRun := (fs.filter fun x => x.status == .advice && x.message.startsWith noRunPrefix).size
    if problems == 0 && noRun > 0 then
      IO.println s!"ai-check: nothing failed, but a definition the contract asks for does not run (see the advice above); check that the contract allows that before you trust the file"
    else if problems == 0 && unusedHyps > 0 then
      -- an unused hypothesis can mean the statement is vacuous: never "no problems found" then
      IO.println s!"ai-check: nothing failed, but {unusedHyps} hypothes{if unusedHyps == 1 then "is is" else "es are"} never used (see the advice above); check that the statement is not vacuous before you trust the file"
    else if problems == 0 then
      IO.println s!"ai-check: no problems found{if contract.isSome then ": every statement of the contract is proved, checked by the kernel against the contract's statements" else ""}"
    else
      failed := true
      IO.println s!"ai-check: {problems} problem{if problems == 1 then "" else "s"}{if contract.isSome then "; the file does not meet the contract" else ""}"
    if let (some s, some i) := (flagValue args "--spec", flagValue args "--impl") then
      let ws ← Workspace.create c "ai-check-mutate"
      try
        let copy := ws.dir / s!"{((f.fileName.getD "File.lean").splitOn ".").headD "File"}.lean"
        IO.FS.writeFile copy (← IO.FS.readFile f)
        if (← cmdMutate c [copy.toString, "--spec", s, "--impl", i]) != exitPass then failed := true
      finally ws.remove
    IO.println ""
  return if failed then exitFail else exitPass

end Prove
