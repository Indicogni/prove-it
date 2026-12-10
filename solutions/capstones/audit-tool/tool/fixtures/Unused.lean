-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @lesson 44-02
import Audit.Command
/-!
# Fixture: unused hypotheses
A hypothesis is unused when the proof term never mentions it once dead `have` and `let`
bindings are gone. Variables that are not hypotheses are never reported.
-/
set_option linter.unusedVariables false

namespace UnusedFixture

theorem term_unused (n : Nat) (h : 0 < n) : 0 ≤ n := Nat.zero_le n

theorem tactic_dead_have (n : Nat) (h : 0 < n) : 0 ≤ n := by
  have _ := h
  exact Nat.zero_le n

theorem term_dead_have (n : Nat) (h : 0 < n) : 0 ≤ n :=
  have _unused : 0 < n := h
  Nat.zero_le n

theorem term_dead_let (n : Nat) (h : 0 < n) : 0 ≤ n :=
  let _x : 0 < n := h
  Nat.zero_le n

theorem dead_chain (n : Nat) (h : 0 < n) : 0 ≤ n := by
  have h1 : 1 ≤ n := h
  have _h2 : 1 ≤ n + 1 := Nat.le_succ_of_le h1
  exact Nat.zero_le n

theorem used_by_omega (n : Nat) (h : 0 < n) : 1 ≤ n := by omega

theorem two_of_three (p q r : Prop) (hp : p) (hq : q) (hr : r) : p ∧ r := ⟨hp, hr⟩

theorem only_variables (m n : Nat) : m + n = n + m := Nat.add_comm m n

/--
info: UnusedFixture.term_unused
  statement: ∀ (n : Nat), 0 < n → 0 ≤ n
  axioms: none
  outside the allow-list: none
  unused hypotheses: h
  vacuity: no contradiction found
  audited: no
  verdict: flagged: unused hypotheses
-/
#guard_msgs in
#audit term_unused

/--
info: UnusedFixture.tactic_dead_have
  statement: ∀ (n : Nat), 0 < n → 0 ≤ n
  axioms: none
  outside the allow-list: none
  unused hypotheses: h
  vacuity: no contradiction found
  audited: no
  verdict: flagged: unused hypotheses
-/
#guard_msgs in
#audit tactic_dead_have

/--
info: UnusedFixture.term_dead_have
  statement: ∀ (n : Nat), 0 < n → 0 ≤ n
  axioms: none
  outside the allow-list: none
  unused hypotheses: h
  vacuity: no contradiction found
  audited: no
  verdict: flagged: unused hypotheses
-/
#guard_msgs in
#audit term_dead_have

/--
info: UnusedFixture.term_dead_let
  statement: ∀ (n : Nat), 0 < n → 0 ≤ n
  axioms: none
  outside the allow-list: none
  unused hypotheses: h
  vacuity: no contradiction found
  audited: no
  verdict: flagged: unused hypotheses
-/
#guard_msgs in
#audit term_dead_let

/--
info: UnusedFixture.dead_chain
  statement: ∀ (n : Nat), 0 < n → 0 ≤ n
  axioms: none
  outside the allow-list: none
  unused hypotheses: h
  vacuity: no contradiction found
  audited: no
  verdict: flagged: unused hypotheses
-/
#guard_msgs in
#audit dead_chain

/--
info: UnusedFixture.used_by_omega
  statement: ∀ (n : Nat), 0 < n → 1 ≤ n
  axioms: Quot.sound, propext
  outside the allow-list: none
  unused hypotheses: none
  vacuity: no contradiction found
  audited: no
  verdict: clean
-/
#guard_msgs in
#audit used_by_omega

/--
info: UnusedFixture.two_of_three
  statement: ∀ (p q r : Prop), p → q → r → p ∧ r
  axioms: none
  outside the allow-list: none
  unused hypotheses: hq
  vacuity: no contradiction found
  audited: no
  verdict: flagged: unused hypotheses
-/
#guard_msgs in
#audit two_of_three

/--
info: UnusedFixture.only_variables
  statement: ∀ (m n : Nat), m + n = n + m
  axioms: none
  outside the allow-list: none
  unused hypotheses: none
  vacuity: no hypotheses
  audited: no
  verdict: clean
-/
#guard_msgs in
#audit only_variables

end UnusedFixture
