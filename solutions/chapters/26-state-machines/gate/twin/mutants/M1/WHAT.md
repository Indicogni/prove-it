<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Takes `MutualExclusion` itself as the invariant: at most one writer appends, and that is the whole requirement.

Fails: `ringInv_step` does not build. In the `enter` case `omega` describes a state with one writer appending and another holding a copy of the token; `inCS ≤ 1` is true there, and `enter` leads to two writers appending. No run reaches that state: it is a counterexample to induction.

lesson: 26-03
