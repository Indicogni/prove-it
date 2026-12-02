-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @version-scoped
/-!
# PrefixSearch
Lesson 24-03: the prefix cancellation, asked of the library. Two prefixes of the same length, one
list: does the library already know that the prefixes and the suffixes are equal, and under what
name?
-/
namespace PrefixSearch

/--
info: Try this:
  [apply] exact List.append_inj h hl
-/
#guard_msgs in
example {α : Type} (xs ys xs' ys' : List α) (h : xs ++ ys = xs' ++ ys')
    (hl : xs.length = xs'.length) : xs = xs' ∧ ys = ys' := by
  exact?

end PrefixSearch
