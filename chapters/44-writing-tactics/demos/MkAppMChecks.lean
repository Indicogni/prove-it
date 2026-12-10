-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# MkAppMChecks
`And.intro` takes a proof of each side. This program hands it the number zero as the first
"proof". Does `mkAppM` build the term anyway and leave the problem for later, or does it stop
here? Which line does Lean underline?
-/
namespace MkAppMChecks
open Lean Meta Elab Tactic

#eval show MetaM Unit from do
  let pair ← mkAppM ``And.intro #[mkConst ``Nat.zero, mkConst ``True.intro]
  logInfo m!"{pair}"

end MkAppMChecks
