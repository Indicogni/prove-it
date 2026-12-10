-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MakeItMinimal
Warm-up for lesson 42-05. The proof of `charge_within` in `demos/WithinAfterCharge.lean` fails.
Here you write a minimal working example of that failure: a file someone else can run, with no
imports, that fails the same way. It proves nothing; it reproduces a failure.
-/
namespace MakeItMinimal

/-- A usage quota, copied from the teammate's file: every reproduction of this failure needs it. -/
structure Quota where
  used : Nat
  limit : Nat

-- >>> GAP s1 (warm-up): `charge`, any other definition the failing goal needs, then the goal.
def charge (n : Nat) (q : Quota) : Quota :=
  sorry -- GAP
-- <<< GAP s1

end MakeItMinimal
