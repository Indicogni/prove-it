<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `strong` by calling `strong` itself on every smaller `m`: Lean accepts the call as well-founded recursion and proves its termination by itself, so no `termination_by` is written.

Fails: the policy, because `strong` never names `holds_below` (`names_used`). The self-call itself is not what the grader refuses: C4 adds a dead `holds_below` argument, and the gate now refuses it too (see C4's WHAT.md).

lesson: 41-02
