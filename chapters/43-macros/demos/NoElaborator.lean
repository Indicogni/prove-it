-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NoElaborator
Lesson 43-03: a term form `shout! t` declared with `syntax` and given no rule at all, then used.
Output pinned with `#guard_msgs`.
-/
namespace NoElaborator

syntax "shout! " term : term

/--
error: elaboration function for `NoElaborator.termShout!_` has not been implemented
  shout! 3
-/
#guard_msgs in
#check shout! 3

end NoElaborator
