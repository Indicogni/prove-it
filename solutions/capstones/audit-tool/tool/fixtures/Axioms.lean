-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @lesson 41-05
import Audit.Command
/-!
# Fixture: the axiom closure and the allow-list
The three axioms of the allow-list are no finding; an axiom the file declares and the axiom
`native_decide` adds are, also when a proof reaches them through another theorem, and so is the
`sorryAx` of a `sorry`.
-/
namespace AxiomsFixture

axiom squareAtLeast : ∀ n : Nat, n * n ≥ n

theorem by_classical (p : Prop) : p ∨ ¬p := Classical.em p

theorem by_native : 2 ^ 10 = 1024 := by native_decide

theorem by_axiom (n : Nat) : n * n ≥ n := squareAtLeast n

theorem through_helper (n : Nat) : n * n + 1 > n := by
  have h := by_axiom n
  omega

/--
warning: declaration uses `sorry`
-/
#guard_msgs in
theorem by_sorry : 2 + 2 = 5 := sorry

/--
info: AxiomsFixture.by_classical
  statement: ∀ (p : Prop), p ∨ ¬p
  axioms: Classical.choice, Quot.sound, propext
  outside the allow-list: none
  unused hypotheses: none
  vacuity: no hypotheses
  audited: no
  verdict: clean
-/
#guard_msgs in
#audit by_classical

/--
info: AxiomsFixture.by_native
  statement: 2 ^ 10 = 1024
  axioms: AxiomsFixture.by_native._native.native_decide.ax_1
  outside the allow-list: AxiomsFixture.by_native._native.native_decide.ax_1
  unused hypotheses: none
  vacuity: no hypotheses
  audited: no
  verdict: flagged: axioms
-/
#guard_msgs in
#audit by_native

/--
info: AxiomsFixture.by_axiom
  statement: ∀ (n : Nat), n * n ≥ n
  axioms: AxiomsFixture.squareAtLeast
  outside the allow-list: AxiomsFixture.squareAtLeast
  unused hypotheses: none
  vacuity: no hypotheses
  audited: no
  verdict: flagged: axioms
-/
#guard_msgs in
#audit by_axiom

/--
info: AxiomsFixture.through_helper
  statement: ∀ (n : Nat), n * n + 1 > n
  axioms: AxiomsFixture.squareAtLeast, Quot.sound, propext
  outside the allow-list: AxiomsFixture.squareAtLeast
  unused hypotheses: none
  vacuity: no hypotheses
  audited: no
  verdict: flagged: axioms
-/
#guard_msgs in
#audit through_helper

/--
info: AxiomsFixture.by_sorry
  statement: 2 + 2 = 5
  axioms: sorryAx
  outside the allow-list: sorryAx
  unused hypotheses: none
  vacuity: no hypotheses
  audited: no
  verdict: flagged: axioms
-/
#guard_msgs in
#audit by_sorry

end AxiomsFixture
