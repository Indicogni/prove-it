<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Confirms the replay with `native_decide`: it runs the same code as `decide`, only faster.

Fails the banned-construct check (`native_decide` is refused in a gate) and the axiom check: the proof depends on an axiom that says compiled code computed the right answer, which the kernel never checked.

lesson: 26-02
