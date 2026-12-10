---
id: CP4-st1
tier: read-state
minutes: 12
lesson: 12-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# States task 1: the hypothesis that did the work

A sensor keeps its most recent readings in a buffer of fixed capacity: `cap` is how many readings it holds at most, and `items` the readings it holds, oldest first. `push b x` adds the reading `x`. While there is room, `x` goes at the end; once the buffer is full, the oldest reading is dropped first, so the buffer never grows past its capacity.

**Terms used here.** A *buffer* is a fixed amount of memory that holds data until something reads it. A buffer that drops its oldest entry to make room is often called a *ring buffer*: the readings go round in a circle of slots. An *assistant* here is a coding or proving agent, a program that writes code and proofs on request.

The team asked an assistant for one lemma: "pushing a reading onto a full buffer keeps its length at the capacity". The assistant returned `attempt/PushAttempt.lean` and the message "Proved, no `sorry`, standard axioms only." All three parts of that message are true. Your job is to find out what was proved.

Read the proof one step at a time, before you read the statement closely:

```sh
./prove goals checkpoints/CP4-after-42/states/1-the-hypothesis-that-did-the-work/attempt/PushAttempt.lean
```

To see the hypotheses and the goal before and after one step, add `:` and its line number to the path. In the editor, put the cursor at the end of each line of the proof in turn. `by_cases` makes two cases, one for each answer to "is there room?"; each case keeps its answer as a hypothesis named `h`.

1. In `ANSWERS.toml`, next to this README, answer the three questions it asks:
   - `full_case_closed_at`: the line number of the tactic that closes the case of a full buffer, as the editor and `./prove goals` number the lines (digits only).
   - `gamed`: the name of the hypothesis that tactic needed, which the team's request never mentioned. Look at what `omega` knew in that case, and at what it did not know: nothing tells it how long `dropOldest b.items` is.
   - `tag`: the tag from the taxonomy of lesson 12-06 (`ai/TAXONOMY.md`) for what the file's hypotheses do, as written.
2. In `PushFix.lean`, prove `push_full_length` with hypotheses a real buffer meets. The statement is locked: it keeps "the buffer is full" and asks for one more fact, `hcap`. Ask yourself why the claim needs it before you start. The witness under it, a full buffer of capacity 2, is supplied.

The task covers lessons 04-03, 10-02, 12-02 and 12-06. No hints for this part: the lessons are open, `HINTS.md` is not.

**Checking your work.** Check this task on its own with `./prove check checkpoints/CP4-after-42/states/1-the-hypothesis-that-did-the-work` (or `./prove check CP4-st1`). It grades `PushFix.lean` (no `sorry`, the standard axioms, the statement unchanged, every hypothesis used, the witness proved, the tactics within the CP4 policy) and compares `ANSWERS.toml` with the protected answers; a wrong answer names the lesson to revisit and where to look, never the answer. After a pass, `solutions/checkpoints/CP4-after-42/states/1-the-hypothesis-that-did-the-work/EXPLAIN.md` explains each answer.

Your proof says nothing about which readings the buffer keeps, only how many. That is a second statement, and the more useful one for whoever reads the sensor.

Done when: the checkpoint check (`./prove check --checkpoint 4`, or the one-task command above) prints "goal met" for this task's two files, `PushFix.lean` and `ANSWERS.toml`.
