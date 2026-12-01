-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TheoremNames
Lesson 01-06: theorems have names in namespaces too. Two facts about natural numbers live in the
namespace `Nat`: `n + m = m + n`, and the same for the greatest common divisor. The integers have
their own `n + m = m + n` in the namespace `Int`. After `open Nat`, which of the two `Nat` facts
can you write without the prefix?
-/
namespace TheoremNames

/-- info: Nat.add_comm (n m : Nat) : n + m = m + n -/
#guard_msgs in
#check Nat.add_comm

/-- info: Int.add_comm (a b : Int) : a + b = b + a -/
#guard_msgs in
#check Int.add_comm

/-- info: Nat.gcd_comm (m n : Nat) : m.gcd n = n.gcd m -/
#guard_msgs in
#check Nat.gcd_comm

/-- error: Unknown identifier `add_comm` -/
#guard_msgs in
open Nat in
#check add_comm

/-- info: Nat.gcd_comm (m n : Nat) : m.gcd n = n.gcd m -/
#guard_msgs in
open Nat in
#check gcd_comm

end TheoremNames
