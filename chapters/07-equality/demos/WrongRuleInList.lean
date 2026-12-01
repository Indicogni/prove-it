-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WrongRuleInList
A teammate's proof that `d` divides `b` when `b` is `1 * a` and `a` is a multiple of `d`. Each
rule in the rewrite list is a true equation, and Lean still stops. Which rule, and why? Read the
goal right before the rule that fails. (Lesson 07-02, read-the-state item 07-02-st.)
-/
namespace WrongRuleInList

/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  ?n * 1
in the target expression
  1 * (d * k) = d * k

a b d k : Nat
hk : a = d * k
hb : b = 1 * a
⊢ 1 * (d * k) = d * k
-/
#guard_msgs in
example (a b d k : Nat) (hk : a = d * k) (hb : b = 1 * a) : d ∣ b := by
  exists k
  rw [hb, hk, Nat.mul_one]

end WrongRuleInList
