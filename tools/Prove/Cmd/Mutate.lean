-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.MutationRun
import Prove.Check
import Grade.Mutation
/-!
# Prove.Cmd.Mutate
`mutate` (AUTHORING §8.2, §8.8): the systematic mutants of an implementation in a file and a kill
report for a statement, for a learner exploring 12-04 on their own file. Each mutant is named by
the line it changes (this is the learner's own exploration, not grading). The statement is
decided over `--inputs <Name>` (a `List` in the file), else over the file's own `inputs` if it
declares one, else over its whole domain (finite types only). The implementation itself is
probed too: a statement that rejects it is false. `ai-check` (scratch elaboration of an AI fixture
against a contract) lands before 26-05.
Owner: CLI builder.
-/

namespace Prove
open Common

/-- The value after `flag` in `args`. -/
def flagValue (args : List String) (flag : String) : Option String :=
  match args.dropWhile (· != flag) with
  | _ :: v :: _ => some v
  | _ => none

/-- `./prove mutate <file> --spec S --impl I [--inputs N]`: systematic mutants and a kill report. -/
def cmdMutate (c : Ctx) (args : List String) : IO UInt32 := do
  let usage := "usage: ./prove mutate <file> --spec S --impl I [--inputs N]"
  let (some spec, some impl) := (flagValue args "--spec", flagValue args "--impl")
    | throw <| IO.userError usage
  let file ← match args.filter (fun a => !a.startsWith "--" && some a != flagValue args "--spec" &&
      some a != flagValue args "--impl" && some a != flagValue args "--inputs") with
    | [f] => pure f
    | _ => throw <| IO.userError usage
  let p ← absPath file
  unless ← p.pathExists do throw <| IO.userError s!"usage: {file} does not exist"
  let text ← IO.FS.readFile p
  let lines := Text.splitLines text
  let some (a, b) := Mutation.implBlock? lines impl
    | throw <| IO.userError s!"usage: {file} has no `def {impl}`"
  let block := "\n".intercalate (lines.extract a (b + 1)).toList
  let cands := Mutation.candidates block
  let ns := Mutation.fileNamespace text
  let inputs := (flagValue args "--inputs").getD <|
    if lines.any (fun l => (Text.trim l).startsWith "def inputs") then "inputs" else ""
  let rel := relOf c p
  let pkg := if rel.startsWith "math/" then Package.math else .core
  let muts := #[("orig", block)] ++ cands.mapIdx fun i k => (s!"sm{i + 1}", k.text)
  let res ← match ← runProbes c pkg "mutate" text ns impl muts spec inputs heartbeatCap maxTimeout with
    | .ok r => pure r
    | .error e => throw <| IO.userError s!"setup problem: {e}"
  let some orig := res[0]? | throw <| IO.userError "setup problem: no result"
  unless orig.elaborated do
    throw <| IO.userError s!"usage: `{impl}` did not elaborate as a copy; check {file} first (./prove check {file})"
  let on := if inputs.isEmpty then "over its whole domain" else s!"over `{inputs}`"
  IO.println s!"{rel}: systematic mutants of `{impl}` (line {a + 1}), statement `{spec}` decided {on}"
  if orig.killed then
    IO.println s!"warning: `{spec}` rejects `{impl}` itself: the statement is false for the implementation"
  let mut killed := 0
  let mut survived := 0
  let mut shown := 0
  let mut discarded := 0
  let mut undecided := 0
  for (k, r) in cands.zip (res.extract 1 res.size) do
    if !r.elaborated then discarded := discarded + 1; continue
    if shown ≥ 12 then continue
    shown := shown + 1
    -- only `decide` finding the statement true is a survivor (regression red team 2): any other
    -- probe error means the statement could not be decided or applied to an input
    let verdict := if r.killed then "killed"
      else if r.probeError.any Grade.evalProblemText then "not decided"
      else if r.probeError.any (!Grade.survivedText ·) then "not checked"
      else "survived"
    if r.killed then killed := killed + 1
    else if verdict == "survived" then survived := survived + 1
    else undecided := undecided + 1
    IO.println s!"  M{shown}  line {a + 1 + k.line}: `{k.before}` → `{k.after}`  {verdict}"
  IO.println s!"{shown} mutant{if shown == 1 then "" else "s"}: {killed} killed, {survived} survived{if undecided == 0 then "" else s!", {undecided} not decided or not checked"}{if discarded == 0 then "" else s!"; {discarded} candidate{if discarded == 1 then "" else "s"} did not elaborate and {if discarded == 1 then "was" else "were"} discarded"}"
  if let some e := (res.extract 1 res.size).findSome? fun r => r.probeError.filter fun e => !Grade.evalProblemText e && !Grade.survivedText e then
    IO.println s!"not checked: `{spec}` could not be applied to an input ({Grade.oneLine e 200}); write it as `∀ x, …` about `f x`"
  if undecided > 0 && (Text.splitLines block).any (fun l => (Text.trim l).startsWith "termination_by") then
    IO.println s!"not decided: `{impl}` is defined by well-founded recursion (`termination_by`), which `decide` does not unfold (lesson 09-03); prove its tests with `decide +kernel`, and mutate a structurally recursive copy of it (a fuel argument, as in 09-03)"
  if survived > 0 then
    IO.println "a survivor is a wrong version your statement accepts, or a change that does not change the function on these inputs; read it and decide which"
  return exitPass

end Prove
