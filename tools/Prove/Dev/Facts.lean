-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Course
import Prove.Check
import Prove.Syntax
import Prove.Dev.Registry
import Prove.Cmd.Goals
import Prove.Cmd.MyProofs
import Prove.Spawn
/-!
# Prove.Dev.Facts
Generated facts (AUTHORING §9). `dev facts` first writes `generated/lean-kinds.json` from the probe
file `tools/registry/core/Kinds.lean`, then runs every demo, example and graded item of the
selected chapters and writes `generated/facts/<NN>.json` (one shard per chapter), `generated/out/`
(the normalised `./prove` output of each file) and `generated/states/<key>.json` (§9.2, from the
worker's steps). `--only engine` runs the selftest course into `facts/engine.json`. `--check`
compares verdicts, kinds, counts and normalised text (never `seconds` or the build date).
`--env` (§9.6) runs on a clean CI runner and lands with the CI workflows. Each chapter's examples and
demos are also checked against its gate and twin (`gateLeaks`): none may prove a locked gate
statement up to renaming and the order of hypotheses.
Owner: CLI builder.
-/

namespace Prove
open Common System Lean

/-- `generated/lean-kinds.json` from the probe file. Tags shared by two kinds become prefix rules,
which come first so that `classify` tries them before any tag rule. -/
def genLeanKinds (c : Ctx) (check : Bool) : IO Bool := do
  -- the core probes, then the math package's (`linarith failed`, …) when it is set up: their
  -- demos pinned messages as `error unclassified …` (open-30-requests §2, open-31-engine-requests §1)
  let mathProbe := registryDir c / "math" / "Kinds.lean"
  -- `KindsMeta.lean` imports `Lean`, which changes other probes' messages, so it is a file of its own
  let probes := #[(registryDir c / "core" / "Kinds.lean", Package.core, "core", "Kinds"),
      (registryDir c / "core" / "KindsMeta.lean", Package.core, "core", "KindsMeta")] ++
    (if (← mathReady c) && (← mathProbe.pathExists) then #[(mathProbe, Package.math, "math", "Kinds")] else #[])
  let mut rows : Array KindRule := #[]
  let mut ok := true
  for (probe, pkg, dirName, stem) in probes do
    let w ← elaborateDemo c probe pkg
    let regions := entryRegions (← IO.FS.readFile probe) "-- @kind "
    for (spec, lo, hi) in regions do
      let (kind, pre) := match spec.splitOn " | " with
        | [k, p] => (Text.trim k, Text.trim p)
        | _ => (Text.trim spec, "")
      -- the first message of the region with the prefix (a probe may warn before it errs: `simp`
      -- names a looping lemma before it hits the recursion limit)
      let inRegion := fun (m : WMessage) => lo ≤ m.range.line && m.range.line < hi
      let some m := (w.messages.find? fun m => inRegion m && !pre.isEmpty && m.text.startsWith pre).orElse
          fun _ => w.messages.find? inRegion
        | IO.eprintln s!"problem: {kind}: its probe produced no message"; ok := false; continue
      unless m.text.startsWith pre do
        IO.eprintln s!"problem: {kind}: the message starts {(m.text.splitOn "\n").headD ""}, not {pre}"; ok := false
      rows := rows.push { kind, tag := m.tag, textPrefix := pre, demo := s!"tools/registry/{dirName}/{stem}.lean#{kind}" }
  -- without the math package, its kinds stay as committed (as `dev constructs` keeps its registry);
  -- tested by package, not by the number of probes (a second core probe, `KindsMeta.lean`, made a
  -- count test drop them, so `dev facts --check` said STALE on every host without Mathlib)
  unless probes.any (·.2.1 == Package.math) do
    if let .ok old ← LeanKinds.load ({ root := c.engineRoot } : Layout).leanKindsFile then
      rows := rows ++ old.kinds.filter (·.demo.startsWith "tools/registry/math/")
  let shared := fun (r : KindRule) => r.tag.isEmpty || (rows.filter (·.tag == r.tag)).size > 1
  for r in rows do
    if shared r && r.textPrefix.isEmpty then
      IO.eprintln s!"problem: {r.kind}: its tag is empty or shared, so it needs a text prefix"; ok := false
  let kinds := (rows.filter shared).map ({ · with tag := "" }) ++ rows.filter (!shared ·)
  unless ok do return false
  -- toolchain facts live in the engine checkout, also when `--root` names a fixture course
  writeOrCheck { c with layout := { root := c.engineRoot } } ({ root := c.engineRoot } : Layout).leanKindsFile (toJson ({ v := 1, toolchain := Lean.githash, kinds } : LeanKinds)) check

def verdictWord (o : Observed) : String :=
  match o.describe with
  | .pass | .linter _ => if o.failedChecks.isEmpty then "pass" else "fail"
  | .sorry _ => "sorry"
  | .error .. | .unsolved | .parseError _ => "error"
  | .axioms _ => "axioms"
  | .refuted _ => "refuted"
  | .policy _ => "policy"
  | .timeout => "timeout"
  | .survives _ => "fail"

/-- The fact entries of one file (§9.1): `<key>` with the verdict, counts and the axiom list
(the union over the file's declarations), and `<key>#<anchor>` with `goals_after` and `cases` at
each anchored step and `eval` at each anchored `#eval`, with the anchor's `line` (for "put the
cursor on line N" instructions, `{{fact <key>#<anchor> line}}`). `w` carries the steps of a plain
file. -/
def factsOf (key : String) (r : ItemResult) (w? : Option WorkerOutput) (versionScoped : Bool) :
    Array (String × Json) := Id.run do
  let errs := r.errors.filter (·.severity == "error")
  let axs := match w? with
    | some w => w.learnerDecls.foldl (fun (acc : Array String) (d : WDecl) =>
        acc ++ d.axioms.filter fun a => a != "sorryAx" && !acc.contains a) #[]
    | none => r.axioms
  let main := Json.mkObj [
    ("verdict", verdictWord r.observed), ("met", r.met), ("target", toString r.target),
    ("first_error_kind", match r.observed.parseError, r.observed.firstError with
      | some _, _ => "parse-error" | _, some (k, _) => k | _, _ => Json.null),
    ("first_error_line", match errs[0]? with | some m => toJson m.range.line | none => Json.null),
    ("errors", errs.size), ("warnings", (r.errors.filter (·.severity == "warning")).size),
    ("sorries", r.observed.sorryDecls.size), ("axioms", toJson axs),
    ("version_scoped", versionScoped),
    ("seconds", toJson (((w?.map (fun (w : WorkerOutput) => w.elapsedMs)).getD 0).toFloat / 1000))]
  let mut out : Array (String × Json) := #[(key, main)]
  let mut anchors : Array (String × List (String × Json)) := #[]
  for s in ((w?.map (·.steps)).getD #[]) do
    if let some a := s.anchor then
      unless anchors.any (·.1 == a) do
        anchors := anchors.push (a, [("goals_after", toJson s.after.size), ("cases", toJson s.new.size),
          ("line", toJson s.range.line)])
  for e in ((w?.map (·.evals)).getD #[]) do
    if let some a := e.anchor then
      anchors := match anchors.findIdx? (·.1 == a) with
        | some i => anchors.modify i fun (a, kv) => (a, kv ++ [("eval", toJson e.text)])
        | none => anchors.push (a, [("eval", toJson e.text), ("line", toJson e.range.line)])
  for (a, kv) in anchors do out := out.push (s!"{key}#{a}", Json.mkObj kv)
  return out

/-- The abridged output for `generated/out/<key>.txt` (§9.1): exactly what `./prove check` prints
for the file (`renderText`, every learner error and warning in full), without its hints and
raw-log lines. -/
def outText (c : Ctx) (r : ItemResult) : String :=
  let ls := (renderText { c with color := false } r).splitOn "\n" |>.filter fun l =>
    !l.startsWith "hints: " && !l.startsWith "raw log: "
  "\n".intercalate ls ++ "\n"

/-- `seconds` is advisory and never diffed (§8.10). -/
partial def stripSeconds : Json → Json
  | .obj kvs => Json.mkObj ((kvs.toList.filter (·.1 != "seconds")).map fun (k, v) => (k, stripSeconds v))
  | x => x

/-! ## Gate statements proved in lessons (open-05-gate-leak-lint) -/

/-- Split at the top level (outside `()`, `[]`, `{}`, `⟨⟩`) on a separator. -/
def splitTop (s : String) (sep : String) : Array String := Id.run do
  let cs := s.toList.toArray
  let sp := sep.toList
  let mut out := #[]
  let mut cur : Array Char := #[]
  let mut depth : Int := 0
  let mut i := 0
  while i < cs.size do
    let ch := cs[i]!
    if "([{⟨".toList.contains ch then depth := depth + 1
    if ")]}⟩".toList.contains ch then depth := depth - 1
    if depth == 0 && (cs.extract i (i + sp.length)).toList == sp then
      out := out.push (Text.trim (String.ofList cur.toList)); cur := #[]; i := i + sp.length
    else cur := cur.push ch; i := i + 1
  return out.push (Text.trim (String.ofList cur.toList))

#guard splitTop "¬(p → q) → r → s" " → " == #["¬(p → q)", "r", "s"]

/-- The leading binders `(a b : T) {c : U}` of a pretty-printed type and the rest after `, `. -/
def leadingBinders (t : String) : Array (String × String) × String := Id.run do
  let some rest := Text.dropPrefix? t "∀ " | return (#[], t)
  let parts := splitTop rest ", "
  let some binders := parts[0]? | return (#[], t)
  let body := ", ".intercalate (parts.extract 1 parts.size).toList
  let mut out := #[]
  for g in splitTop binders " " |>.foldl (fun (acc : Array String) w =>
      -- re-join the words of one bracketed group
      if acc.isEmpty || "([{".toList.contains (w.toList.headD ' ') then acc.push w
      else acc.modify (acc.size - 1) (· ++ " " ++ w)) #[] do
    let inner := (String.ofList ((g.toList.drop 1).dropLast))
    match inner.splitOn " : " with
    | names :: ty => for n in names.splitOn " " do
        unless n.isEmpty do out := out.push (n, " : ".intercalate ty)
    | [] => pure ()
  return (out, body)

#guard leadingBinders "∀ (p q : Prop), ¬(p ∨ q) → ¬p ∧ ¬q" == (#[("p", "Prop"), ("q", "Prop")], "¬(p ∨ q) → ¬p ∧ ¬q")

/-- Rename whole identifier tokens of `s` by `f`. -/
def renameIdents (s : String) (f : String → Option String) : String := Id.run do
  let isId := fun (ch : Char) => ch.isAlphanum || ch == '_' || ch == '\'' || ch == '.'
  let mut out := ""
  let mut word := ""
  for ch in s.toList do
    if isId ch then word := word.push ch
    else
      out := out ++ (f word).getD word ++ ch.toString; word := ""
  return out ++ (f word).getD word

/-- Every order of a list (`n!` of them; callers keep `n` small). -/
partial def perms : List Nat → List (List Nat)
  | [] => [[]]
  | xs => xs.flatMap fun x => (perms (xs.erase x)).map (x :: ·)

#guard (perms [0, 1, 2]).length == 6

/-- A statement's shape, the same for every renaming of its bound variables and every order of
its hypotheses: binder types, the sorted premises and the conclusion, with the binders named by
position, minimised over the orders of the binders (at most six). `none` for no statement. -/
def statementKey (type : String) : String := Id.run do
  -- a pretty-printed type wraps at the worker's width: one space for each run of whitespace, so a
  -- wrapped `→` still splits (open-04-04-gate-leak-false-match)
  let type := " ".intercalate ((type.split Char.isWhitespace).toList.map (·.toString) |>.filter (!·.isEmpty))
  let (bs, body) := leadingBinders type
  let parts := if (splitTop body " ↔ ").size > 1 then #[body] else splitTop body " → "
  let concl := parts.back?.getD body
  let prems := parts.pop
  let n := bs.size
  let orders : List (List Nat) := if n ≤ 6 then perms (List.range n) else [List.range n]
  let mut best : Option String := none
  for σ in orders do
    let ren := fun (w : String) => (bs.findIdx? (·.1 == w)).map fun i => s!"#{σ[i]!}"
    let tys := (bs.map fun (_, t) => renameIdents t ren).qsort (· < ·)
    let ps := (prems.map (renameIdents · ren)).qsort (· < ·)
    let key := s!"{" ".intercalate tys.toList} | {" ; ".intercalate ps.toList} ⊢ {renameIdents concl ren}"
    best := some (match best with | some b => if key < b then key else b | none => key)
  return best.getD type

#guard statementKey "∀ (p q : Prop), ¬(p ∨ q) → ¬p ∧ ¬q" == statementKey "∀ (b a : Prop), ¬(a ∨ b) → ¬a ∧ ¬b"
#guard statementKey "∀ (p q : Prop), p → q → p ∧ q" == statementKey "∀ (p q : Prop), q → p → p ∧ q"
#guard statementKey "∀ (p q : Prop), ¬(p ∨ q) → ¬p ∧ ¬q" != statementKey "∀ (p q : Prop), ¬p ∧ ¬q → ¬(p ∨ q)"
#guard statementKey "∀ (p q : Prop),\n    p →\n      q → p ∧ q" == statementKey "∀ (p q : Prop), q → p → p ∧ q"
#guard statementKey "∀ (p q : Prop),\n    p ∧ q →\n      q" != statementKey "∀ (p q : Prop), p → q"

/-- Theorems of the chapter's examples and demos that prove a locked statement of its gate or
twin, up to renaming and the order of hypotheses (a gate law printed in full in a lesson, chapter
05 round 1). A theorem with `sorry` proves nothing; `-- @gate-leak-ok reason=…` on its line or the
line above allows a deliberate exception. -/
def gateLeaks (c : Ctx) (dir : FilePath) (plain : Array (FilePath × WorkerOutput)) : IO (Array String) := do
  let mut gates : Array (String × String × String) := #[]   -- (key, gate decl, gate file)
  for sub in ["gate", "gate/twin"] do
    let d := dir / sub
    unless ← (d / "check.toml").pathExists do continue
    let .ok cfg ← CheckConfig.load (d / "check.toml") | continue
    for n in (← listDir d).filter (·.endsWith ".lean") do
      let (_, w) ← checkPlainFile c (d / n)
      for dcl in w.learnerDecls do
        if dcl.kind == "theorem" && cfg.locked.any (nameMatches · dcl.name) then
          gates := gates.push (statementKey dcl.type, dcl.name, relOf c (d / n))
  let mut out := #[]
  for (p, w) in plain do
    let lines := Text.splitLines (← IO.FS.readFile p)
    for dcl in w.learnerDecls do
      unless dcl.kind == "theorem" && !dcl.usesSorry do continue
      let ln := (dcl.range.map (·.line)).getD 0
      let allowed := [ln, ln - 1].any fun l => ((lines[l - 1]?.getD "").splitOn "@gate-leak-ok").length > 1
      if allowed then continue
      if let some (_, g, gf) := gates.find? (·.1 == statementKey dcl.type) then
        out := out.push s!"{relOf c p}:{ln}: `{dcl.name}` proves the statement of gate theorem `{g}` ({gf}), up to names and the order of hypotheses; a lesson must not give a gate law away. Change the example, or mark a deliberate exception `-- @gate-leak-ok reason=…`"
  return out

/-- `key = "value"` lines of a small sidecar (`#` comments). -/
def sidecarValues (text : String) : Array (String × String) :=
  (Text.splitLines text).filterMap fun l => do
    let l := Text.trim ((l.splitOn "#").headD l)
    let k :: rest@(_ :: _) := l.splitOn "=" | none
    let v := Text.trim ("=".intercalate rest)
    guard (v.length ≥ 2 && v.startsWith "\"" && v.endsWith "\"")
    return (Text.trim k, String.ofList ((v.toList.drop 1).dropLast))

#guard sidecarValues "# c\nagainst = \"chapters/x/CONTRACT.lean\"  # n\nspec = \"spec\"\n" ==
  #[("against", "chapters/x/CONTRACT.lean"), ("spec", "spec")]

/-- A run's own workspace folder (`.prove-out/ws/<id>-<pid>-<n>-<nanos>/`) left out of an output. -/
def dropWorkspaces (s : String) : String :=
  let parts := s.splitOn ".prove-out/ws/"
  parts.headD "" ++ String.join (parts.drop 1 |>.map fun p => String.ofList ((p.toList.dropWhile (· != '/')).drop 1))

#guard dropWorkspaces "x .prove-out/ws/ai-check-mutate-1-2-3/Limiter.lean: y" == "x Limiter.lean: y"

/-- `./prove ai-check` on each fixture of `dir` that declares it with a sidecar
`<Stem>.aicheck.toml` (optionally `against`, and `spec` with `impl`: course paths and names), run
as a learner runs it; the normalised output is `generated/out/<key>.aicheck.txt`, quoted with
`:::expected <key>.aicheck` (open-26-requests §1). The fixture is `<Stem>.lean` or
`<Stem>.lean.txt` beside the sidecar. Returns the problems. -/
def aiCheckFacts (c : Ctx) (dir : FilePath) (write : Bool) : IO (Array String) := do
  let mut problems := #[]
  for rel in (← filesUnder dir).filter (·.endsWith ".aicheck.toml") do
    let side := dir / rel
    let stem := (rel.dropSuffix ".aicheck.toml").toString
    let mut ext? : Option String := none
    for e in [".lean", ".lean.txt"] do
      if ext?.isNone && (← (dir / (stem ++ e)).pathExists) then ext? := some e
    let some ext := ext? | problems := problems.push s!"{relOf c side}: no {stem}.lean or {stem}.lean.txt beside it"; continue
    let kv := sidecarValues (← IO.FS.readFile side)
    let get := fun (k : String) => (kv.find? (·.1 == k)).map (·.2)
    -- no `against` (or `against = ""`): the file checked on its own, as a learner audits an
    -- agent's statement; with `spec` and `impl` alone, `ai-check` adds `./prove mutate`
    -- (open-45-03-engine-requests §2, open-45-gate-requests §2)
    let against := (get "against").getD ""
    let some key := factKeyOf? (relOf c (dir / (stem ++ ".lean")))
      | problems := problems.push s!"{relOf c side}: not under a chapter folder"; continue
    -- `--check` compares facts, never `generated/out/` texts: the run is only needed to write
    unless write do continue
    let extra := match get "spec", get "impl" with
      | some sp, some im => #["--spec", sp, "--impl", im]
      | _, _ => #[]
    let app := c.binDir / (if System.Platform.isWindows then "prove.exe" else "prove")
    let r ← runWithTimeout app.toString (#["--root", c.layout.root.toString, "--no-color", "ai-check",
        relOf c (dir / (stem ++ ext))] ++ (if against.isEmpty then #[] else #["--against", against]) ++ extra)
        (some c.layout.root) #[("NO_COLOR", some "1")] 900
    if r.exitCode.isNone then problems := problems.push s!"{relOf c side}: ai-check did not finish"; continue
    let text := Normalize.normalize { root := some c.layout.root.toString } (dropWorkspaces r.stdout)
    if write then
      let p := c.layout.outFile (key ++ ".aicheck")
      if let some d := p.parent then IO.FS.createDirAll d
      IO.FS.writeFile p text
  return problems

/-- The facts of one chapter folder of the course `c`; with `writeAux`, also its
`generated/out/` and `generated/states/` files. Also returns the gate-leak problems. -/
def chapterFacts (c : Ctx) (dir : FilePath) (writeAux : Bool) : IO (Array (String × Json) × Array String) := do
  let mut out := #[]
  let mut plain := #[]
  for j in ← jobsUnder c dir (fixtures := true) do
    match j with
    | .item f =>
      for r in ← checkItem c f {} do
        let key := (factKeyOf? r.file).getD r.file
        out := out ++ factsOf key r none false
        if writeAux then writeFileIn (c.layout.outFile key) (outText c r)
      -- an exercise's solution must not prove a gate law either (open-05-gate-leak-lint, round 2)
      if f.id.kind matches .exercise .. | .readState | .mixed then
        for n in (← listDir f.solutionDir).filter (·.endsWith ".lean") do
          plain := plain.push (f.solutionDir / n, (← checkPlainFile c (f.solutionDir / n)).2)
    | .file p =>
      let text ← IO.FS.readFile p
      let (r, w) ← checkPlainFile c p (states := true)
      plain := plain.push (p, w)
      let side := p.withExtension "check.toml"
      let vscoped ← if ← side.pathExists then pure ((← CheckConfig.load side).toOption.any (·.versionScoped)) else pure false
      out := out ++ factsOf r.id r (some w) (vscoped || (text.splitOn "-- @version-scoped").length > 1)
      if writeAux then
        writeFileIn (c.layout.outFile r.id) (outText c r)
        unless w.steps.isEmpty do writeJson (c.layout.statesFile r.id) (statesDoc r.id w)
        -- a demo's `./prove axioms` lines, quotable as `{{output <key>.axioms}}`
        -- (open-23-axioms-output-fact)
        if (relOf c p).splitOn "/" |>.contains "demos" then
          let (allowedFor, listName) ← allowListFor p
          writeFileIn (c.layout.outFile (r.id ++ ".axioms"))
            ("\n".intercalate (axiomsLines w.learnerDecls allowedFor listName).1.toList ++ "\n")
    | .skipped _ => pure ()
  return (out, (← gateLeaks c dir plain) ++ (← aiCheckFacts c dir writeAux))
where
  writeFileIn (p : FilePath) (t : String) : IO Unit := do
    if let some d := p.parent then IO.FS.createDirAll d
    IO.FS.writeFile p t

/-- `./prove dev facts [--check] [--only NN[,NN…]|engine] [--env]`. -/
def cmdDevFacts (c : Ctx) (args : List String) : IO UInt32 := do
  if args.contains "--env" then notImplementedIO "Prove.cmdDevFacts --env (lands with the CI workflows, §9.6)"
  let check := args.contains "--check"
  let only := match args.dropWhile (· != "--only") with | _ :: p :: _ => some p | _ => none
  unless ← genLeanKinds c check do return exitFail
  let date := String.ofList ((← nowIso).toList.take 10)
  let mathRev := ← do
    let m := c.layout.root / "math" / "lake-manifest.json"
    if ← m.pathExists then
      let pk := (jArr (← readJson m) "packages").find? (jStr · "name" == "mathlib")
      pure ((pk.map (toJson <| jStr · "rev")).getD Json.null)
    else pure Json.null
  -- shards: (name, course ctx, chapter folders, write states and out)
  let mut shards : Array (String × Ctx × Array FilePath × Bool) := #[]
  if only == some "engine" then
    let ec := { c with layout := { root := c.engineRoot / "tools" / "selftest" / "course" } }
    let ds ← (← listDir (ec.layout.chaptersDir .core)).mapM fun n => pure (ec.layout.chaptersDir .core / n)
    shards := #[("engine", ec, ds, false)]
  else
    -- a core chapter and its math-package extras (`math/chapters/05-connectives/live/…`, the
    -- §2.7 live links) share one shard, so neither overwrites the other's facts file
    for p in [Package.core, .math] do
      for n in ← listDir (c.layout.chaptersDir p) do
        -- `--only 30,31`: chapters starting with any of the prefixes (CI splits the run this way)
        if only.all fun o => (o.splitOn ",").any (n.startsWith ·) then
          let name := String.ofList (n.toList.take 2)
          match shards.findIdx? (·.1 == name) with
          | some i => shards := shards.modify i fun (s, cc, ds, a) => (s, cc, ds.push (c.layout.chaptersDir p / n), a)
          | none => shards := shards.push (name, c, #[c.layout.chaptersDir p / n], true)
  let mut ok := true
  -- outputs whose source file is gone (a renamed demo, a removed exercise): deleted, or reported
  -- with `--check` (open-08-engine-requests §1)
  for (_, cc, dirs, aux) in shards do
    unless aux do continue
    -- an output's source may sit in either package (the shard may hold both folders of a chapter)
    for ch in (dirs.map (·.fileName.getD "")).toList.eraseDups do
      for (base, ext) in [(cc.layout.generatedDir / "out" / ch, ".txt"), (cc.layout.generatedDir / "states" / ch, ".json")] do
        for r in (← filesUnder base).filter (·.endsWith ext) do
          let rel := s!"{ch}/{r}"
          -- `<key>.axioms.txt` comes from `<key>.lean`, `<key>.aicheck.txt` from its sidecar
          let base' := (rel.dropSuffix ext).toString
          let srcFiles := if base'.endsWith ".aicheck" then [base' ++ ".toml"]
            else [(base'.dropSuffix ".axioms").toString ++ ".lean"]
          let srcs := ["chapters/", "math/chapters/"].flatMap fun pre => srcFiles.map fun f => cc.layout.root / (pre ++ f)
          let src := srcs.headD (cc.layout.root / rel)
          unless ← srcs.anyM (·.pathExists) do
            let f := base / r
            if check then IO.println s!"STALE: {relOf cc f} (no {relOf cc src})"; ok := false
            else IO.FS.removeFile f; IO.println s!"removed {relOf cc f} (no {relOf cc src})"
  for (name, cc, dirs, aux) in shards do
    let mut facts := #[]
    for d in dirs do
      let (fs, leaks) ← chapterFacts cc d (aux && !check)
      facts := facts ++ fs
      for l in leaks do IO.eprintln s!"problem: {l}"
      unless leaks.isEmpty do ok := false
    let body := Json.mkObj (facts.toList.map fun (k, v) => (k, v))
    let file := c.layout.factsFile name
    if facts.isEmpty && !(← file.pathExists) then continue
    if check then
      let old ← if ← file.pathExists then pure ((← readJson file).getObjValD "facts") else pure Json.null
      if stripSeconds old != stripSeconds body then
        IO.println s!"STALE: {relativeTo? c.layout.root file |>.getD file.toString}"; ok := false
      else IO.println s!"up to date: generated/facts/{name}.json ({facts.size} facts)"
    else
      writeJson file (Json.mkObj [("_comment", "Generated by ./prove dev facts; never edited by hand (AUTHORING 9.1)."),
        ("toolchain", Lean.githash), ("mathlib", mathRev), ("build_date", date), ("facts", body)])
      IO.println s!"wrote generated/facts/{name}.json ({facts.size} facts)"
  return if ok then exitPass else exitFail

end Prove
