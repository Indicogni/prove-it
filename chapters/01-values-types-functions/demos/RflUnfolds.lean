-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RflUnfolds
Lesson 01-05 `:::deeper`: `rfl` with a variable. `double n = n + n` mentions no particular `n`.
Does `rfl` still prove it? Compare with `sumTo n = triangle n` in `ForEveryInput.lean`.
-/
namespace RflUnfolds

/-- `double n` is `n + n`. -/
def double (n : Nat) : Nat := n + n

example (n : Nat) : double n = n + n := rfl

end RflUnfolds
