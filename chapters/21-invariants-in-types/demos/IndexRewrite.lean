-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IndexRewrite
Lessons 21-01 and 21-05. Round robin starts a new round after every `backends.size` requests:
request `n + backends.size` goes where request `n` went, because adding the divisor does not change
a remainder. Two proofs try to use that equation inside the read `backends[… % backends.size]`.
The read carries a proof about its index. Which tactic copes with that proof, and what does the
other one say? `next_round_rw` is left failing on purpose: read its message.
-/
namespace IndexRewrite

/-- Round robin: request `n` goes to backend `n % backends.size`, if there is any backend. -/
def pick (backends : Array String) (n : Nat) : Option String :=
  if h : 0 < backends.size then some (backends[n % backends.size]'(Nat.mod_lt n h)) else none

/-- info: Nat.add_mod_right (x z : Nat) : (x + z) % z = x % z -/
#guard_msgs in
#check Nat.add_mod_right

theorem next_round_rw (backends : Array String) (n : Nat) :
    pick backends (n + backends.size) = pick backends n := by
  unfold pick
  split
  · rw [Nat.add_mod_right]
  · rfl

theorem next_round (backends : Array String) (n : Nat) :
    pick backends (n + backends.size) = pick backends n := by
  unfold pick
  simp

end IndexRewrite
