-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StaleName
A proof an assistant suggested for a one-line fact about lists. The library name it uses appears
in many Lean files written before this course's pinned version. What does the pinned Lean say?
-/
namespace StaleName

/-- A board with at least one score has a positive length. -/
theorem board_length_pos (xs : List Nat) (h : xs ≠ []) : 0 < xs.length :=
  List.length_pos.mpr h

end StaleName
