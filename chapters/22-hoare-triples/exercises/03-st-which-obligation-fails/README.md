---
id: 22-03-st
tier: read-state
minutes: 6
lesson: 22-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which obligation fails

An upload sends a file one chunk at a time and counts the acknowledgements. A teammate proved that a finished upload has one acknowledgement per chunk, chose the invariant `acks = offset` ("the acknowledgements keep pace with the offset"), and the proof failed. Their attempt is `chapters/22-hoare-triples/demos/UploadNoBound.lean`.

Open it in the editor. Find the line Lean underlines, and put the cursor at the end of each line of `upload_acks` in turn; the line marked `-- @at u1` is the one just before the failure. From the terminal, ask for that one line: `./prove goals` with the file, a colon and the line number your editor shows for the `u1` line, for example

```sh
./prove goals chapters/22-hoare-triples/demos/UploadNoBound.lean:<line>
```

Without `:<line>` the command lists every line of the file, the copied language first, so the line you want comes last.

1. In `ANSWERS.toml`, next to this README, answer three questions: which obligation of the loop rule fails (write `start`, `step` or `finish`); the type of the hypothesis `ht` at the `u1` line, copied as Lean prints it; and the fact about `s.offset` and `s.size` that the invariant is missing, written as a comparison about `s`.
2. Prove `upload_acks` in `UploadRepair.lean`: the statement the teammate tried. The statement is locked; the invariant is yours.

Repo path: `chapters/22-hoare-triples/exercises/03-st-which-obligation-fails/`

Done when: `./prove check 22-03-st` prints "goal met: pass".
