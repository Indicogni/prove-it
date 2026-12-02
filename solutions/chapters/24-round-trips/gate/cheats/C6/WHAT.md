<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Checks the three kind bytes with `decide +native`, which is faster than unfolding.

Fails twice: the syntax lint (`decide +native` is banned in a gate's regions) and the axiom check, which names the native axiom it adds.

lesson: 24-03
