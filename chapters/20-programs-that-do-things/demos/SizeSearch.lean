-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SizeSearch
The bucket-size goal of lesson 20-03 after `unfold bumpBucket`: the size of `hist.modify i (· + 1)`
is the size of `hist`. What does `exact?` print when it finds a library lemma for it?
-/
namespace SizeSearch

/--
info: Try this:
  [apply] exact Array.size_modify
-/
#guard_msgs in
example (hist : Array Nat) (i : Nat) : (hist.modify i (· + 1)).size = hist.size := by
  exact?

end SizeSearch
