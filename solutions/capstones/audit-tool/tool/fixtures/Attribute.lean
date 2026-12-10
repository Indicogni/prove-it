-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @lesson 43-01
import Audit.Command
/-!
# Fixture: `@[audited]`
The attribute exists here because this file imports the module that registers it. A reviewed
theorem that a check flags is an error; the same theorem without the mark is information. The
attribute refuses a definition.
-/
set_option linter.unusedVariables false

namespace AttributeFixture

@[audited] theorem reviewed (n : Nat) (h : 0 < n) : 1 ≤ n := h

@[audited] theorem stale (n : Nat) (h : 0 < n) : 0 ≤ n := Nat.zero_le n

theorem unreviewed (n : Nat) (h : 0 < n) : 0 ≤ n := Nat.zero_le n

/--
error: `@[audited]` marks theorems only, and `AttributeFixture.notATheorem` is not a theorem
-/
#guard_msgs in
@[audited] def notATheorem : Nat := 1

/--
info: AttributeFixture.reviewed
  statement: ∀ (n : Nat), 0 < n → 1 ≤ n
  axioms: none
  outside the allow-list: none
  unused hypotheses: none
  vacuity: no contradiction found
  audited: yes
  verdict: clean
-/
#guard_msgs in
#audit reviewed

/--
error: AttributeFixture.stale
  statement: ∀ (n : Nat), 0 < n → 0 ≤ n
  axioms: none
  outside the allow-list: none
  unused hypotheses: h
  vacuity: no contradiction found
  audited: yes
  verdict: flagged: unused hypotheses
-/
#guard_msgs in
#audit stale

/--
info: AttributeFixture.unreviewed
  statement: ∀ (n : Nat), 0 < n → 0 ≤ n
  axioms: none
  outside the allow-list: none
  unused hypotheses: h
  vacuity: no contradiction found
  audited: no
  verdict: flagged: unused hypotheses
-/
#guard_msgs in
#audit unreviewed

end AttributeFixture
