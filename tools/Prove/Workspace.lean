-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
/-!
# Prove.Workspace
Scratch workspaces (AUTHORING §8.3 step 4): `.prove-out/ws/<ID>-<pid>-<n>-<nanos>/`, one per
check, so parallel checks (CI shards, `check <dir>`, several terminals) never share a folder.
Fixed role module names inside: `Challenge.lean` (course-controlled text only) and
`Graded.lean` (the learner file, then the appended fragments after its closing `end`).
Owner: CLI builder.
-/

namespace Prove
open Common System

def challengeModule : String := "Challenge"
def gradedModule : String := "Graded"

structure Workspace where
  dir : FilePath
  deriving Repr, Inhabited

namespace Workspace

def challengeLean (w : Workspace) : FilePath := w.dir / s!"{challengeModule}.lean"
def gradedLean (w : Workspace) : FilePath := w.dir / s!"{gradedModule}.lean"
def challengeOlean (w : Workspace) : FilePath := w.dir / s!"{challengeModule}.olean"
def gradedOlean (w : Workspace) : FilePath := w.dir / s!"{gradedModule}.olean"
def challengeJson (w : Workspace) : FilePath := w.dir / "challenge.worker.json"
def gradedJson (w : Workspace) : FilePath := w.dir / "graded.worker.json"
def requestJson (w : Workspace) : FilePath := w.dir / "grade.request.json"
def reportJson (w : Workspace) : FilePath := w.dir / "grade.report.json"

/-- Create a fresh, empty workspace for item `id`. -/
def create (c : Ctx) (id : String) : IO Workspace := do
  let n ← c.counter.modifyGet fun n => (n, n + 1)
  let pid ← IO.Process.getPID
  let name := wsFolderName id pid n (← IO.monoNanosNow)
  let dir := c.layout.wsRoot / name
  IO.FS.createDirAll dir
  return { dir }

/-- Remove a workspace (kept with `--keep` for debugging). -/
def remove (w : Workspace) : IO Unit := do
  if ← w.dir.isDir then IO.FS.removeDirAll w.dir

end Workspace

/-- `Graded.lean`: the learner text, then each fragment after a blank line. Returns the text and
the learner part's last line (the worker's `--learner-end`). -/
def gradedText (learner : String) (fragments : Array String) : String × Nat :=
  let base := Text.normalizeNewlines learner
  let base := if base.endsWith "\n" then base else base ++ "\n"
  let learnerEnd := (Text.splitLines base).size - 1
  (fragments.foldl (fun acc f => acc ++ "\n" ++ Text.normalizeNewlines f) base, learnerEnd)

#guard (gradedText "a\nb\n" #["-- @fragment\nx"]).2 == 2
#guard (gradedText "a\nb" #[]).1 == "a\nb\n"

end Prove
