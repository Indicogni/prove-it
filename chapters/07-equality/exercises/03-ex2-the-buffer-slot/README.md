---
id: 07-03-ex2
tier: core
minutes: 8
lesson: 07-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The buffer slot

A ring buffer hands out slots. A `Slot size` is an index together with a proof, `inRange`, that the index is below `size`. Each theorem gets an equation about `size` and a slot `s`. Prove both.

1. `slot_lt_of_size`: the buffer has `2 * half` places (`h : size = 2 * half`). Show that the slot's index is below `2 * half`. The slot's own proof, `s.inRange`, says `s.index < size`; turn the goal into that statement first.
2. `slot_last`: the buffer has 16 places and the slot is at index 15. Show that `s.index + 1 = size`. One rewrite list on the goal, with both equations, closes it; the order matters.

A warning before you start: `rw [h] at s` looks like the direct move, and it leaves the old slot behind as `s✝`, which the goal still talks about (lesson 07-03, the dagger). Rewrite the goal, not the slot. In `slot_last`, a rewrite of `size` fails wherever the target still contains `s.index`, because `size` hides inside `s.index`: that rules out `rw [h] at hs`, and also `rw [h]` on the goal while `s.index` is still in it.

`slot_last` asks for `rw`.

The file is `chapters/07-equality/exercises/03-ex2-the-buffer-slot/BufferSlot.lean`.

Done when: `./prove check 07-03-ex2` prints "goal met: pass".
