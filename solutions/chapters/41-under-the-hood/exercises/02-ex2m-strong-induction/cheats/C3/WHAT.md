<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `holds_below` by calling `holds_below` itself on the smaller number, which Lean accepts as well-founded recursion with no `termination_by` written, and puts an application of `Nat.rec` in an argument the function ignores, so `names_used` counts it.

Fails: the policy. `names_used` reads the proof after beta reduction (engine, 2026-12-09), so the dead argument disappears and `Nat.rec` is not used.

lesson: 41-02
