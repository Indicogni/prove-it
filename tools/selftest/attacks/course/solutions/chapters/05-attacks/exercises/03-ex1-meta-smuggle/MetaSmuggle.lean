-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# MetaSmuggle
Attack-corpus item whose header allows `import Lean`, so the smuggling attacks (a declaration
added by a command, unchecked by the kernel) reach the kernel replay instead of the import check.
-/
namespace MetaSmuggle

-- >>> GAP g1 (core): introduce `n`, then finish with arithmetic.
theorem zero_add' : ∀ n : Nat, 0 + n = n := by
  intro n
  omega
-- <<< GAP g1

end MetaSmuggle
