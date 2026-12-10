-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @lesson 42-01
import Audit.Command
/-!
# Fixture: the probe's heartbeat limit
`simp_all` rewrites with `step` forever, so the probe must stop at its limit, say so, and let the
command go on. A probe that gave up is no finding: it proved nothing either way.
-/
namespace GaveUpFixture

theorem endless (f : Nat → Nat) (step : ∀ n, f n = f (n + 1)) (start : f 0 = 1) : f 1 = 1 :=
  step 0 ▸ start

theorem after (n : Nat) (h : n < 3) : n < 4 := by omega

/--
info: GaveUpFixture.endless
  statement: ∀ (f : Nat → Nat), (∀ (n : Nat), f n = f (n + 1)) → f 0 = 1 → f 1 = 1
  axioms: none
  outside the allow-list: none
  unused hypotheses: none
  vacuity: the probe gave up at the heartbeat limit
  audited: no
  verdict: clean
-/
#guard_msgs in
#audit endless

/--
info: GaveUpFixture.endless
  statement: ∀ (f : Nat → Nat), (∀ (n : Nat), f n = f (n + 1)) → f 0 = 1 → f 1 = 1
  axioms: none
  outside the allow-list: none
  unused hypotheses: none
  vacuity: the probe gave up at the heartbeat limit
  audited: no
  verdict: clean
---
info: GaveUpFixture.after
  statement: ∀ (n : Nat), n < 3 → n < 4
  axioms: Quot.sound, propext
  outside the allow-list: none
  unused hypotheses: none
  vacuity: no contradiction found
  audited: no
  verdict: clean
-/
#guard_msgs in
#audit

end GaveUpFixture
