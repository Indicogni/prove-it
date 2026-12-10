-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Check
import Prove.Sets
/-!
# Prove.Sandbox
`--sandbox` (AUTHORING §8.3 step 8): after the Layer A check, each item whose file met
`goal = "pass"` goes through `lake comparator` in a self-contained Lake project under
`.prove-out/ws/` (`Challenge.lean` rebuilt from the protected solution, `Solution.lean` the
graded file, `comparator.json` with `theorem_names` = locked and kills, `definition_names` =
`learner_defs`, `permitted_axioms` = the item's allow-list). Linux hosts with `bwrap` and
unprivileged user namespaces only; never `--inadvisably-no-sandbox`. Prints "checked in a
sandbox" for each item comparator accepts. Not run, and said so: `learner_statements`, `libs` and
`meta = "module"` items, which comparator's two-module format cannot hold (exit 0, Layer A graded
them); math-package items and hosts without the sandbox (exit 2). Owner: CLI builder.
-/

namespace Prove
open Common System

/-- Why this host cannot run comparator's sandbox, or `none` when it can (`bwrap` creates a user
namespace). Shared with `./prove doctor`. -/
def sandboxProblem? : IO (Option String) := do
  let r ← try some <$> IO.Process.output { cmd := "bwrap", args := #["--unshare-user", "--ro-bind", "/", "/", "true"] }
    catch _ => pure none
  match r with
  | none => return some "`bwrap` (bubblewrap) is not installed"
  | some o =>
    if o.exitCode == 0 then return none
    let why := Text.trim ((o.stderr.splitOn "\n").headD "")
    return some s!"`bwrap` cannot create a user namespace here{if why.isEmpty then "" else s!" ({why})"}"

/-- Full names of the `theorem`/`lemma`/`def` declarations of a file, from its `namespace` and
`end` lines (comparator wants full names; `check.toml` may give short ones). -/
def declaredNames (text : String) : Array (String × String) := Id.run do
  let mut ns : Array String := #[]
  let mut out := #[]
  for l in Text.splitLines (Text.blankCommentsAndStrings text) do
    match (Grade.codeTokens l).toList.dropWhile (["private", "protected", "noncomputable", "partial", "@[simp]"].contains ·) with
    | "namespace" :: n :: _ => ns := ns ++ (n.splitOn ".").toArray
    | "end" :: n :: _ => ns := ns.extract 0 (ns.size - (n.splitOn ".").length)
    | k :: n :: _ =>
      if ["theorem", "lemma", "def", "abbrev"].contains k then
        let full := if n.startsWith "_root_." then (n.drop 7).toString else ".".intercalate (ns.push n).toList
        out := out.push (k, full)
    | _ => pure ()
  return out

#guard declaredNames "namespace A\ntheorem t : True := trivial\nnamespace B\ndef f := 1\nend B\nend A\n" ==
  #[("theorem", "A.t"), ("def", "A.B.f")]

/-- The full name a `check.toml` name stands for among the file's declarations. -/
def fullNameIn (decls : Array (String × String)) (n : String) : String :=
  ((decls.find? (nameMatches n ·.2)).map (·.2)).getD n

def sandboxLakefile : String :=
  "name = \"sandbox\"\ndefaultTargets = [\"Challenge\", \"Solution\"]\n\n[[lean_lib]]\nname = \"Challenge\"\n\n[[lean_lib]]\nname = \"Solution\"\n"

/-- A dependency-free project needs no `lake build` to have a manifest (comparator refuses a
project without one and must not build it outside its sandbox). -/
def sandboxManifest : String :=
  "{\"version\": \"1.1.0\",\n \"packagesDir\": \".lake/packages\",\n \"packages\": [],\n \"name\": \"sandbox\",\n \"lakeDir\": \".lake\"}\n"

/-- One item through comparator: `(exit, line)`, the line printed under the item. -/
def sandboxItem (c : Ctx) (r : ItemResult) (reference : Bool) : IO (UInt32 × String) := do
  let some id := ItemId.parse? r.id | return (exitSetup, s!"sandbox: not run: {r.file} is not an item")
  let .ok f ← resolveItem c.layout id | return (exitSetup, s!"sandbox: not run: no folder for {r.id}")
  let cfg ← loadHeader f.checkToml
  -- not run by design (said, exit 0; Layer A graded it), or not supported yet (exit 2)
  let notRun := fun (why : String) => pure (exitPass, s!"sandbox: not checked in a sandbox: {why}")
  if f.pkg == .math then return (exitSetup, "sandbox: not checked in a sandbox: items of the math package do not go through comparator from the engine yet (a project with Mathlib as a dependency)")
  if !cfg.learnerStatements.isEmpty then return ← notRun "an item whose statement you write (`learner_statements`) cannot go through comparator, which compares with a fixed statement; Layer A graded it"
  if !cfg.libs.isEmpty || cfg.metaMode == .module then return ← notRun "an item built from several modules does not fit comparator's challenge and solution pair"
  if cfg.locked.isEmpty && cfg.kills.isEmpty then return ← notRun "the item has no locked theorem for comparator to compare"
  let name := r.file.splitOn "/" |>.getLastD r.file
  let solution ← IO.FS.readFile (f.solutionDir / name)
  let graded ← if reference then pure solution else IO.FS.readFile (f.dir / name)
  let .ok challenge := Gap.reconstructChallenge solution | return ← notRun "the challenge could not be rebuilt from the solution"
  let decls := declaredNames challenge
  let thms := (cfg.locked ++ cfg.kills).map (fullNameIn decls)
  let defs := cfg.learnerDefs.map (fullNameIn decls)
  let axs := cfg.axiomsByName.foldl (fun acc (_, a) => acc ++ a.allowed.filter (!acc.contains ·)) cfg.allowedAxioms
  let dir := c.layout.outDir / "ws" / s!"{r.id}-sandbox-{← IO.Process.getPID}-{← IO.monoNanosNow}"
  IO.FS.createDirAll dir
  try
    IO.FS.writeFile (dir / "lean-toolchain") (← IO.FS.readFile (c.engineRoot / "lean-toolchain"))
    IO.FS.writeFile (dir / "lakefile.toml") sandboxLakefile
    IO.FS.writeFile (dir / "lake-manifest.json") sandboxManifest
    IO.FS.writeFile (dir / "Challenge.lean") challenge
    IO.FS.writeFile (dir / "Solution.lean") graded
    let strs := fun (xs : Array String) => Lean.Json.arr (xs.map Lean.Json.str)
    IO.FS.writeFile (dir / "comparator.json") (Lean.Json.mkObj [("challenge_module", "Challenge"),
      ("solution_module", "Solution"), ("theorem_names", strs thms), ("definition_names", strs defs),
      ("permitted_axioms", strs axs)]).pretty
    let p ← runWithTimeout "lake" #["comparator"] (some dir) #[("NO_COLOR", some "1")] (cfg.timeout + 120)
    let errs := ((p.stdout ++ "\n" ++ p.stderr).splitOn "\n").filter (·.startsWith "error:")
    match p.exitCode with
    | some 0 => return (exitPass, s!"sandbox: {sandboxVerdictWording}: comparator accepts {", ".intercalate (thms.toList.map (s!"`{·}`"))} (the challenge's statements, axioms within {", ".intercalate axs.toList}, replayed by the kernel)")
    | some 1 => return (exitFail, s!"sandbox: comparator rejects the file: {"; ".intercalate (errs.map fun e => Text.trim (e.drop 6).toString)}")
    | none => return (exitSetup, s!"sandbox: comparator stopped after {cfg.timeout + 120} s")
    | some _ => return (exitSetup, s!"sandbox: comparator could not start: {"; ".intercalate (errs.map fun e => Text.trim (e.drop 6).toString)}")
  finally
    try IO.FS.removeDirAll dir catch _ => pure ()

/-- `./prove check <ID|dir> --sandbox [--reference]` (and `--all --sandbox`, CI): the Layer A
check, then comparator on every file that met `goal = "pass"`. -/
def cmdSandbox (c : Ctx) (args : List String) : IO UInt32 := do
  if let some why ← sandboxProblem? then
    IO.println s!"sandbox available: no ({why}); the sandboxed verdict comes from CI, which runs `./prove check --all --sandbox` on a Linux host"
    return exitSetup
  let args := args.filter (· != "--sandbox")
  let reference := args.contains "--reference" || args.contains "--all"
  -- CI (`--all`): the reference solutions that `check --all` grades
  let (code, results) ← if args.contains "--all" then
      match AllScope.parse (args.filter (· != "--all")) with
      | .ok scope => checkAllRefs c scope
      | .error e => throw <| IO.userError e
    else
    -- a checkpoint, drill or capstone: its parts (`--capstone stack-vm`, CURRICULUM §4.12)
    match ← setTarget? c args with
    | some d => runJobs c (← setJobs c d (some (args.contains "--twin"))) { reference }
    | none =>
      let rest := args.filter fun a => !a.startsWith "--"
      let target ← match args.contains "--gate", rest with
        | true, [nn] => pure s!"{nn}-gate{if args.contains "--twin" then "-twin" else ""}"
        | false, [t] => pure t
        | _, _ => throw <| IO.userError "usage: ./prove check <ID|file|dir> --sandbox"
      runJobs c (← resolveJobs c target) { reference }
  let mut worst := code
  IO.println "\nthrough lake comparator (sandbox)"
  -- Lean files only: an answer or verdict file has nothing for comparator. Each item has its own
  -- project folder, so four run at a time (one at a time took hours over every core reference)
  -- A demo or example (no item ID) has no locked statement for comparator either: a folder run
  -- (`check chapters/03-… --sandbox`) passed it to `sandboxItem`, which called it a setup problem
  let todo := results.filter fun r => r.met && r.target == .pass && !r.starter && r.file.endsWith ".lean" &&
    (ItemId.parse? r.id).isSome
  let outs ← parMap 4 todo fun r => sandboxItem c r reference
  for (r, o) in todo.zip outs do
    let (rc, line) ← match o with
      | .ok v => pure v
      | .error e => pure (exitSetup, s!"sandbox: not run: {e}")
    IO.println s!"{r.id}  {r.file}\n  {line}"
    worst := max worst rc
  return worst

end Prove
