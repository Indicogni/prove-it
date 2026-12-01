-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FenceIsTheName
Inside `fun x => x * 1 + (0 + n)`, two parts could match a rewrite rule: `0 + n`, which mentions
only `n` from the context, and `x * 1`, which mentions the bound `x`. Which of them can `rw` reach
without `funext`?
-/
namespace FenceIsTheName

/--
error: unsolved goals
n : Nat
⊢ (fun x => x * 1 + n) = fun x => x + n
-/
#guard_msgs in
example (n : Nat) : (fun x : Nat => x * 1 + (0 + n)) = (fun x => x + n) := by
  rw [Nat.zero_add]
  done

/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  ?n * 1
in the target expression
  (fun x => x * 1 + n) = fun x => x + n

n : Nat
⊢ (fun x => x * 1 + n) = fun x => x + n
-/
#guard_msgs in
example (n : Nat) : (fun x : Nat => x * 1 + (0 + n)) = (fun x => x + n) := by
  rw [Nat.zero_add]
  rw [Nat.mul_one]

example (n : Nat) : (fun x : Nat => x * 1 + (0 + n)) = (fun x => x + n) := by
  rw [Nat.zero_add]
  funext x
  rw [Nat.mul_one]

end FenceIsTheName
