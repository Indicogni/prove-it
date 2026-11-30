-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# RenamedName
Lesson 00-05: a library name that was renamed inside Lean 4. Code written before the rename
still uses the old name. Does Lean accept it, and what does it say? Read-only.
-/
namespace RenamedName

example (m n : Nat) (h : m ≤ n) : m < n + 1 := Nat.lt_succ.mpr h

end RenamedName
