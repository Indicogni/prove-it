-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ToNatCards
Lesson 23-01: the library facts that connect `UInt64` arithmetic to `Nat` arithmetic through
`.toNat`. Read each statement: which one has a `% 2 ^ 64` in it, which one needs a hypothesis,
and why?
-/
namespace ToNatCards

/-- info: UInt64.toNat_add (a b : UInt64) : (a + b).toNat = (a.toNat + b.toNat) % 2 ^ 64 -/
#guard_msgs in
#check UInt64.toNat_add

/-- info: UInt64.toNat_sub_of_le (a b : UInt64) : b ≤ a → (a - b).toNat = a.toNat - b.toNat -/
#guard_msgs in
#check UInt64.toNat_sub_of_le

/-- info: UInt64.le_iff_toNat_le {a b : UInt64} : a ≤ b ↔ a.toNat ≤ b.toNat -/
#guard_msgs in
#check UInt64.le_iff_toNat_le

/-- info: UInt64.toNat_lt (n : UInt64) : n.toNat < 2 ^ 64 -/
#guard_msgs in
#check UInt64.toNat_lt

/-- info: UInt64.toNat_div (a b : UInt64) : (a / b).toNat = a.toNat / b.toNat -/
#guard_msgs in
#check UInt64.toNat_div

end ToNatCards
