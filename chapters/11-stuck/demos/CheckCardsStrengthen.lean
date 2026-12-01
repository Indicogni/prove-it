-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CheckCardsStrengthen
The `#check` cards of lesson 11-05: the two distributive laws on `Nat` that multiply a product of
sums out. Read each type aloud before you use it: which side holds the sum?
-/
namespace CheckCardsStrengthen

/-- info: Nat.add_mul (n m k : Nat) : (n + m) * k = n * k + m * k -/
#guard_msgs in
#check Nat.add_mul

/-- info: Nat.mul_add (n m k : Nat) : n * (m + k) = n * m + n * k -/
#guard_msgs in
#check Nat.mul_add

end CheckCardsStrengthen
