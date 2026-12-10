-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Check
import Prove.Sets
import Prove.Sandbox
import Prove.Cmd.Doctor
import Prove.Cmd.Path
import Prove.Cmd.Hint
import Prove.Cmd.Goals
import Prove.Cmd.Mutate
import Prove.Cmd.AiCheck
import Prove.Cmd.Deps
import Prove.Cmd.MyProofs
import Prove.Cmd.Live
import Prove.Dev.Registry
import Prove.Dev.Facts
import Prove.Dev.Gen
import Prove.Dev.Labs
import Prove.Dev.Names
import Prove.Dev.Selftest
import Prove.Dev.Vacuity
/-!
# Prove.Cli
The command table (AUTHORING §8.2): one row per command, used for dispatch and for the two help
screens. `./prove help` lists only the learner commands; `./prove dev help` lists the maintainer
and CI commands. Exit codes: 0 passed or expected outcome met; 1 the file does not do what its
header says; 2 setup problem (including a command that is still a stub).
Owner: CLI builder.
-/

namespace Prove
open Common

structure Command where
  /-- The words that select it: `["check"]`, `["dev", "facts"]`. -/
  words : List String
  /-- The left column of the help screen. -/
  usage : String
  /-- The right column; more lines are indented under it. -/
  help : List String
  dev : Bool
  run : Ctx → List String → IO UInt32

/-- `check` with a mode flag goes to the mode's handler; a checkpoint, drill or capstone (by flag,
ID or folder) to `cmdCheckSet`. -/
def cmdCheckDispatch (c : Ctx) (args : List String) : IO UInt32 := do
  -- `--sandbox` first: `check --all --sandbox` (the comparator CI job) went to `cmdCheckAll`,
  -- which ignored the flag, so comparator never ran there
  if args.contains "--sandbox" then return ← cmdSandbox c args
  if args.contains "--all" then return ← cmdCheckAll c (args.filter (· != "--all"))
  match ← setTarget? c args with
  | some d => cmdCheckSet c d args
  | none => cmdCheck c args

def commands : List Command := [
  { words := ["doctor"], usage := "./prove doctor [--project <dir>]", dev := false, run := cmdDoctor,
    help := ["toolchain commit vs tools.lock; Mathlib rev and oleans if math/ is set up; disk free;",
             "a tiny real elaboration (core, and Mathlib if present); \"sandbox available: yes/no\"",
             "(bwrap with unprivileged user namespaces); editor hint; ends \"Ready.\"",
             "--project checks a standalone project's toolchain and Mathlib revision against the pin"] },
  { words := ["path"], usage := "./prove path [essentials|software|math|math-express|mastery-software|mastery-math] [--lens code|math|both] [--list]",
    dev := false, run := cmdPath,
    help := ["set or show your path and lens; drives `next`, the generated time left and the cards;",
             "--list prints a path's lessons in order and changes nothing"] },
  { words := ["next"], usage := "./prove next", dev := false, run := cmdNext,
    help := ["next lesson on your path: repo path and short URL"] },
  { words := ["check"], usage := "./prove check <ID|file|dir> [--keep]", dev := false, run := cmdCheckDispatch,
    help := ["an exercise, a lesson (all its items), a file or a folder, through the course's grader;",
             "--keep keeps the scratch workspace under .prove-out/ws/"] },
  { words := [], usage := "./prove check --gate NN [--twin]", dev := false, run := cmdCheckDispatch,
    help := ["gate grading"] },
  { words := [], usage := "./prove check --checkpoint N [--start] [--twin] | --drill N [--twin] | --capstone <name>",
    dev := false, run := cmdCheckDispatch,
    help := ["every graded part of a checkpoint (its blank-page item, or `spec/twin` with --twin),",
             "a mastery drill or a capstone, then the set's verdict; also `./prove check CP1`;",
             "--start records a checkpoint's start time (informational only)"] },
  { words := [], usage := "./prove check … --sandbox", dev := false, run := cmdCheckDispatch,
    help := ["after the check, each file that passed goes through `lake comparator` (bwrap) and",
             "prints \"checked in a sandbox\"; core items only (not `learner_statements`, `libs` or",
             "module items). Works only on a Linux host with unprivileged user namespaces: not inside",
             "the dev container or Codespaces (`./prove doctor` says); elsewhere the verdict comes from CI"] },
  { words := ["goals"], usage := "./prove goals <file>[:line | @anchor] [--anchors] [--json]", dev := false, run := cmdGoals,
    help := ["the real proof state at a line or a `-- @at` anchor, every anchored step (--anchors), or every step; --json writes .prove-out/proof-states.json"] },
  { words := ["axioms"], usage := "./prove axioms <file|Name>", dev := false, run := cmdAxioms,
    help := ["each theorem's axiom closure (term walk, never the olean table) against the allow-list"] },
  { words := ["mutate"], usage := "./prove mutate <file> --spec S --impl I [--inputs N]", dev := false, run := cmdMutate,
    help := ["systematic mutants of I and a kill report for S, S decided over the list N",
             "(default: the file's `inputs`, else S's whole domain)"] },
  { words := ["ai-check"], usage := "./prove ai-check <file|folder> [--against CONTRACT.lean] [--spec S --impl I]", dev := false, run := cmdAiCheck,
    help := ["elaborate in scratch: errors, sorries, axioms, banned constructs, unused hypotheses (a sign",
             "of a vacuous statement); with --against, statement drift per name against the contract;",
             "mutants if a spec is named; no network"] },
  { words := ["deps"], usage := "./prove deps <file> [--json]", dev := false, run := cmdDeps,
    help := ["declaration dependency graph with sorry status (text; --json writes .prove-out/deps.json);",
             "feeds Blueprint Viewer"] },
  { words := ["hint"], usage := "./prove hint <ID> [1|2|3|4]", dev := false, run := cmdHint,
    help := ["print a hint from HINTS.md and record the level locally"] },
  { words := ["live"], usage := "./prove live <file>[:decl] | <ID>", dev := false, run := cmdLive,
    help := ["print a live.lean-lang.org link with the version caveat"] },
  { words := ["progress"], usage := "./prove progress", dev := false, run := cmdProgress,
    help := ["one JSON line to paste into /progress/ ({v:1, toolchain, path, results:[{id, verdict, at, hint}]})"] },
  { words := ["notes"], usage := "./prove notes NN", dev := false, run := cmdNotes,
    help := ["write a missing NOTES.md; refuse to overwrite answers"] },
  { words := ["my-proofs"], usage := "./prove my-proofs init [--math]", dev := false, run := cmdMyProofs,
    help := ["copy my-proofs-template/{core,mathlib} to gitignored my-proofs/ or math/my-proofs/"] },
  { words := [], usage := "./prove my-proofs export [--math] <dir>", dev := false, run := cmdMyProofs,
    help := ["a standalone Lake project pinned to the course toolchain (and Mathlib tag)"] },
  { words := ["url"], usage := "./prove url <ID|path> [--open]", dev := false, run := cmdUrl,
    help := ["short URL"] },
  { words := ["help"], usage := "./prove help", dev := false, run := fun _ _ => pure 0, help := [""] },
  -- maintainer and CI commands
  { words := [], usage := "./prove check --all [--core | --math] [--shard K/N]", dev := true, run := cmdCheckDispatch,
    help := ["what CI runs: every item as shipped, then every reference; --core or --math keeps one",
             "package, --shard K/N every N-th of its jobs from the K-th (CI runs the shards side by side)"] },
  { words := [], usage := "./prove check <ID> --reference", dev := true, run := cmdCheckDispatch,
    help := ["grade the protected solution as `check --all` does (check 13 is a gate there)"] },
  { words := ["dev", "tactics"], usage := "./prove dev tactics [--check]", dev := true, run := cmdDevTactics,
    help := ["elaborate every tactic registry demo on the pin; write generated/tactics.{core,math}.json"] },
  { words := ["dev", "constructs"], usage := "./prove dev constructs [--check]", dev := true, run := cmdDevConstructs,
    help := ["the same for constructs; also generated/structural-kinds.json from its probe file"] },
  { words := ["dev", "names"], usage := "./prove dev names [--check] [<lesson>…] | <prefix>…", dev := true, run := cmdDevNames,
    help := ["write generated/names/<lesson>.json for Name Forge from labs/models/name-forge/<lesson>.json;",
             "with prefixes (`Nat.Prime`, `Nat.add_`), print the names they cover"] },
  { words := ["dev", "facts"], usage := "./prove dev facts [--check] [--only P] [--env]", dev := true, run := cmdDevFacts,
    help := ["facts/<NN>.json, out/, states/, lean-kinds.json; --only P,Q: chapters starting with P or Q;",
             "--only engine: the selftest course; --env: the environment facts"] },
  { words := ["dev", "gen"], usage := "./prove dev gen [--check]", dev := true, run := cmdDevGen,
    help := ["PREDICT.md, PREDICT-ANSWERS.md, drills/CARDS.md, short-urls.json, live.json (browser",
             "versions of Essentials practice); starter, solution, check.toml and CONCEPTS/HINTS output lints"] },
  { words := ["dev", "labs"], usage := "./prove dev labs [--check] [<key>…]", dev := true, run := cmdDevLabs,
    help := ["lab data from labs/models/: Tactic Predictor outcomes, Evaluation Stepper frames checked by rfl"] },
  { words := ["dev", "vacuity"], usage := "./prove dev vacuity <ID>…", dev := true, run := cmdDevVacuity,
    help := ["the vacuity guard on a statement- or definition-writing item's solution: always-true,",
             "always-false and object-listing definitions (kills items), or True, False, a statement",
             "that mentions the implementation and one that inlines it (mutation items), each caught"] },
  { words := ["dev", "selftest"], usage := "./prove dev selftest", dev := true, run := cmdDevSelftest,
    help := ["every command against tools/selftest/"] }]

/-- The help screen for learner (`dev = false`) or maintainer commands. -/
def helpText (dev : Bool) : String := Id.run do
  let rows := commands.filter (·.dev == dev)
  let width := 36
  let mut out := if dev then "Maintainer and CI commands (./prove dev …)\n" else
    "Prove It engine: ./prove <command> [args]   (the shims run `lake exe prove`)\n\nLearner commands\n"
  for r in rows do
    let pad := if r.usage.length < width then String.ofList (List.replicate (width - r.usage.length) ' ') else ""
    match r.help with
    | [] | [""] => out := out ++ r.usage ++ "\n"
    | first :: more =>
      if r.usage.length < width then out := out ++ r.usage ++ pad ++ first ++ "\n"
      else out := out ++ r.usage ++ "\n" ++ String.ofList (List.replicate width ' ') ++ first ++ "\n"
      for m in more do out := out ++ String.ofList (List.replicate width ' ') ++ m ++ "\n"
  out := out ++ (if dev then "" else
    "\nGlobal flags: --root <dir> (a fixture course), --no-color; NO_COLOR and non-TTY output are honoured.\nMaintainer and CI commands: ./prove dev help\n")
  return out

/-- Find the command for the argument words; longest match first. -/
def lookup (args : List String) : Option (Command × List String) :=
  let named := commands.filter (!·.words.isEmpty)
  let sorted := named.toArray.qsort (fun a b => a.words.length > b.words.length) |>.toList
  sorted.findSome? fun c =>
    if args.take c.words.length == c.words then some (c, args.drop c.words.length) else none

def dispatch (c : Ctx) : IO UInt32 := do
  match c.args with
  | [] | ["help"] | ["-h"] | ["--help"] => IO.print (helpText false); return exitPass
  | ["dev"] | ["dev", "help"] => IO.print (helpText true); return exitPass
  | args =>
    match lookup args with
    | some (cmd, rest) =>
      unless ["path", "next", "url", "progress", "hint", "notes", "live"].contains (cmd.words.headD "") do
        ensureWorker c
      cmd.run c rest
    | none =>
      IO.eprintln s!"unknown command: {" ".intercalate args}\n\n{helpText false}"
      return exitSetup

end Prove
