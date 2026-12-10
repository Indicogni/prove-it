---
id: 42-01-st
tier: read-state
minutes: 6
lesson: 42-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Where did it go wrong

A teammate's client proof passed against version 1 of a quota library. Version 2 is a release whose notes list one change: one rename, with the same statement. Against version 2 the proof fails, and the error is not where you might look first. Read the proof against both versions, step by step:

```sh
./prove goals chapters/42-proof-engineering/examples/ThreeChargesOnV1.lean --anchors
./prove goals chapters/42-proof-engineering/demos/RepeatHidesRename.lean --anchors
```

Or open both files in the editor and put the cursor at the end of each tactic line of `three_charges_remaining`. Compare the goals after each line in the two files, then read the message in `RepeatHidesRename.lean`. That message does not name the lemma that went away; to make Lean name it, delete the word `repeat` from the first tactic line of `RepeatHidesRename.lean` in your editor, read the new message on that line, and undo the edit.

1. In `ANSWERS.toml`, next to this README, answer the three questions: the first tactic whose result differs between the versions, the tactic on whose line Lean reports the error (copy each tactic without the comment after it), and the name in the proof that version 2 no longer has.
2. Prove `three_charges_remaining` in `WhereDidItGoWrong.lean`, which holds version 2 of the library, so that a missing lemma would fail on the line that names it. `repeat`, a bare `simp`, `simp_all` and `grind` are refused here.

File: `chapters/42-proof-engineering/exercises/01-st-where-did-it-go-wrong/WhereDidItGoWrong.lean`

Done when: `./prove check 42-01-st` prints "goal met: pass".
