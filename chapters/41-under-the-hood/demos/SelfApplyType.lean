-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SelfApplyType
Lesson 41-01: `SelfApply.lean` applies the identity on propositions to its own statement. Here is
the same move for the identity on types. Where does the type of `idType` live, and where does
`idType` expect its first argument to live?
-/
namespace SelfApplyType

/-- The identity on every type. -/
def idType : (α : Type) → α → α := fun _ a => a

def idSelf := idType ((α : Type) → α → α) idType

end SelfApplyType
