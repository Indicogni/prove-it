-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BadRecursion
Lesson 41-02: a definition that calls itself on the same argument. If Lean accepted it, what would
`bad 0` be? Read what Lean says about it.
-/
namespace BadRecursion

def bad (n : Nat) : Nat := bad n + 1

end BadRecursion
