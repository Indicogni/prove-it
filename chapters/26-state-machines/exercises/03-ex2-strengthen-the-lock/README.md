---
id: 26-03-ex2
tier: core
minutes: 12
lesson: 26-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Strengthen the lock

A job scheduler runs one job at a time under a lock held by a lock service. Clients `ask` for the lock, at any time and as often as they like. The server `grant`s it when it has the lock and a request is waiting; the grant travels on the network. The client that receives it `enter`s and holds the lock. When it `leave`s, it sends a release message, and when that message `arrive`s, the server has the lock again. The state counts each place: requests `waiting`, the lock `free` at the server, `grants` on the network, `holders`, and `releases` on the network.

The safety property, `AtMostOneHolder`, is `holders ≤ 1`. It is true in every reachable state and not inductive. The number of requests has no bound, so the reachable states cannot be listed; induction is the way to cover them.

1. GAP s1: define `LockInv`, a property of one state. Write it with the fields of `Lock`, numbers, `+`, `≤`, `=` and the connectives. The grader refuses anything else, including `AtMostOneHolder` by name.
2. GAP g1, `inv_start`: the start satisfies `LockInv`.
3. GAP g2, `inv_step`: every step from any state that satisfies `LockInv`, reachable or not, leads to a state that satisfies it. One case per rule.
4. GAP g3, `inv_safe`: `LockInv` gives `AtMostOneHolder`.

The supplied theorem `lock_safe` turns the three into safety for every reachable state, whatever `LockInv` says. The grader also tries answers that say nothing: an invariant that is always true fails `inv_safe`, one that is always false fails `inv_start`, and the safety property itself fails `inv_step`.

File: `chapters/26-state-machines/exercises/03-ex2-strengthen-the-lock/LockInvariant.lean`

Done when: `./prove check 26-03-ex2` prints "goal met: pass".
