-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic.Linter.Lint

/-!
# ListLinters
Lesson 46-02: which declaration linters does `#lint` know on this course's Mathlib, and which of
them run by default?
-/
namespace ListLinters

/--
info: Available linters (linters marked with (*) are in the default lint set):
checkType (*)
defsWithUnderscore (*)
deprecatedNoSince (*)
docBlame (*)
docBlameThm
explicitVarsOfIff
impossibleInstance (*)
nonClassInstance (*)
simpComm (*)
simpNF (*)
structureInType (*)
subsetDotNotationLinter (*)
synTaut (*)
tacticAlt (*)
tacticDocs (*)
unusedArguments (*)
unusedHavesSuffices (*)
-/
#guard_msgs (whitespace := lax) in
#list_linters

end ListLinters
