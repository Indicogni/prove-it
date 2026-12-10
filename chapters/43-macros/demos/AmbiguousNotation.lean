-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AmbiguousNotation
Lesson 43-02: two declarations give the same operator `+++` two meanings, addition and
multiplication. What `#eval 2 +++ 3` reports. Output pinned with `#guard_msgs`.
-/
namespace AmbiguousNotation

infixl:65 " +++ " => Nat.add
infixl:65 " +++ " => Nat.mul

/--
error: Ambiguous term
  2 +++ 3
Possible interpretations:
  2 +++ 3 : Nat
  ⏎
  2 +++ 3 : Nat
-/
#guard_msgs in
#eval 2 +++ 3

end AmbiguousNotation
