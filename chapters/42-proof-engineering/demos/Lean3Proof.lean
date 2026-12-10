-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Lean3Proof
Lesson 42-04: a proof copied from a Lean 3 tutorial, in Lean 3's `begin … end` style. What does
Lean 4 make of it?
-/
namespace Lean3Proof

theorem add_zero' (n : Nat) : n + 0 = n :=
begin
  simp
end

end Lean3Proof
