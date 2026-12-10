-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideNeedsInstance
Lesson 41-04: `decide` needs a decision procedure, a value of `Decidable p`, found by instance
search. "Some `k` with `123 = 3 * k`" lets `k` be any natural number, with no bound. Does Lean
find a procedure for it? Compare `DecideBounded.lean`, where `k` is at most 123.
-/
namespace DecideNeedsInstance

example : ∃ k : Nat, 123 = 3 * k := by
  decide

end DecideNeedsInstance
