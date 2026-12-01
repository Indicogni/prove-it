-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideNeedsNumbers
Lesson 03-04. `decide` proves `3 ∣ 12`. Can it prove the divisibility chain, which is about every
`a`, `b` and `c`? The comment above the theorem is Lean's message, locked in by `#guard_msgs`.
-/
namespace DecideNeedsNumbers

/--
error: Expected type must not contain free variables
  a ∣ c

Hint: Use the `+revert` option to automatically clean up and revert free variables
-/
#guard_msgs in
theorem chain (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) : a ∣ c := by
  decide

end DecideNeedsNumbers
