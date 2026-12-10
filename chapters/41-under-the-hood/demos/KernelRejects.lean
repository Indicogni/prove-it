-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Lean
/-!
# KernelRejects
Lesson 41-05's error, read only. The same code as `SkipKernelBuilds.lean` hands the kernel a
"proof" of `False` that is really a proof of `True`, this time with the kernel check left on.
Who answers: the elaborator, a tactic, or the kernel? Read the first word of the message.
Then: the kernel refused `unchecked`, so what does a theorem that uses it depend on?
-/
namespace KernelRejects

open Lean Elab Command in
run_cmd liftCoreM do
  addDecl (Declaration.thmDecl
    { name := `KernelRejects.unchecked, levelParams := [],
      type := mkConst ``False, value := mkConst ``True.intro })

/-- A false statement, built on the refused declaration. -/
theorem one_eq_two : (1 : Nat) = 2 := unchecked.elim

/-- info: 'KernelRejects.one_eq_two' depends on axioms: [unchecked] -/
#guard_msgs in
#print axioms one_eq_two

end KernelRejects
