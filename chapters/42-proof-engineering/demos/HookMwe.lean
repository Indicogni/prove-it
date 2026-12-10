-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HookMwe
Lesson 42-05: the hook's `omega` failure, shrunk to a file someone else can run, written as you
would post it: no imports, no comments, two definitions, and the goal `omega` saw, stated on its
own. Does it fail the way the hook failed?
-/
namespace HookMwe

structure Quota where
  used : Nat
  limit : Nat

def remaining (q : Quota) : Nat := q.limit - q.used

def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

example (q : Quota) (a b : Nat) :
    remaining q ≤ remaining (charge (a + b) q) + a + b := by
  trace_state -- @at m1
  omega -- @at m2

end HookMwe
