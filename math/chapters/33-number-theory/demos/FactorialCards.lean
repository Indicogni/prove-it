-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Factorial.Basic
/-!
# FactorialCards
Two library facts about `n!`, the product `1 · 2 · … · n`, which Lean writes `Nat.factorial n`
and prints `n.factorial`. Which numbers divide it, and can it be 0?
-/
namespace FactorialCards

#eval Nat.factorial 6 -- @at six

/-- info: Nat.dvd_factorial {m n : ℕ} : 0 < m → m ≤ n → m ∣ n.factorial -/
#guard_msgs in
#check Nat.dvd_factorial

/-- info: Nat.factorial_pos (n : ℕ) : 0 < n.factorial -/
#guard_msgs in
#check Nat.factorial_pos

end FactorialCards
