-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RoundRobin
Lesson 21-01. A load balancer sends request number `n` to backend number `n % backends.size`, so
the requests go round the pool in turn. `pickStuck` checks that the pool is not empty and names
the check `h`. Lean still refuses the index. Read the goal it prints: which hypothesis does it
hold, and which fact is missing? `pick` supplies that fact by hand with `'`.
-/
namespace RoundRobin

/--
error: failed to prove index is valid, possible solutions:
  - Use `have`-expressions to prove the index is valid
  - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
  - Use `a[i]?` notation instead, result is an `Option` type
  - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
backends : Array String
n : Nat
h : 0 < backends.size
⊢ n % backends.size < backends.size
-/
#guard_msgs in
def pickStuck (backends : Array String) (n : Nat) : Option String :=
  if h : 0 < backends.size then some backends[n % backends.size] else none

def pick (backends : Array String) (n : Nat) : Option String :=
  if h : 0 < backends.size then some (backends[n % backends.size]'(Nat.mod_lt n h)) else none

/-- info: Nat.mod_lt (x : Nat) {y : Nat} (hy : 0 < y) : x % y < y -/
#guard_msgs in
#check Nat.mod_lt

/-- info: some "b" -/
#guard_msgs in
#eval pick #["a", "b", "c"] 7

/-- info: none -/
#guard_msgs in
#eval pick #[] 7

end RoundRobin
