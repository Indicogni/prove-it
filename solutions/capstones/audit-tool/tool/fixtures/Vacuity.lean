-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @lesson 12-02
import Audit.Command
/-!
# Fixture: the vacuity probe
Hypotheses that cannot all hold, found by each tactic of the probe; satisfiable hypotheses; and a
statement with no hypothesis, where the probe does not run.
-/
namespace VacuityFixture

theorem range_clash (n : Nat) (h1 : n < 3) (h2 : 5 < n) : n = 42 := by omega

theorem p_and_not_p (p : Prop) (hp : p) (hnp : ¬p) : 1 = 2 := absurd hp hnp

theorem empty_but_long (xs : List Nat) (h1 : xs = []) (h2 : xs.length = 3) : False := by
  simp_all

theorem satisfiable (n : Nat) (h : n < 3) : n < 4 := by omega

theorem no_hypotheses (n : Nat) : n ≤ n + 1 := Nat.le_succ n

/--
info: VacuityFixture.range_clash
  statement: ∀ (n : Nat), n < 3 → 5 < n → n = 42
  axioms: Quot.sound, propext
  outside the allow-list: none
  unused hypotheses: none
  vacuity: the hypotheses contradict each other
  audited: no
  verdict: flagged: vacuous
-/
#guard_msgs in
#audit range_clash

/--
info: VacuityFixture.p_and_not_p
  statement: ∀ (p : Prop), p → ¬p → 1 = 2
  axioms: none
  outside the allow-list: none
  unused hypotheses: none
  vacuity: the hypotheses contradict each other
  audited: no
  verdict: flagged: vacuous
-/
#guard_msgs in
#audit p_and_not_p

/--
info: VacuityFixture.empty_but_long
  statement: ∀ (xs : List Nat), xs = [] → xs.length = 3 → False
  axioms: propext
  outside the allow-list: none
  unused hypotheses: none
  vacuity: the hypotheses contradict each other
  audited: no
  verdict: flagged: vacuous
-/
#guard_msgs in
#audit empty_but_long

/--
info: VacuityFixture.satisfiable
  statement: ∀ (n : Nat), n < 3 → n < 4
  axioms: Quot.sound, propext
  outside the allow-list: none
  unused hypotheses: none
  vacuity: no contradiction found
  audited: no
  verdict: clean
-/
#guard_msgs in
#audit satisfiable

/--
info: VacuityFixture.no_hypotheses
  statement: ∀ (n : Nat), n ≤ n + 1
  axioms: none
  outside the allow-list: none
  unused hypotheses: none
  vacuity: no hypotheses
  audited: no
  verdict: clean
-/
#guard_msgs in
#audit no_hypotheses

end VacuityFixture
