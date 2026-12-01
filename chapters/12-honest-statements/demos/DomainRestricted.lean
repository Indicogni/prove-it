-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# DomainRestricted
Read, do not write: subtypes are not part of the course yet. A division whose divisor carries a
proof that it is not 0. What must every caller of `safeDiv` supply?
-/
namespace DomainRestricted

/-- Divide `a` by a divisor that comes with a proof that it is not 0. -/
def safeDiv (a : Nat) (b : {b : Nat // b ≠ 0}) : Nat := a / b.val

#eval safeDiv 7 ⟨2, by decide⟩ -- @at sevenByTwo

end DomainRestricted
