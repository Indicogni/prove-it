-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RwNotExt
Lesson 21-02. Two ports with the same number should be the same port. `h` says their numbers are
equal; the goal says the ports are equal. Why does rewriting with `h` not close the gap?
-/
namespace RwNotExt

abbrev Port := {n : Nat // n < 65536}

theorem port_eq (p q : Port) (h : p.val = q.val) : p = q := by
  rw [h]

end RwNotExt
