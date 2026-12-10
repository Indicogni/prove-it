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
one of the two commands that write into the course tree (§8.1). `my-proofs export [--math] <dir>`
writes a standalone Lake project outside the course: the course's `lean-toolchain`, the
`lakefile.toml` of `my-proofs/export/` (the template's when the learner has none), every `.lean`
file of the folder as a module `MyProofs.<File>` under a generated root `MyProofs.lean`, and the
markdown files. It refuses a target inside the course (the export is private work, and the
course's folders are not gitignored) except under `.prove-out/`, and a target that already holds
files, so nothing is overwritten.
Owner: engine owner.
-/

namespace Prove
open Common System

/-- Is `p` a symbolic link (not followed)? -/
def isSymlink (p : FilePath) : IO Bool :=
  try pure ((← p.symlinkMetadata).type == .symlink) catch _ => pure false

/-- Every file under `dir`, relative to it, dot-files and symbolic links skipped (regression red
team 2: a link `my-proofs/loop -> .` exported 40 nested copies, and a link to another folder would
have exported that folder's files). -/
partial def filesUnder (dir : FilePath) (pre : String := "") : IO (Array String) := do
  let mut out := #[]
  for n in ← listDir dir do
    if n.startsWith "." then continue
    if ← isSymlink (dir / n) then continue
    if ← (dir / n).isDir then out := out ++ (← filesUnder (dir / n) s!"{pre}{n}/")
    else out := out.push s!"{pre}{n}"
  return out

/-- The absolute path made of `parts`, the components of an absolute path: `/a/b`, or `D:\a\b` on
Windows, where the components start with the drive and `D:` alone would name the drive's current
folder rather than its root (CI smoke on windows-2025: a leading `/` made `/D:`, "invalid
argument"). -/
def joinAbsolute (parts : Array String) : FilePath :=
  if System.Platform.isWindows then
    if parts.size == 1 then s!"{parts[0]!}\\" else "\\".intercalate parts.toList
  else "/" ++ "/".intercalate parts.toList

/-- `p` made absolute, with `.` and `..` resolved by text, then every symbolic link in its longest
existing prefix resolved: where a write to `p` really lands. -/
def landingPath (p : FilePath) : IO FilePath := do
  let cwd ← IO.currentDir
  let p := if p.isAbsolute then p else cwd / p
  let mut parts : Array String := #[]
  for comp in p.components do
    if comp == "" || comp == "." then continue
    if comp == ".." then parts := parts.pop else parts := parts.push comp
  -- the longest prefix that exists, resolved; the rest appended as written
  let mut k := parts.size
  while k > 0 do
    let pre := joinAbsolute (parts.extract 0 k)
    if ← pre.pathExists then
      let real ← IO.FS.realPath pre
      return (parts.extract k parts.size).foldl (fun (acc : FilePath) (s : String) => acc / s) real
    k := k - 1
  return joinAbsolute parts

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
  IO.println s!"{rel}/ is gitignored: git never commits it, so it exists only on this machine until you back it up. Check a file there with ./prove check {rel}/<File>.lean"
  IO.println s!"back it up: ./prove my-proofs export{if math then " --math" else ""} <a new folder outside the course>, then git init there and push to a new private repository (START.md, \"Where your work is saved\")"
  return exitPass

/-- The course's toolchain line (`lean-toolchain` of the course, else of the engine checkout). -/
def courseToolchain (c : Ctx) : IO String := do
  for r in [c.layout.root, c.engineRoot] do
    if ← (r / "lean-toolchain").pathExists then return Text.trim (← IO.FS.readFile (r / "lean-toolchain"))
  throw <| IO.userError "setup problem: the course has no lean-toolchain file"

/-- Can `s` be the last component of a module name (`MyProofs.<s>`)? -/
def isModuleComponent (s : String) : Bool :=
  match s.toList with
  | c :: cs => (c.isAlpha || c == '_') && cs.all fun ch => ch.isAlphanum || ch == '_' || ch == '\''
  | [] => false

#guard isModuleComponent "Refund" && isModuleComponent "my_proof2" && !isModuleComponent "2fast" && !isModuleComponent "a-b"

/-- `./prove my-proofs export [--math] <dir>`. -/
def cmdMyProofsExport (c : Ctx) (math : Bool) (target : String) : IO UInt32 := do
  let (variant, src) := if math then ("mathlib", c.layout.root / "math" / "my-proofs") else ("core", c.layout.root / "my-proofs")
  let rel := relOf c src
  unless ← src.isDir do
    throw <| IO.userError s!"usage: {rel}/ does not exist yet; run ./prove my-proofs init{if math then " --math" else ""} first"
  let dst ← absPath target
  -- the export is private work: never into the course's tracked folders, however the path is
  -- spelled (regression red team 2: `.prove-out/../chapters/x` passed the prefix test)
  let landing ← landingPath dst
  if let some r := relativeTo? (← IO.FS.realPath c.layout.root) landing then
    unless r.startsWith ".prove-out/" || r == ".prove-out" do
      throw <| IO.userError s!"usage: {target} is inside the course folder, which is a public repository's copy; export to a folder outside it (for example ../my-proofs-project)"
  -- write where the check looked
  let dst := landing
  if ← dst.isDir then
    unless (← listDir dst).isEmpty do
      throw <| IO.userError s!"usage: {target} already holds files; export into a new or empty folder (nothing was written)"
  else if ← dst.pathExists then
    throw <| IO.userError s!"usage: {target} is a file; give a folder"
  let lakefile ← do
    let own := src / "export" / "lakefile.toml"
    let tmpl := c.layout.root / "my-proofs-template" / variant / "export" / "lakefile.toml"
    if ← own.pathExists then pure own
    else if ← tmpl.pathExists then pure tmpl
    else throw <| IO.userError s!"course problem: neither {rel}/export/lakefile.toml nor {relOf c tmpl} exists"
  let files := (← filesUnder src).filter fun f => !f.startsWith "export/" && !f.startsWith ".lake/"
  let leans := files.filter (·.endsWith ".lean")
  let mut modules := #[]
  let mut skipped := #[]
  for f in leans do
    let stem := (f.dropSuffix ".lean").toString
    -- a file in a subfolder keeps its folder in the module name (`Sub/A.lean` is `MyProofs.Sub.A`)
    let parts := stem.splitOn "/"
    if parts.all isModuleComponent then modules := modules.push (f, ".".intercalate parts)
    else skipped := skipped.push f
  IO.FS.createDirAll dst
  IO.FS.writeFile (dst / "lean-toolchain") ((← courseToolchain c) ++ "\n")
  IO.FS.writeBinFile (dst / "lakefile.toml") (← IO.FS.readBinFile lakefile)
  IO.FS.writeFile (dst / ".gitignore") "/.lake/\n"
  IO.println s!"wrote {target}/.gitignore: Lake's build folder `.lake/` stays out of git"
  -- a core project has no dependency, so its manifest is known: `lake check` (41-05) needs one and
  -- builds nothing outside its sandbox to write it
  unless math || (← (dst / "lake-manifest.json").pathExists) do
    let name := ((Text.splitLines (← IO.FS.readFile lakefile)).findSome? fun l =>
      (Text.dropPrefix? (Text.trim l) "name = \"").map fun r => ((r.splitOn "\"").headD "")).getD "my_proofs"
    IO.FS.writeFile (dst / "lake-manifest.json")
      s!"\{\"version\": \"1.1.0\",\n \"packagesDir\": \".lake/packages\",\n \"packages\": [],\n \"name\": \"{name}\",\n \"lakeDir\": \".lake\"}\n"
  for (f, _) in modules do
    let out := dst / "MyProofs" / f
    if let some d := out.parent then IO.FS.createDirAll d
    IO.FS.writeBinFile out (← IO.FS.readBinFile (src / f))
  for f in files.filter (·.endsWith ".md") do
    let out := dst / f
    if let some d := out.parent then IO.FS.createDirAll d
    IO.FS.writeBinFile out (← IO.FS.readBinFile (src / f))
  let root := "-- The root module, written by `./prove my-proofs export`: it imports every file.\n" ++
    String.join (modules.toList.map fun (_, m) => s!"import MyProofs.{m}\n")
  IO.FS.writeFile (dst / "MyProofs.lean") root
  -- `lake build` writes `.lake/` (gigabytes with Mathlib): a `git add .` after it must not commit it
  IO.FS.writeFile (dst / ".gitignore") "/.lake/\n"
  IO.println s!"exported {modules.size} Lean file{if modules.size == 1 then "" else "s"} from {rel}/ to {target}: {", ".intercalate (modules.toList.map fun (_, m) => s!"MyProofs.{m}")}"
  unless skipped.isEmpty do
    IO.println s!"not exported (a module name cannot be built from the file name; rename them with letters, digits and `_`): {", ".intercalate skipped.toList}"
  IO.println s!"toolchain: {← courseToolchain c} (the course pin); lakefile: {relOf c lakefile}"
  IO.println s!"next: cd {target} && {if math then "lake exe cache get && " else ""}lake build; then ./prove doctor --project {target}"
  unless math do
    IO.println s!"trust: `lake check` in {target} replays the whole project through the kernel in a sandbox (lesson 41-05; `./prove doctor` says whether this machine has one)"
  IO.println "keep it private: create a private repository from it, never a public fork"
  return exitPass

/-- `./prove my-proofs init [--math] | export [--math] <dir>`: own-work project. -/
def cmdMyProofs (c : Ctx) (args : List String) : IO UInt32 := do
  match args.filter (· != "--math") with
  | ["init"] => cmdMyProofsInit c (args.contains "--math")
  | ["export", dir] => cmdMyProofsExport c (args.contains "--math") dir
  | _ => throw <| IO.userError "usage: ./prove my-proofs init [--math] | export [--math] <dir>"

end Prove
