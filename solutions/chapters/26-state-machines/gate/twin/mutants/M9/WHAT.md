<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Counts every copy of the token, at the writers and on the wire: at most one copy anywhere is the invariant, as for the lease handoff of lesson 26-03.

Fails: `ringInv_step` does not build. In the `regenerate` case `omega` describes a state in recovery that still holds one copy of the token; "at most one copy" allows it, and `regenerate` makes a second. The invariant has to say what recovery means: no copy is left.

lesson: 26-03
