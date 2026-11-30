-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Grade.Ctx
/-!
# Grade.Forbid
Check 10 (AUTHORING §8.5): every `forbid_constants` name is absent from the environment built
from the item's imports (`env.contains c = false`), both under the challenge's imports (else a
course problem) and under the learner file's imports; a learner declaration may not take a
forbidden name. Then every learner-part declaration (types and values, proofs included) is
walked: a forbidden name it uses fails at that declaration, so a helper that uses one fails
too. The walk never enters library constants (ruling 45). Owner: GRADE builder.
-/

namespace Grade
open Lean Common

def checkForbidden : Check := fun c => do
  let forbidden := c.req.forbidConstants.map (·.toName)
  let mut fs := #[]
  for n in forbidden do
    if c.challenge.contains n && !c.inChallenge n then
      fs := fs.push (Finding.mk' .forbiddenConstants .fail
        s!"course problem: the forbidden constant `{n}` is present under this item's imports; the item must be redesigned (AUTHORING §7.8)")
    if c.inGraded n then
      fs := fs.push (Finding.mk' .forbiddenConstants .fail
        s!"your file declares `{n}`, a name this exercise forbids; give your own version another name"
        (decl := n.toString) (line := lineOf c.gradedOut n))
    else if c.graded.contains n then
      fs := fs.push (Finding.mk' .forbiddenConstants .fail
        s!"`{n}` is available through your file's imports, but this exercise forbids it; remove the import you added")
  let learner := c.gradedConstants.filter fun ci => c.partOf? ci.name != some .appended
  let mut seen : Std.HashSet (Name × Name) := {}
  for ci in learner do
    let u := userDecl ci.name
    for f in ci.getUsedConstantsAsSet.toList do
      if forbidden.contains f && f != ci.name && !seen.contains (u, f) then
        seen := seen.insert (u, f)
        fs := fs.push (Finding.mk' .forbiddenConstants .fail
          s!"`{u}` uses `{f}`, which this exercise forbids; the point is to prove that fact yourself"
          (decl := u.toString) (line := lineOf c.gradedOut u) (lesson := c.lessonOf? u))
  if fs.isEmpty then
    fs := #[Finding.mk' .forbiddenConstants .pass s!"no forbidden constant used ({forbidden.size} forbidden)"]
  return fs

end Grade
