-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AppendNilStuck
Appending the empty list on the right of a list `xs` that nobody has chosen: does
`xs ++ []` compute to `xs`?
-/
namespace AppendNilStuck

example (xs : List Nat) : xs ++ [] = xs := by rfl

end AppendNilStuck
