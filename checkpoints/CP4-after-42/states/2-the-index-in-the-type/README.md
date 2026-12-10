---
id: CP4-st2
tier: read-state
minutes: 10
lesson: 40-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# States task 2: the index in the type

A radio link sends data in frames: a header of two bytes, then `n` bytes of payload. The team models a frame as a vector, a list whose length is part of its type (lesson 40-01): a frame is a `Vec Nat (n + 2)`, and Lean will not accept a frame of any other length where one is expected.

**Terms used here.** A *frame* is one block of bytes sent over a link at once. Its *header* says what the frame is; its *payload* is the data it carries.

A teammate wants a small fact for the code that sizes the radio's send buffer: a frame whose payload is 6 bytes is 8 bytes long. The equation `h : n = 6` is true and the arithmetic is one line, yet Lean refuses a step. Read the attempt, `attempt/FrameAttempt.lean`, one step at a time:

```sh
./prove goals checkpoints/CP4-after-42/states/2-the-index-in-the-type/attempt/FrameAttempt.lean
```

The list starts with the steps of `Vec.length_toList`, which builds; the steps of `frame_bytes` come last. Add `:` and a line number to the path to see the state before and after one step, and run `./prove check` on the same path to read Lean's whole message.

1. In `ANSWERS.toml`, next to this README, answer the three questions it asks:
   - `error_line`: the line number of the tactic Lean refuses (digits only).
   - `blocker`: the name of the variable whose type mentions `n` and stops that tactic. The message says which argument would get the wrong type.
   - `enough_after`: one tactic that, written in place of the refused line and everything after it, finishes `frame_bytes` from the hypotheses as they stand after the last line that ran. Write the tactic as you would type it, with its arguments if it takes any. Your fix shows whether you were right.
2. In `FrameFix.lean`, prove `frame_bytes` and a second fact, `frame_nonempty`: no frame is empty. Both statements are locked. The witness under them, a real frame of eight bytes, is supplied.

The task covers lessons 40-01, 40-02, 40-03 and 10-02. No hints for this part: the lessons are open, `HINTS.md` is not.

**Checking your work.** Check this task on its own with `./prove check checkpoints/CP4-after-42/states/2-the-index-in-the-type` (or `./prove check CP4-st2`). It grades `FrameFix.lean` (no `sorry`, the standard axioms, the statements unchanged, the witness proved, the tactics within the CP4 policy) and compares `ANSWERS.toml` with the protected answers. After a pass, `solutions/checkpoints/CP4-after-42/states/2-the-index-in-the-type/EXPLAIN.md` explains each answer.

The two theorems are about the Lean model of a frame. They say nothing about the bytes a radio really sends, or about a frame whose header claims a payload length its payload does not have; a parser that reads frames off the air has to check that, and it is a statement of its own.

Done when: the checkpoint check (`./prove check --checkpoint 4`, or the one-task command above) prints "goal met" for this task's two files, `FrameFix.lean` and `ANSWERS.toml`.
