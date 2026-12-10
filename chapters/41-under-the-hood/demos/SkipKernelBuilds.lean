-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Lean
/-!
# SkipKernelBuilds
Lesson 41-05's built-but card. Read, never copy: with `import Lean`, a file can run code while Lean
reads it. The `run_cmd` block adds a theorem of `False` with the kernel check switched off for it,
and `one_eq_two` then uses it. Does the file build? What does the axiom list of a theorem that
says 1 = 2 contain? Which rung of the trust ladder sees the problem?
-/
namespace SkipKernelBuilds

open Lean Elab Command in
set_option debug.skipKernelTC true in
run_cmd liftCoreM do
  addDecl (Declaration.thmDecl
    { name := `SkipKernelBuilds.unchecked, levelParams := [],
      type := mkConst ``False, value := mkConst ``True.intro })

/-- A false statement. -/
theorem one_eq_two : (1 : Nat) = 2 := unchecked.elim

/-- info: 'SkipKernelBuilds.one_eq_two' does not depend on any axioms -/
#guard_msgs in
#print axioms one_eq_two

end SkipKernelBuilds
