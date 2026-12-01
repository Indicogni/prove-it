-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HookTwoSums
The chapter's opening question. Two equations about a natural number `n`, each proved by `rfl`,
the proof that a thing equals itself. Lean accepts one and refuses the other. Is Lean
inconsistent?
-/
namespace HookTwoSums

example (n : Nat) : n + 0 = n := rfl
example (n : Nat) : 0 + n = n := rfl

end HookTwoSums
