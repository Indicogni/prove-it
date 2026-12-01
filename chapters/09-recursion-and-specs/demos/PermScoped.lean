-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PermScoped
`[3, 1, 2] ~ [1, 2, 3]` reads "`[3, 1, 2]` is a permutation of `[1, 2, 3]`". The file below writes
it without first opening the namespace `List`. Is `~` part of Lean's everyday notation?
-/
namespace PermScoped

example : [3, 1, 2] ~ [1, 2, 3] := by decide

end PermScoped
