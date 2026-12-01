-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ExistsTriesTrivial
`exists w` places the witness `w`. Does it stop there? In the first theorem no line follows it.
In the second, the witness is `n + 1` for a variable `n`, and one more line follows. How many
goals are left after each `exists`?
-/
namespace ExistsTriesTrivial

theorem above_three : ∃ n : Nat, 3 < n := by
  exists 4 -- @at s1 -- @choice

theorem above_any (n : Nat) : ∃ m : Nat, m > n := by
  exists n + 1 -- @at s2 -- @choice
  exact Nat.lt_add_one n -- @at s3 -- @safe

end ExistsTriesTrivial
