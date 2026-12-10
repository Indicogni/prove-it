-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @lesson 44-01
import Audit.Command
/-!
# Fixture: statements and clean theorems
Theorems with nothing to flag: `#audit` prints each statement, the axioms (the allow-list's, or
none) and "clean". `#audit` on a definition is an error.
-/
namespace StatementFixture

theorem add_zero_right (n : Nat) : n + 0 = n := rfl

theorem pos_le (n : Nat) (h : 0 < n) : 1 ≤ n := h

theorem swap (p q : Prop) (hpq : p ∧ q) : q ∧ p := ⟨hpq.2, hpq.1⟩

def double (n : Nat) : Nat := 2 * n

theorem double_eq (n : Nat) : double n = n + n := by unfold double; omega

/--
info: StatementFixture.add_zero_right
  statement: ∀ (n : Nat), n + 0 = n
  axioms: none
  outside the allow-list: none
  unused hypotheses: none
  vacuity: no hypotheses
  audited: no
  verdict: clean
-/
#guard_msgs in
#audit add_zero_right

/--
info: StatementFixture.pos_le
  statement: ∀ (n : Nat), 0 < n → 1 ≤ n
  axioms: none
  outside the allow-list: none
  unused hypotheses: none
  vacuity: no contradiction found
  audited: no
  verdict: clean
-/
#guard_msgs in
#audit pos_le

/--
info: StatementFixture.swap
  statement: ∀ (p q : Prop), p ∧ q → q ∧ p
  axioms: none
  outside the allow-list: none
  unused hypotheses: none
  vacuity: no contradiction found
  audited: no
  verdict: clean
-/
#guard_msgs in
#audit swap

/--
info: StatementFixture.double_eq
  statement: ∀ (n : Nat), double n = n + n
  axioms: Quot.sound, propext
  outside the allow-list: none
  unused hypotheses: none
  vacuity: no hypotheses
  audited: no
  verdict: clean
-/
#guard_msgs in
#audit double_eq

/--
error: `StatementFixture.double` is not a theorem: `#audit` reads theorems only
-/
#guard_msgs in
#audit double

end StatementFixture
