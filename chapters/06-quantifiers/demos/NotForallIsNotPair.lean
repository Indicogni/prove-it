-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NotForallIsNotPair
"Not every odd number avoids multiples of 3": 9 is odd and a multiple of 3. This proof hands
Lean the counterexample as a pair, the way an `∃` is built. Read what Lean says the expected
type is.
-/
namespace NotForallIsNotPair

theorem odd_multiple_of_three : ¬ ∀ n : Nat, n % 2 = 1 → n % 3 ≠ 0 := by
  exact ⟨9, by decide⟩

end NotForallIsNotPair
