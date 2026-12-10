-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @lesson 44-01
import Audit.Command
/-!
# Fixture: `#audit` on a whole file
Before any theorem, there is nothing to report. After them, every theorem the file declares, in
the order it declares them, and none that Lean made by itself (the proofs `omega` builds are
stored as theorems with internal names).
-/
namespace FileFixture

/--
info: no theorems above this line in this file
-/
#guard_msgs in
#audit

def triple (n : Nat) : Nat := 3 * n

theorem triple_eq (n : Nat) : triple n = n + n + n := by unfold triple; omega

theorem z_comes_first (a b : Nat) (h : a ≤ b) : a ≤ b + 1 := Nat.le_succ_of_le h

theorem a_comes_second (a : Nat) (h : 0 < a) : 1 ≤ a := by omega

/--
info: FileFixture.triple_eq
  statement: ∀ (n : Nat), triple n = n + n + n
  axioms: Quot.sound, propext
  outside the allow-list: none
  unused hypotheses: none
  vacuity: no hypotheses
  audited: no
  verdict: clean
---
info: FileFixture.z_comes_first
  statement: ∀ (a b : Nat), a ≤ b → a ≤ b + 1
  axioms: none
  outside the allow-list: none
  unused hypotheses: none
  vacuity: no contradiction found
  audited: no
  verdict: clean
---
info: FileFixture.a_comes_second
  statement: ∀ (a : Nat), 0 < a → 1 ≤ a
  axioms: Quot.sound, propext
  outside the allow-list: none
  unused hypotheses: none
  vacuity: no contradiction found
  audited: no
  verdict: clean
-/
#guard_msgs in
#audit

end FileFixture
