-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
/-!
# Prove.Ctx
The context of one `prove` invocation: global flags (AUTHORING §8.1: `--root <dir>`,
`--no-color`, `NO_COLOR`, non-TTY), the course layout, the engine's own location (the worker
binary sits next to the `prove` binary), and a per-process counter for unique workspaces.
Owner: CLI builder.
-/

namespace Prove
open Common System

structure Ctx where
  /-- The course being checked (the repository, or a fixture course given with `--root`). -/
  layout : Layout
  /-- The engine's package root (the folder of the engine's `lakefile.toml`). -/
  engineRoot : FilePath
  /-- `.lake/build/bin` of the engine: `prove` and `prove-worker` live here. -/
  binDir : FilePath
  color : Bool
  /-- Remaining arguments after global flags were removed. -/
  args : List String
  counter : IO.Ref Nat

def Ctx.workerExe (c : Ctx) : FilePath :=
  c.binDir / (if System.Platform.isWindows then "prove-worker.exe" else "prove-worker")

/-- Remove global flags; return `(root?, noColor, rest)`. -/
def splitGlobalFlags : List String → Option String × Bool × List String
  | [] => (none, false, [])
  | "--root" :: dir :: rest => let (_, nc, r) := splitGlobalFlags rest; (some dir, nc, r)
  | "--no-color" :: rest => let (root, _, r) := splitGlobalFlags rest; (root, true, r)
  | x :: rest => let (root, nc, r) := splitGlobalFlags rest; (root, nc, x :: r)

#guard splitGlobalFlags ["check", "--root", "t/c", "05-01-ex1", "--no-color"] ==
  (some "t/c", true, ["check", "05-01-ex1"])

/-- The course root given with `--root`, set by `Ctx.make`: relative file arguments resolve against
it when the current folder is outside it (Phase 5: `--root <dir> axioms <rel>` read the
original tree). -/
initialize rootFlagRef : IO.Ref (Option FilePath) ← IO.mkRef none

/-- Build the context from the raw command line. -/
def Ctx.make (argv : List String) : IO Ctx := do
  let (root?, noColor, rest) := splitGlobalFlags argv
  let app ← IO.appPath
  let binDir := (app.parent).getD "."
  let cwd ← IO.currentDir
  -- the engine root: walk up from the binary (…/.lake/build/bin/prove), else from the cwd
  let engineRoot ← match ← findCourseRoot binDir with
    | some r => pure r
    | none => pure ((← findCourseRoot cwd).getD cwd)
  let root : FilePath ← match root? with
    | some r => pure (if FilePath.isAbsolute r then (r : FilePath) else cwd / r)
    | none => pure ((← findCourseRoot cwd).getD engineRoot)
  -- `.`, `..` and symbolic links resolved, so paths under it map to item IDs (red-team round 1)
  let root ← if ← root.pathExists then IO.FS.realPath root else pure root
  let envNoColor := (← IO.getEnv "NO_COLOR").isSome
  let tty ← (← IO.getStdout).isTty
  if root?.isSome then rootFlagRef.set (some root.normalize)
  return { layout := { root := root.normalize }, engineRoot, binDir,
           color := !noColor && !envNoColor && tty, args := rest, counter := ← IO.mkRef 0 }

/-- A command-line path, absolute (relative paths are from the current folder), with `.`, `..`
and symbolic links in its folders resolved when it exists, so `./A.lean` and `../gate/A.lean` map
to the same item as the plain path. A file that is itself a symbolic link keeps its own name and
folder: the item is the folder the link sits in, not the folder it points to (red-team round 3: a
learner's file kept outside the course and linked in was graded as a plain file). -/
def absPath (s : String) : IO FilePath := do
  let cwd ← IO.currentDir
  let base ← match ← rootFlagRef.get with
    | some r => pure (if (cwd.normalize.toString ++ "/").startsWith (r.normalize.toString ++ "/") then cwd else r)
    | none => pure cwd
  let p : FilePath := if FilePath.isAbsolute s then s else base / s
  unless ← p.pathExists do return p
  let isLink ← try pure ((← p.symlinkMetadata).type == .symlink) catch _ => pure false
  match isLink, p.parent, p.fileName with
  | true, some dir, some name => return (← IO.FS.realPath dir) / name
  | _, _, _ => IO.FS.realPath p

end Prove
