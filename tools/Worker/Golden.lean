-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean.Data.Json
import Common
/-!
# Worker.Golden
Extractor golden tests (AUTHORING §8.4): for each `<Name>.lean` in `tools/selftest/golden/` that
has a `<Name>.golden.json`, run `prove-worker` on it and compare the stable part of its output
(`project`: everything except the paths, timings, toolchain and heartbeat fields), rendered one
short value per line (`render`). The extractor uses internal Lean APIs, so these fail loudly on a
toolchain bump. `checkDir` is what `./prove dev selftest` calls; `main` backs
`tools/selftest/golden/run.lean`. Owner: WORKER builder.
-/

namespace Worker.Golden
open Lean Common

/-- The part of a worker output that a golden file pins. -/
def project (w : WorkerOutput) : Json :=
  Json.mkObj [("headerOk", toJson w.headerOk), ("imports", toJson w.imports),
    ("messages", toJson w.messages), ("decls", toJson w.decls), ("tactics", toJson w.tactics),
    ("syntaxNodes", toJson w.syntaxNodes), ("constants", toJson w.constants),
    ("steps", toJson w.steps), ("evals", toJson w.evals), ("incomplete", toJson w.incomplete)]

/-- JSON for line diffs: the document, its arrays and their records are expanded one entry per
line when they do not fit in 100 columns; anything deeper (a goal, a shape) stays on one line. -/
partial def render (j : Json) (depth : Nat := 0) : String :=
  let c := j.compress
  let pad := String.ofList (List.replicate (2 * depth) ' ')
  if depth ≥ 3 || c.length + 2 * depth ≤ 100 then c else
  match j with
  | .arr xs =>
    "[\n" ++ ",\n".intercalate (xs.toList.map fun x => pad ++ "  " ++ render x (depth + 1)) ++
      "\n" ++ pad ++ "]"
  | .obj kvs =>
    let items := kvs.toArray.toList.map fun (k, v) =>
      pad ++ "  " ++ (Json.str k).compress ++ ": " ++ render v (depth + 1)
    "{\n" ++ ",\n".intercalate items ++ "\n" ++ pad ++ "}"
  | _ => c

/-- The first differing line of two texts, if any. -/
def firstDiff (expected actual : String) : Option String := Id.run do
  let e := (expected.splitOn "\n").toArray
  let a := (actual.splitOn "\n").toArray
  for i in [0:max e.size a.size] do
    if e[i]? != a[i]? then
      return some s!"line {i + 1}:\n  expected: {e[i]?.getD "<end>"}\n  actual:   {a[i]?.getD "<end>"}"
  return none

/-- Run the worker on one case; `none` when it matches (or was rewritten with `update`). -/
def checkCase (worker : System.FilePath) (lean : System.FilePath) (update : Bool) :
    IO (Option String) := do
  let stem := lean.fileStem.getD "Case"
  let dir := lean.parent.getD "."
  let golden := dir / s!"{stem}.golden.json"
  let out := dir / s!".{stem}.worker.json"
  let r ← IO.Process.output { cmd := worker.toString, args := #[lean.toString, "--out", out.toString],
                               env := #[("LEAN_BACKTRACE", some "0")] }
  if r.exitCode != 0 then return some s!"{stem}: prove-worker exited {r.exitCode}: {r.stderr}"
  let w ← liftExceptStr stem (← WorkerOutput.load out)
  IO.FS.removeFile out
  let text := render (project w) ++ "\n"
  if update then IO.FS.writeFile golden text; return none
  unless ← golden.pathExists do return some s!"{stem}: no {golden.fileName.getD ""} (run with --update)"
  return (firstDiff (← IO.FS.readFile golden) text).map (s!"{stem}: " ++ ·)

/-- Every case of a golden folder: the `.lean` files that have a `.golden.json`, or all `.lean`
files except `run.lean` with `update`. Returns one failure text per failing case. -/
def checkDir (worker dir : System.FilePath) (update : Bool := false) : IO (Array String) := do
  let mut fails := #[]
  let entries ← dir.readDir
  let cases := entries.filter fun e => e.fileName.endsWith ".lean" && e.fileName != "run.lean"
  for e in cases.qsort (·.fileName < ·.fileName) do
    let stem := (e.path.fileStem).getD ""
    if !update && !(← (dir / s!"{stem}.golden.json").pathExists) then continue
    if let some f ← checkCase worker e.path update then fails := fails.push f
  return fails

/-- `run.lean [--update] [--worker <exe>] [--dir <folder>]`, from the repository root. -/
def main (args : List String) : IO UInt32 := do
  let rec parse (xs : List String) (w d : String) (u : Bool) : String × String × Bool :=
    match xs with
    | "--update" :: r => parse r w d true
    | "--worker" :: v :: r => parse r v d u
    | "--dir" :: v :: r => parse r w v u
    | _ => (w, d, u)
  let (worker, dir, update) := parse args ".lake/build/bin/prove-worker" "tools/selftest/golden" false
  let fails ← checkDir worker dir update
  for f in fails do IO.eprintln f
  IO.println s!"golden: {if update then "updated" else if fails.isEmpty then "all cases match" else s!"{fails.size} failing"}"
  return if fails.isEmpty then 0 else 1

end Worker.Golden
