-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Course
import Prove.Check
/-!
# Prove.Cmd.MyProofs
The own-work thread (AUTHORING §5.4, §8.2). `my-proofs init` copies `my-proofs-template/core/` to
the gitignored `my-proofs/` (or, with `--math`, `my-proofs-template/mathlib/` to
`math/my-proofs/`); it never overwrites: a file that is already there is kept and named. This is
one of the two commands that write into the course tree (§8.1). `my-proofs export` (a standalone
Lake project pinned to the course toolchain) lands before 09-06.
Owner: engine owner.
-/

namespace Prove
open Common System

/-- Every file under `dir`, relative to it, dot-files skipped. -/
partial def filesUnder (dir : FilePath) (pre : String := "") : IO (Array String) := do
  let mut out := #[]
  for n in ← listDir dir do
    if n.startsWith "." then continue
    if ← (dir / n).isDir then out := out ++ (← filesUnder (dir / n) s!"{pre}{n}/")
    else out := out.push s!"{pre}{n}"
  return out

/-- `./prove my-proofs init [--math]`. -/
def cmdMyProofsInit (c : Ctx) (math : Bool) : IO UInt32 := do
  let (variant, target) := if math then ("mathlib", c.layout.root / "math" / "my-proofs")
    else ("core", c.layout.root / "my-proofs")
  let tmpl := c.layout.root / "my-proofs-template" / variant
  unless ← tmpl.isDir do
    throw <| IO.userError s!"course problem: {relOf c tmpl} is missing, so there is nothing to copy"
  let files ← filesUnder tmpl
  let mut copied := #[]
  let mut kept := #[]
  for f in files do
    let dst := target / f
    if ← dst.pathExists then kept := kept.push f; continue
    if let some d := dst.parent then IO.FS.createDirAll d
    IO.FS.writeBinFile dst (← IO.FS.readBinFile (tmpl / f))
    copied := copied.push f
  let rel := relOf c target
  if copied.isEmpty then
    IO.println s!"{rel}/ already holds every template file; nothing was copied (your files are unchanged)"
  else
    IO.println s!"copied {copied.size} file{if copied.size == 1 then "" else "s"} from {relOf c tmpl}/ to {rel}/: {", ".intercalate copied.toList}"
    unless kept.isEmpty do
      IO.println s!"kept your own {", ".intercalate kept.toList} (not overwritten)"
  IO.println s!"{rel}/ is gitignored: it stays on your machine. Check a file there with ./prove check {rel}/<File>.lean"
  return exitPass

/-- `./prove my-proofs init [--math] | export [--math] <dir>`: own-work project. -/
def cmdMyProofs (c : Ctx) (args : List String) : IO UInt32 := do
  match args.filter (· != "--math") with
  | ["init"] => cmdMyProofsInit c (args.contains "--math")
  | "export" :: _ => notImplementedIO "Prove.cmdMyProofs export (lands before 09-06)"
  | _ => throw <| IO.userError "usage: ./prove my-proofs init [--math] | export [--math] <dir>"

end Prove
