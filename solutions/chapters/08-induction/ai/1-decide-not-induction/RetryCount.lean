-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RetryCount
AI item 08-ai1. A client logs every request it sends: one entry for the first request, then two
entries per retry round. The contract says how long the log is after `n` retry rounds. The file
leaves out timing, failures and the network: `attempts` only records round numbers.
-/
namespace RetryCount

/-- The length of a list: one more than the length of the rest. -/
def length {α : Type} : List α → Nat
  | [] => 0
  | _ :: rest => length rest + 1

/-- The attempt log after `n` retry rounds: the first request is logged as round 0, and round
`n + 1` adds two entries for its two requests in front of the earlier log. -/
def attempts : Nat → List Nat
  | 0 => [0]
  | n + 1 => (n + 1) :: (n + 1) :: attempts n

-- >>> GAP g1 (ai): paste the assistant's two theorems over this region, run the check, then fix.
theorem attempts_length (n : Nat) : length (attempts n) = 2 * n + 1 := by
  induction n with
  | zero =>
    rfl
  | succ k ih =>
    rw [attempts, length, length, ih]
    omega
-- <<< GAP g1

end RetryCount
