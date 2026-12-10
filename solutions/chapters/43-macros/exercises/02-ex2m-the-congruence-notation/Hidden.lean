-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace CongruenceNotation.Hidden

-- @lesson 43-02
/-- `+` takes its arguments first: `(a + n) ≡ a [MOD n]`. -/
theorem add_multiple (a n : Nat) : a + n ≡ a [MOD n] := by
  exact mod_add_self a n

-- @lesson 43-02
/-- `*` takes its arguments first: `(n * k) ≡ 0 [MOD n]`. -/
theorem mul_multiple (n k : Nat) : n * k ≡ 0 [MOD n] := by
  exact mod_mul_self n k

-- @lesson 43-02
/-- `∧` waits for both congruences. -/
theorem both_hold : 17 ≡ 5 [MOD 12] ∧ 29 ≡ 5 [MOD 12] := by
  constructor
  · unfold ModEq
    decide
  · unfold ModEq
    decide

-- @lesson 43-02
/-- `¬` covers the whole congruence. -/
theorem not_congruent : ¬ 17 ≡ 4 [MOD 12] := by
  unfold ModEq
  decide

end CongruenceNotation.Hidden
