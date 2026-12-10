-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GarageMwe
Rep 12: a minimal working example. The proof at the end of `teammate/Garage.lean` fails. Here you
write a file that fails the same way and holds nothing else: the example you would paste on the
Lean Zulip or into an issue, which a stranger can run without the rest of the project.
-/
namespace GarageMwe

/-- A car park's counter, copied from the teammate's file: every reproduction needs it. -/
structure Garage where
  spaces : Nat
  taken : Nat

-- >>> GAP s1 (rep): `free` as the teammate's file defines it, then one `example` that fails the same way.
def free (g : Garage) : Nat :=
  g.spaces - g.taken

example (g : Garage) (n : Nat) (h : n ≤ free g) : g.taken + n ≤ g.spaces := by
  omega
-- <<< GAP s1

end GarageMwe
