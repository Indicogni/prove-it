---
id: 11-03-ex2
tier: core
minutes: 8
lesson: 11-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The ring buffer, backwards

Lesson 11-03 showed `nextSlot`, one step forward in a ring buffer. This file has the step back:

```lean
def prevSlot (cursor capacity : Nat) : Nat :=
  (cursor + capacity - 1) % capacity
```

`%` is read "mod": the remainder after division. Adding `capacity` before subtracting 1 makes slot 0 step back to the last slot, `capacity - 1`, instead of stopping at 0 (natural-number subtraction never goes below 0). Two promises are left to prove.

1. `prevSlot_lt`: with `h : 0 < capacity`, the slot is a real slot, `prevSlot cursor capacity < capacity`. Put `exact?` as the proof first and read what Lean says. Then decide why, using the lesson's two reasons for a failed search.
2. Change the goal so it shows the remainder (lesson 07-01's tactic for opening a definition), and ask `exact?` again. Read the line it prints and the `#check` of the lemma it names.
3. Replace `exact?` with the line it printed. The search tactics are turned off in the check, so the finished file must name its lemma.
4. `bucket_le`: a key's remainder is at most the key, `key % capacity ≤ key`. Guess the name first: the conclusion reads "mod, at most" (`le` is "at most", `\le`). Check the guess with `#check`, then close the goal with `exact` and the name and its two arguments.

The file is `chapters/11-stuck/exercises/03-ex2-the-ring-buffer-back/RingBack.lean`. A math variant of the same skill is `11-03-ex2m`; do either.

Where to read what the search printed: in the editor, the Infoview shows the `Try this:` line when the cursor is on the search call. `./prove check 11-03-ex2` also prints the `Try this:` line, above "goal not met", and the raw log it names on its last line (`.prove-out/11-03-ex2.log`) has it under "learner messages".

Done when: `./prove check 11-03-ex2` prints "goal met: pass".
