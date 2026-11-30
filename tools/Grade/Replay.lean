-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Grade.Ctx
import Grade.Env
/-!
# Grade.Replay
Check 6 (AUTHORING §8.5): every constant the graded module declares is re-checked by the kernel
on top of its imports (`Kernel.Environment.replay`), read from the `.olean` with
`loadExts := false`, so `debug.skipKernelTC` or a meta-level `addDecl` cannot smuggle in an
unchecked proof [V by R5]. A failure is attributed to the constant the kernel rejected; that
constant and everything that uses it are then set aside and the replay repeated, so every
rejected declaration is named, and no other exercise in the file is blamed.
(`replay` skips `unsafe` and `partial` constants; a safe constant that uses one fails as an
unknown constant, which is the right verdict for graded work.) Owner: GRADE builder.
-/

namespace Grade
open Lean Common

/-- The constant a replay error names: `while replaying declaration 'X'` or the constructor or
recursor check (`Invalid constructor X`, `No such recursor X`, …). -/
def rejectedName? (msg : String) (consts : Std.HashMap Name ConstantInfo) : Option Name :=
  let after (marker : String) : Option String :=
    match msg.splitOn marker with
    | _ :: rest :: _ => some rest
    | _ => none
  let candidate : Option String :=
    (after "while replaying declaration '").map (fun s => (s.splitOn "':").headD "") <|>
    (["Invalid constructor ", "No such constructor ", "Invalid recursor ", "No such recursor "].findSome?
      fun m => (after m).map fun s => (s.splitOn "\n").headD "")
  candidate.bind fun s => (consts.keys.find? (·.toString == s))

/-- Remove `bad` and every constant that uses it (types, values, inductive families). -/
partial def dropUsers (consts : Std.HashMap Name ConstantInfo) (bad : Name) :
    Std.HashMap Name ConstantInfo := Id.run do
  let mut gone : NameSet := NameSet.empty.insert bad
  let mut changed := true
  while changed do
    changed := false
    for (n, ci) in consts do
      if gone.contains n then continue
      let fam := match ci with
        | .inductInfo i => i.all ++ i.ctors
        | .ctorInfo k => [k.induct]
        | .recInfo r => r.all
        | _ => []
      if ci.getUsedConstantsAsSet.toList.any gone.contains || fam.any gone.contains then
        gone := gone.insert n
        changed := true
  return consts.filter fun n _ => !gone.contains n

def checkReplay : Check := fun c => do
  let some mdata := c.graded.header.moduleData[c.gradedIdx.toNat]?
    | return #[Finding.mk' .kernelReplay .fail "the graded module has no data"]
  let env0 ← importModules mdata.imports {} (loadExts := false)
  let mut consts : Std.HashMap Name ConstantInfo := {}
  for ci in mdata.constants do
    consts := consts.insert ci.name ci
  let mut fs := #[]
  for _ in [0:mdata.constants.size + 1] do
    try
      discard <| env0.toKernelEnv.replay consts
      break
    catch e =>
      let msg := toString e
      let first := oneLine ("\n".intercalate ((msg.splitOn "\n").filter (!·.startsWith "while replaying")))
      let some bad := rejectedName? msg consts
        | fs := fs.push (Finding.mk' .kernelReplay .fail s!"the kernel's re-check of your file failed: {first}"); break
      let u := userDecl bad
      fs := fs.push <| Finding.mk' .kernelReplay .fail
        s!"the kernel rejected `{u}` when re-checking it ({first}). Its proof was never checked by the kernel, for example because of `debug.skipKernelTC` or a declaration added by a command; write an ordinary proof instead"
        (decl := u.toString) (line := lineOf c.gradedOut bad) (lesson := c.lessonOf? u)
      consts := dropUsers consts bad
  if fs.isEmpty then
    return #[Finding.mk' .kernelReplay .pass s!"every declaration re-checked by the kernel ({mdata.constants.size} constants)"]
  return fs

end Grade
