---
id: 26-01-ex1
tier: warm-up
minutes: 5
lesson: 26-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# One leader is reachable

The lock service starts with the lease at the server. Show that some run reaches the state where one node leads: `{ server := 0, inFlight := 0, leaders := 1 }`.

1. Ask which event can end at this state. Only one rule adds a leader.
2. Apply `Reachable.step` with that event. Two goals remain: the state before the step is reachable, and the step is allowed.
3. Build the earlier state the same way, back to `Reachable.start`. Each rule's guard is a fact about a concrete state, and `by decide` settles it.

You may write the proof with tactics, as `grant_reachable` does in `examples/LeaseRules.lean`, or as one term, as `grant_reachable_term` does.

File: `chapters/26-state-machines/exercises/01-ex1-one-leader-is-reachable/LeaderReachable.lean`

Done when: `./prove check 26-01-ex1` prints "goal met: pass".
