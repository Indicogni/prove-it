-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ToNatEdges
`String.toNat?` decides which input lines count as numbers. It returns `some n` when it reads the
text as the number `n`, and `none` otherwise. What does it make of a space, a minus sign, leading
zeros, an underscore, a carriage return or an empty line?
-/
namespace ToNatEdges

/-- info: some 42 -/
#guard_msgs in
#eval "42".toNat?

/-- info: none -/
#guard_msgs in
#eval " 42".toNat?

/-- info: none -/
#guard_msgs in
#eval "42 ".toNat?

/-- info: none -/
#guard_msgs in
#eval "-3".toNat?

/-- info: some 7 -/
#guard_msgs in
#eval "007".toNat?

/-- info: some 42 -/
#guard_msgs in
#eval "4_2".toNat?

/-- info: none -/
#guard_msgs in
#eval "42\r".toNat?

/-- info: none -/
#guard_msgs in
#eval "".toNat?

/-- info: some 99999999999999999999 -/
#guard_msgs in
#eval "99999999999999999999".toNat?

end ToNatEdges
