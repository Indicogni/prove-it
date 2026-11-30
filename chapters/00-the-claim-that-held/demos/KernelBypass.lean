-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Lean
/-!
# KernelBypass
Lesson 00-04, `:::deeper` only: a file that runs code of its own while Lean reads it, which
needs `import Lean`. The `run_cmd` block adds a declaration with the small checker switched off
for it, and a theorem that 1 = 2 then uses it. Do you see an error or a warning? What does the
axiom list say? Read-only, and never a pattern to copy.
-/
namespace KernelBypass

open Lean Elab Command in
set_option debug.skipKernelTC true in
run_cmd liftCoreM do
  addDecl (Declaration.thmDecl
    { name := `KernelBypass.unchecked, levelParams := [],
      type := mkConst ``False, value := mkConst ``True.intro })

/-- A false statement: 1 = 2. -/
theorem one_eq_two : (1 : Nat) = 2 := unchecked.elim

/-- info: 'KernelBypass.one_eq_two' does not depend on any axioms -/
#guard_msgs in
#print axioms one_eq_two

end KernelBypass
