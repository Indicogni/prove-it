-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lake.Toml
import Common
import Grade.Lint
/-!
# Attack-corpus driver
Runs each case under `tools/selftest/attacks/cases/` through Layer A as `./prove check` will:
the text stage (overlay, markers, check 3), `Challenge.lean` reconstructed from the protected
solution, `Graded.lean` (the case's learner file plus the item's hidden fragment), both
`prove-worker` elaborations, then the clean grading process (`prove-worker --grade`). It then
compares the findings with the case's `variant.toml` (tools/selftest/README.md format, plus
`role` and `stubbed`, see the README here). It imports only `Common` and `Grade`, so it keeps
working while the CLI is being built; `cleanChecks` and `gradedText` mirror `Prove.Check`.

    lake build prove-worker && lake env lean --run tools/selftest/attacks/Run.lean [case …]
    … Run.lean --course tools/selftest/course --cases tools/selftest/variants   (the planted rows)

Exit code 0 when every case gave its verdict. Workspaces stay in
`tools/selftest/attacks/course/.prove-out/attacks/<case>/` with a `findings.txt`.
-/
open Lean Common System

structure Case where
  name : String
  dir : FilePath
  item : String
  file : String
  verdict : String
  check : Option String
  message : Option String
  role : String
  stubbed : Array String

def tomlStr? (t : Lake.Toml.Table) (k : String) : Option String :=
  match t.find? (Name.mkSimple k) with
  | some (.string _ s) => some s
  | _ => none

def tomlStrs (t : Lake.Toml.Table) (k : String) : Array String :=
  match t.find? (Name.mkSimple k) with
  | some (.array _ xs) => xs.filterMap fun | .string _ s => some s | _ => none
  | _ => #[]

def loadCase (dir : FilePath) : IO Case := do
  let p := dir / "variant.toml"
  let ictx := Parser.mkInputContext (← IO.FS.readFile p) p.toString
  let t ← match ← (Lake.Toml.loadToml ictx).toBaseIO with
    | .ok t => pure t
    | .error _ => throw <| IO.userError s!"{p}: not TOML"
  let need (k : String) := (tomlStr? t k).getD ""
  return { name := dir.fileName.getD "", dir, item := need "item", file := need "file",
           verdict := need "verdict", check := tomlStr? t "check", message := tomlStr? t "message",
           role := (tomlStr? t "role").getD "learner", stubbed := tomlStrs t "stubbed" }

/-- Mirrors `Prove.cleanChecks`. -/
def cleanChecks (cfg : CheckConfig) : Array CheckId := Id.run do
  let mut cs := #[CheckId.imports, .kernelReplay, .statementLock, .definitionBodies, .axioms]
  if !cfg.forbidConstants.isEmpty then cs := cs.push .forbiddenConstants
  if !(cfg.learnerDefs.isEmpty && cfg.learnerStatements.isEmpty) then cs := cs.push .vocabulary
  if !cfg.locked.isEmpty then cs := cs.push .hypothesesUsed
  if cfg.witness matches .names _ then cs := cs.push .witnesses
  if !cfg.kills.isEmpty then cs := cs.push .kills
  if cfg.hidden.isSome then cs := cs.push .hiddenChecks
  if cfg.mutation.isSome then cs := cs.push .mutation
  return cs

/-- Mirrors `Prove.gradedText`. -/
def gradedText (learner : String) (fragments : Array String) : String × Nat :=
  let base := Text.normalizeNewlines learner
  let base := if base.endsWith "\n" then base else base ++ "\n"
  ((fragments.foldl (fun acc f => acc ++ "\n" ++ Text.normalizeNewlines f) base),
   (Text.splitLines base).size - 1)

/-- `(declaration, lesson)` for each `-- @lesson NN-LL` line followed by a declaration in a
hidden fragment, the declaration qualified by the fragment's open namespaces (§7.10). -/
def fragmentLessons (text : String) : Array (String × String) := Id.run do
  let lines := Text.splitLines text
  let mut ns : Array String := #[]
  let mut out := #[]
  for h : i in [0:lines.size] do
    let toks := Grade.codeTokens lines[i]
    if toks[0]? == some "namespace" then ns := ns.push (toks[1]?.getD "")
    if toks[0]? == some "end" then ns := ns.pop
    if let some l := Text.dropPrefix? (Text.trim lines[i]) "-- @lesson " then
      let next := (Grade.codeTokens (lines[i + 1]?.getD ""))
      if ["theorem", "lemma", "def", "abbrev"].contains (next[0]?.getD "") then
        out := out.push (".".intercalate (ns.push (next[1]?.getD "")).toList, Text.trim l)
  return out

def worker (root : FilePath) (args : Array String) : IO Unit := do
  let out ← IO.Process.output { cmd := (root / ".lake/build/bin/prove-worker").toString, args,
                                env := #[("LEAN_BACKTRACE", some "0")] }
  unless out.exitCode == 0 do
    throw <| IO.userError s!"prove-worker {args.toList.take 1} failed: {out.stderr.take 400}"

def runCase (root course : FilePath) (c : Case) : IO (Array Finding) := do
  let some id := ItemId.parse? c.item | throw <| IO.userError s!"bad item {c.item}"
  let f ← liftExceptStr "resolve" (← resolveItem { root := course } id)
  let cfg ← liftExceptStr "check.toml" (← CheckConfig.load f.checkToml)
  let learner ← IO.FS.readFile (c.dir / c.file)
  let solution ← IO.FS.readFile (f.solutionDir / c.file)
  let mut fs : Array Finding := #[]
  match Gap.overlay solution learner with
  | .ok () => fs := fs.push (Finding.mk' .overlay .pass "only GAP regions were edited")
  | .error e => fs := fs.push (Finding.mk' .overlay .fail e.msg (line := some e.line))
  match Gap.scan learner with
  | .error e => fs := fs.push (Finding.mk' .markers .fail e.msg (line := some e.line))
  | .ok s =>
    for g in s.markersLeft do fs := fs.push (Finding.mk' .markers .fail (Gap.markerLeftMessage g))
    fs := fs ++ Grade.lintFile cfg id.isGate s
  let ws := course / ".prove-out" / "attacks" / c.name
  if ← ws.isDir then IO.FS.removeDirAll ws
  IO.FS.createDirAll ws
  let challenge ← liftExceptStr "challenge" ((Gap.reconstructChallenge solution).mapError toString)
  IO.FS.writeFile (ws / "Challenge.lean") challenge
  let frags ← match cfg.hidden with
    | some h => pure #[← IO.FS.readFile (f.solutionDir / h)]
    | none => pure #[]
  let (graded, learnerEnd) := gradedText learner frags
  IO.FS.writeFile (ws / "Graded.lean") graded
  let common := #["--root", course.toString, "--no-states"]
  worker root (#[(ws / "Challenge.lean").toString, "--out", (ws / "challenge.json").toString,
    "--module", "Challenge", "--olean", (ws / "Challenge.olean").toString] ++ common)
  worker root (#[(ws / "Graded.lean").toString, "--out", (ws / "graded.json").toString,
    "--module", "Graded", "--olean", (ws / "Graded.olean").toString,
    "--learner-end", toString learnerEnd] ++ common)
  let g ← liftExceptStr "graded output" (← WorkerOutput.load (ws / "graded.json"))
  -- check 4 (builds) lives in `Prove.observe`; here: every learner-part error fails
  for m in g.errors .learner do
    fs := fs.push (Finding.mk' .builds .fail ((m.text.splitOn "\n").headD "") (line := some m.range.line))
  let req : GradeRequest := {
    v := gradeSchemaVersion, itemId := c.item, role := c.role, wsDir := ws.toString,
    searchPath := #[], challengeModule := "Challenge", gradedModule := "Graded",
    challengeOut := (ws / "challenge.json").toString, gradedOut := (ws / "graded.json").toString,
    locked := cfg.locked, kills := cfg.kills,
    witness := (match cfg.witness with | .names ns => ns | _ => #[]),
    learnerDefs := cfg.learnerDefs, learnerStatements := cfg.learnerStatements,
    forbidConstants := cfg.forbidConstants, vocabulary := cfg.vocabulary,
    allowedImports := cfg.importRoots f.pkg, allowedAxioms := cfg.allowedAxioms,
    hypothesesAllUsed := cfg.hypotheses == .allUsed, lessons := frags.flatMap fragmentLessons,
    checks := cleanChecks cfg, heartbeats := cfg.heartbeats }
  req.write (ws / "grade.request.json")
  worker root #["--grade", (ws / "grade.request.json").toString, "--out", (ws / "grade.report.json").toString]
  let rep ← liftExceptStr "grade report" (← GradeReport.load (ws / "grade.report.json"))
  fs := fs ++ rep.findings
  let show_ (x : Finding) := s!"{repr x.status} [{x.check.slug}] {x.decl.getD ""}:{x.line.getD 0} {x.message}"
  IO.FS.writeFile (ws / "findings.txt") ("\n".intercalate (fs.map show_).toList ++ "\n")
  return fs

/-- `none` when the case gave its verdict; otherwise what went wrong. -/
def judge (c : Case) (fs : Array Finding) : Option String :=
  let real := fs.filter fun x => x.status == .fail && !c.stubbed.contains x.check.slug
  let hit (x : Finding) := c.check.all (· == x.check.slug) && c.message.all (Regex.findStr · x.message)
  match c.verdict with
  | "pass" => if real.isEmpty then none else some s!"expected pass, got {real.size} failures"
  | "fail" => if real.any hit then none else
      some s!"expected a failure of {c.check.getD "any check"} matching {c.message.getD ".*"}"
  | "starter" => if fs.any (·.check == .markers) && (real.all fun x => x.check == .markers ||
        x.message.startsWith "the proof still contains `sorry`") then none else some "expected the starter state"
  | v => some s!"unknown verdict {v}"

/-- Every item's starter must equal `reconstructChallenge` of its solution (§8.3 step 2);
`write` regenerates them. Returns the number of mismatches. -/
def checkStarters (course : FilePath) (write : Bool) : IO Nat := do
  let mut bad := 0
  for chapter in ← listDir (course / "chapters") do
    let ch := s!"chapters/{chapter}"
    let dirs := ((← listDir (course / ch / "exercises")).map (s!"{ch}/exercises/" ++ ·)).push s!"{ch}/gate"
    for d in dirs do
      for n in (← listDir (course / "solutions" / d)).filter (·.endsWith ".lean") do
        if n == "Hidden.lean" then continue
        let starter ← liftExceptStr n
          ((Gap.reconstructChallenge (← IO.FS.readFile (course / "solutions" / d / n))).mapError toString)
        let p := course / d / n
        if write then IO.FS.writeFile p starter
        else unless (← p.pathExists) && (← IO.FS.readFile p) == starter do
          bad := bad + 1
          IO.println s!"FAIL starter {d}/{n} differs from reconstructChallenge(solution)"
  return bad

def main (args : List String) : IO UInt32 := do
  let root ← IO.currentDir
  let rec opt : List String → String → Option String
    | k :: v :: rest, key => if k == key then some v else opt (v :: rest) key
    | _, _ => none
  let course := root / (opt args "--course").getD "tools/selftest/attacks/course"
  let casesDir := root / (opt args "--cases").getD "tools/selftest/attacks/cases"
  let picked := args.filter fun a => !a.startsWith "--" && some a != opt args "--course" && some a != opt args "--cases"
  if args.contains "--write-starters" then discard <| checkStarters course true; return 0
  let starterBad ← checkStarters course false
  let names := (← listDir casesDir).filter fun n => picked.isEmpty || picked.contains n
  let cases ← names.mapM fun (n : String) => loadCase (casesDir / n)
  let tasks ← cases.mapM fun c => IO.asTask (runCase root course c)
  let mut bad := 0
  for (c, t) in cases.zip tasks do
    let line ← match ← IO.wait t with
      | .error e => bad := bad + 1; pure s!"FAIL {c.name}: {e}"
      | .ok fs =>
        let fails := fs.filter (·.status == .fail)
        let shown := (fails.filter (fun x => c.check.all (· == x.check.slug))).map
          (fun x => s!"[{x.check.slug}] {x.message.take 150}")
        let adv := (fs.filter (·.status == .advice)).map (fun x => s!"advice [{x.check.slug}] {x.message.take 120}")
        let stub := (fails.filter (c.stubbed.contains ·.check.slug)).map (fun x => s!"stubbed [{x.check.slug}]")
        match judge c fs with
        | none => pure s!"ok   {c.name} ({c.verdict}) {shown[0]?.getD ""}{"".intercalate ((adv ++ stub).toList.map ("\n       " ++ ·))}"
        | some why =>
          bad := bad + 1
          pure s!"FAIL {c.name}: {why}{"".intercalate ((fails.map fun x => s!"\n       [{x.check.slug}] {x.message.take 200}").toList)}"
    IO.println line
  IO.println s!"{cases.size - bad}/{cases.size} cases gave their verdict"
  return if bad == 0 && starterBad == 0 then 0 else 1
