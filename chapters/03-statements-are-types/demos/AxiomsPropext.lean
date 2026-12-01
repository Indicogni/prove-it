-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @version-scoped
/-!
# AxiomsPropext
Lesson 03-03, figure I37, second of four theorems. A fact about strings, proved by `decide`.
What does the proof rest on? Which axioms a library proof uses can change between Lean releases,
so the course reads them from the pinned toolchain.
-/
namespace AxiomsPropext

theorem join_strings : "ab" ++ "c" = "abc" := by
  decide

/-- info: 'AxiomsPropext.join_strings' depends on axioms: [propext] -/
#guard_msgs in
#print axioms join_strings

end AxiomsPropext
