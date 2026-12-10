<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `strong` by calling `strong` itself on every smaller `m`, as C1 does, and puts `holds_below P h` in an argument the function ignores, so that `names_used` counts it. Lean accepts the self-call as well-founded recursion with no `termination_by` written.

Fails: the policy. `names_used` reads the proof after beta reduction (engine, 2026-12-09), so the dead argument disappears and `holds_below` is not used.

lesson: 41-02
