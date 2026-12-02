---
id: 21-05-ex2
tier: core
minutes: 8
lesson: 21-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A pool with no room

Two corners of the edge service. A database pool can be configured with no connections at all; the file has it inside the type (`Pool cap` with `Pool.acquire`) and beside it (`acquire cap inUse` on plain numbers). The window of recent error messages, `Recent cap`, keeps its bound inside its type, and `dropOldest'` drops the oldest message by matching on the window itself.

1. `acquire_none_of_zero`: a pool whose capacity is `0` never hands out a connection. The capacity sits in the type of `p`, so `rw [h]` refuses ("motive is not type correct", lesson 21-05). The clean route removes `cap` everywhere first, then opens `Pool.acquire`. Opening `Pool.acquire` first and then `simp [h]` works too, because `cap` then sits in the condition of an `if`, where `simp` may rewrite it (lesson 21-05).
2. `acquire_zero`: the same fact beside the type, for any count.
3. `dropOldest_room`: after the oldest message of a non-empty window is dropped, a new one fits. Take `r` apart into its list and its proof together (`rcases r with ⟨…, …⟩`), one case per shape of the list. A length such as `(x :: rest).length` is a number `omega` cannot see inside; `simp at` turns it into `rest.length + 1`.

Two witnesses, supplied, apply the first and third theorems to real values. You may state lemmas of your own in the `helpers` region.

File: `chapters/21-invariants-in-types/exercises/05-ex2-a-pool-with-no-room/NoRoom.lean`

Done when: `./prove check 21-05-ex2` prints "goal met: pass".
