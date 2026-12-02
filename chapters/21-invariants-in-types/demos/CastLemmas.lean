-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CastLemmas
Lesson 21-03, how the cast tactics work. The cast from `Nat` to `Int` keeps sums, products and
comparisons, and two numbers with equal casts are equal. Each of those facts is a lemma in the
library. Read their statements: which side has the cast on the outside, and which has it on the
variables?
-/
namespace CastLemmas

/-- info: Int.natCast_add (n m : Nat) : ↑(n + m) = ↑n + ↑m -/
#guard_msgs in
#check Int.natCast_add

/-- info: Int.natCast_mul (n m : Nat) : ↑(n * m) = ↑n * ↑m -/
#guard_msgs in
#check Int.natCast_mul

/-- info: Int.ofNat_le {m n : Nat} : ↑m ≤ ↑n ↔ m ≤ n -/
#guard_msgs in
#check Int.ofNat_le

/-- info: Int.ofNat_inj {m n : Nat} : ↑m = ↑n ↔ m = n -/
#guard_msgs in
#check Int.ofNat_inj

end CastLemmas
