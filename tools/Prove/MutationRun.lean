-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Spawn
import Prove.Workspace
import Prove.Mutation
/-!
# Prove.MutationRun
The CLI side of mutation grading (AUTHORING §8.3 step 4, §8.5 check 17, §8.8), before any learner
code runs:

1. the implementation's block is read from the protected solution, and its systematic candidates
   are made (`Prove.Mutation.candidates`); hand mutants come from `solutions/…/mutants/M<k>/`
   (the implementation's block of each `.lean`, the first line of `WHAT.md` and its `lesson:`);
2. a **reference run** elaborates the solution, the hidden fragment and every candidate with a kill
   probe for the reference statement (course text only, its own workspace): a candidate that does
   not elaborate is discarded, the first `max` that do are kept, and of those only the ones the
   reference statement kills count (§8.5 check 17, "killable"). A hand mutant the reference does
   not kill is a course problem;
3. the plan's fragments: the mutants with kill probes for the learner's statement (appended to
   `Graded.lean`) and the mutants alone (appended to `Challenge.lean`, so the clean process can
   check that each one means the same in the learner's file).

`runProbes` is the same reference run for `./prove mutate` and the Mutation Arena.
Owner: engine owner.
-/

namespace Prove
open Common System

structure HandMutant where
  folder : String
  block : String
  what : String
  lesson : Option String
  deriving Repr, Inhabited

/-- The hand mutants of an item: `solutions/<item>/mutants/M<k>/<Name>.lean` (the implementation's
block) and `WHAT.md` (one line, plus `lesson: NN-LL`). -/
def loadHandMutantsIn (dir : FilePath) (impl : String) : IO (Array HandMutant × Array String) := do
  let mut out : Array HandMutant := #[]
  let mut problems : Array String := #[]
  for m in (← listDir dir).filter (·.startsWith "M") do
    let leans : Array String := (← listDir (dir / m)).filter (·.endsWith ".lean")
    let some (file : String) := leans[0]?
      | problems := problems.push s!"course problem: mutants/{m} has no .lean file"; continue
    let lines := Text.splitLines (← IO.FS.readFile (dir / m / file))
    let some (a, b) := Mutation.implBlock? lines impl
      | problems := problems.push s!"course problem: mutants/{m}/{file} has no `def {impl}`"; continue
    let whatFile := dir / m / "WHAT.md"
    let whatLines ← if ← whatFile.pathExists then pure (Text.splitLines (← IO.FS.readFile whatFile)) else pure #[]
    let body := whatLines.filter fun l => !Text.isBlank l && !(Text.trim l).startsWith "lesson:" && !(Text.trim l).startsWith "<!--"
    let lesson := (whatLines.findSome? fun l => Text.dropPrefix? (Text.trim l) "lesson:").map Text.trim
    out := out.push { folder := m, block := "\n".intercalate (lines.extract a (b + 1)).toList,
                      what := Text.trim (body[0]?.getD s!"the hand-written mutant {m}"), lesson }
  return (out, problems)

def loadHandMutants (f : ItemFiles) (impl : String) : IO (Array HandMutant × Array String) :=
  loadHandMutantsIn (f.solutionDir / "mutants") impl

/-- One mutant of a reference run: did it elaborate, was it killed? -/
structure ProbeResult where
  name : String
  elaborated : Bool
  killed : Bool
  /-- The first error of its kill probe, if any. -/
  probeError : Option String := none
  deriving Repr, Inhabited

/-- Elaborate `base` (a course file's text, plus fragments) followed by the probes of `muts`
against statement `spec`, in a workspace of its own, and read each mutant's verdict. -/
def runProbes (c : Ctx) (pkg : Package) (label : String) (base : String) (ns impl : String)
    (muts : Array (String × String)) (spec : String) (inputs : String) (heartbeats timeout : Nat) :
    IO (Except String (Array ProbeResult)) := do
  let frag := Mutation.fragment ns impl muts (some spec) inputs
  let text := (gradedText base #[frag]).1
  let ws ← Workspace.create c label
  try
    let file := ws.dir / "Reference.lean"
    IO.FS.writeFile file text
    let out := ws.dir / "reference.worker.json"
    let a : WorkerArgs := { file := file.toString, out := out.toString, moduleName := some "Reference",
                            heartbeats, root := some c.layout.root.toString, states := false }
    let r ← runWorker c pkg a.toArgs timeout
    if r.timedOut then return .error s!"the mutation probes took longer than {timeout} s"
    let .ok w ← WorkerOutput.load out | return .error s!"the mutation probes stopped without a result:\n{(r.stderr.take 2000).toString}"
    let space := if ns.isEmpty then "Hidden.Mutation" else s!"{ns}.Hidden.Mutation"
    let errsIn := fun (d : WDecl) => match d.range with
      | some rg => w.messages.filter fun (m : WMessage) => m.severity == "error" && rg.line ≤ m.range.line && m.range.line ≤ rg.endLine
      | none => #[]
    return .ok <| muts.map fun (m, _) =>
      let def? := w.decls.find? (·.name == s!"{space}.{m}")
      let kill? := w.decls.find? (·.name == s!"{space}.kill_{m}")
      let elaborated := def?.any fun d => (errsIn d).isEmpty && !d.usesSorry
      let killErr := kill?.bind fun d => (errsIn d)[0]?.map (·.text)
      let killed := elaborated && kill?.any fun d => (errsIn d).isEmpty && !d.usesSorry
      { name := m, elaborated, killed, probeError := killErr }
  finally
    ws.remove

/-- What the graded run appends for mutation (check 17). -/
structure MutationPlan where
  /-- `Graded.lean`: the mutants and their kill probes for the learner's statement. -/
  gradedFragment : String
  /-- `Challenge.lean`: the mutants alone. -/
  challengeFragment : String
  rows : Array MutantRow
  specFull : String
  implShort : String
  /-- Full names a learner statement may never use (check 11). -/
  forbid : Array String
  problems : Array String
  deriving Inhabited

/-- Plan the mutation probes of an item from course text (see the module doc). -/
def planMutation (c : Ctx) (cfg : CheckConfig) (f : ItemFiles) (m : MutationSpec) (solution : String)
    (hidden : Array String) : IO MutationPlan := do
  let ns := Mutation.fileNamespace solution
  let pre := if ns.isEmpty then "" else ns ++ "."
  let implShort := (m.impl.splitOn ".").getLastD m.impl
  let base : MutationPlan := { gradedFragment := "", challengeFragment := "", rows := #[],
                               -- the full dotted name: `Meter.record`, never `record` alone
                               -- (open-25-02-mutation-dotted-impl, open-25-03-mutation-dotted-impl)
                               specFull := pre ++ m.spec, implShort, forbid := #[pre ++ m.impl],
                               problems := #[] }
  let lines := Text.splitLines solution
  let some (a, b) := Mutation.implBlock? lines m.impl
    | return { base with problems := #[s!"course problem: the solution has no `def {m.impl}` to mutate"] }
  let block := "\n".intercalate (lines.extract a (b + 1)).toList
  let cands := Mutation.candidates block
  let (hand, hp) ← loadHandMutants f m.impl
  let sys := cands.mapIdx fun i k => (s!"sm{i + 1}", k.text)
  let hm := hand.mapIdx fun i h => (s!"hm{i + 1}", h.block)
  let base' := (gradedText solution hidden).1
  match ← runProbes c f.pkg s!"{f.id}-mutation" base' ns m.impl (sys ++ hm) m.spec m.inputs cfg.heartbeats cfg.timeout with
  | .error e => return { base with problems := hp.push s!"course problem: {e}" }
  | .ok res =>
    let sysRes := res.extract 0 sys.size
    let handRes := res.extract sys.size res.size
    -- the first `max` candidates that elaborate; of those, the ones the reference statement kills
    let kept := (sysRes.filter (·.elaborated)).extract 0 m.max
    let killable := (kept.filter (·.killed)).map (·.name)
    let mut problems := hp
    for (h, r) in hand.zip handRes do
      unless r.elaborated do problems := problems.push s!"course problem: the hand mutant {h.folder} does not elaborate"
      if r.elaborated && !r.killed then
        problems := problems.push s!"course problem: the reference statement does not reject the hand mutant {h.folder} ({h.what})"
    let chosen := hm ++ sys.filter (killable.contains ·.1)
    let space := if ns.isEmpty then "Hidden.Mutation" else s!"{ns}.Hidden.Mutation"
    let rows : Array MutantRow := chosen.map fun (n, _) =>
      let h? := if n.startsWith "hm" then hand[(n.drop 2).toString.toNat!.pred]? else none
      { name := s!"{space}.{n}", kill := s!"{space}.kill_{n}", hand := h?.isSome,
        what := (h?.map (·.what)).getD "", lesson := h?.bind (·.lesson) }
    return { base with
      gradedFragment := Mutation.fragment ns m.impl chosen (some m.spec) m.inputs,
      challengeFragment := Mutation.fragment ns m.impl chosen none m.inputs,
      rows, forbid := base.forbid ++ rows.map (·.name), problems }

end Prove
