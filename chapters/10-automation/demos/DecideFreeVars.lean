-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideFreeVars
Lesson 10-02. Every natural number leaves remainder 0 or 1 when divided by 2. `decide` refuses
the claim before it starts: the statement mentions a variable `n`, and `decide` only evaluates
statements with no variables left in them. The sidecar expects that error.
-/
namespace DecideFreeVars

theorem mod_two_cases (n : Nat) : n % 2 = 0 ∨ n % 2 = 1 := by
  decide

end DecideFreeVars
