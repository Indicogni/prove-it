-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @version-scoped
/-!
# AxiomsFromDefinitions
Lesson 03-03. `join_strings` in `demos/AxiomsPropext.lean` is proved by `decide`, and its axiom
list holds `propext`. Where does it come from? Here the same claim is proved by `rfl`, and the
definition of `++` on strings is asked the same question. Which library definition or proof uses
which axiom can change between Lean releases, so these lines are read from the pinned toolchain.
-/
namespace AxiomsFromDefinitions

theorem join_by_rfl : "ab" ++ "c" = "abc" := rfl

/-- info: 'AxiomsFromDefinitions.join_by_rfl' depends on axioms: [propext] -/
#guard_msgs in
#print axioms join_by_rfl

/-- info: 'String.append' depends on axioms: [propext] -/
#guard_msgs in
#print axioms String.append

/-- info: 'instDecidableEqString' does not depend on any axioms -/
#guard_msgs in
#print axioms instDecidableEqString

end AxiomsFromDefinitions
