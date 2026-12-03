---
id: CP3S-st2
tier: read-state
minutes: 15
lesson: 23-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# States task 2: the number after the last

A message queue numbers the messages of each connection with 64-bit sequence numbers: `nextSeq s` is `s + 1` at type `UInt64`. The numbers wrap on purpose: after the largest `UInt64`, numbering starts again at 0, so a connection that lives for years never runs out of numbers. TCP numbers its bytes the same way, with 32 bits.

**Terms used here.** A *message queue* carries messages from the programs that send them to the programs that read them. A *connection* is one link between a sender and a reader, and *TCP* is the protocol most connections on the internet use. A *replayed* message is an old message sent a second time, by a fault or by an attacker; the reader should drop it.

A teammate is writing the check that drops replayed messages, and wants a lemma for it: the next sequence number is larger than the current one, `s < nextSeq s`. They took the `.toNat` route of lesson 23-01: move the comparison to `Nat`, rewrite the sum, and call `omega`. `omega` refused and printed a possible counterexample.

Read the attempt, `attempt/SeqAttempt.lean`, one step at a time:

```sh
./prove goals checkpoints/CP3S-after-23/states/2-the-number-after-the-last/attempt/SeqAttempt.lean
```

To see the goal before and after one step, add `:` and its line number to the path; in the editor, put the cursor at the end of each line in turn. Then read `omega`'s report line by line, as lesson 23-01 read one: it names its atoms after `where`, and each constraint is a fact about them that it could not rule out.

1. In `ANSWERS.toml`, next to this README, answer the three questions it asks:
   - `wrap_shows_at`: the line number of the tactic after which the goal first shows the wrap as arithmetic, with `% 2 ^ 64` (`%` is read "mod", the remainder on division), as the editor and `./prove goals` number the lines (digits only).
   - `failing_s`: the one value of `s` for which the claim is false. `omega`'s atom `b` counts how many times `2 ^ 64` fits into `s.toNat + 1`. Write the value in decimal, or in hexadecimal as Lean writes it (`0x…`).
   - `reason`: which of the four reasons a proof is stuck (lesson 11-01) it is: (a) a bug in the code, (b) a false statement, (c) what the proof carries is too weak, (d) a missing lemma. Write the letter.
2. In `SeqFix.lean`, prove `nextSeq_gt_of_lt`: if some word `t` is larger than `s`, then `s < nextSeq s`. The statement is locked. `grind` is refused in this task: the point is the crossing to `Nat`, written out. The hypothesis compares two words, and `omega` does not read a comparison of words, so it has to cross too; lesson 23-01 has the lemma that says how large a word can be.

The task covers lessons 23-01, 23-02, 23-04 and 11-01. No hints for this part: the lessons are open, `HINTS.md` is not. You can do the two steps in either order; until `SeqFix.lean` has its proof, the check reports that file in its starter state.

**Checking your work.** Check this task on its own with `./prove check checkpoints/CP3S-after-23/states/2-the-number-after-the-last` (or `./prove check CP3S-st2`). It grades `SeqFix.lean` (no `sorry`, the standard axioms, the statement unchanged, the witness proved, the tactics within the CP3-S policy) and compares `ANSWERS.toml` with the protected answers. After a pass, `solutions/checkpoints/CP3S-after-23/states/2-the-number-after-the-last/EXPLAIN.md` explains each answer.

Nothing here says how the replay check should compare two sequence numbers when one of them has wrapped; real protocols compare within a window, and that is a statement of its own.

Done when: the checkpoint check (`./prove check --checkpoint 3S`, or the one-task command above) prints "goal met" for this task's two files, `SeqFix.lean` and `ANSWERS.toml`.
