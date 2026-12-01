-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideBounded
Lesson 03-01, for the math lens. This claim has a variable `n`, bound by "for every", yet the
variable only ranges over 0, 1 and 2. Can `decide` settle it?
-/
namespace DecideBounded

theorem small_squares : ∀ n : Nat, n < 3 → n * n < 9 := by
  decide

end DecideBounded
