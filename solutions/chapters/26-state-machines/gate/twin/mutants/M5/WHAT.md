<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Confirms the replay with `native_decide`: the trace is short, and compiled code runs it faster.

Fails the banned-construct check (`native_decide` is refused in a gate) and the axiom check: the proof depends on an axiom that trusts compiled code, which the kernel never checked.

lesson: 26-02
