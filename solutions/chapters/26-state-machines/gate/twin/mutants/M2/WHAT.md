<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Counts the token exactly: there is one token, so `holders + inCS + inFlight = 1` is the invariant.

Fails: `ringInv_step` does not build. In the `lose` case `omega` describes a state whose only copy of the token is on the wire: the count is 1 before the step and 0 after it. A token can be lost, and the invariant has to allow that. The `regenerate` case fails too: "exactly one" says nothing about recovery, so it allows a state in recovery that still holds the token.

lesson: 26-03
