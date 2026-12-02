---
id: 23-01-st
tier: read-state
minutes: 6
lesson: 23-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Where h becomes a Nat fact

A log writer appends `len` bytes at offset `off` of a file region of `cap` bytes. The shipped code checks `off + len ≤ cap` on `UInt64` words, and that check is `h`. `write_fits` says: if the check passed and the true sum is below `2 ^ 64` (`hnowrap`), the bytes really fit, as natural numbers. Its proof moves `h` to `Nat` in two rewrites and stops.

Read the state after each `rw` line. In the editor, put the cursor at the end of the line. In the terminal, run `./prove goals` on the file with the line's number after a colon (`./prove goals <file>` with no number lists every line):

```sh
./prove goals chapters/23-bits/exercises/01-st-where-h-becomes-a-nat-fact/WriteFits.lean
```

1. In `ANSWERS.toml`, next to this README, answer the three questions: after the first rewrite, which operation on `UInt64` words is still inside `h` (write its symbol); which piece the second rewrite adds after the sum (write it as the Infoview prints it, starting with its operator); and which hypothesis lets `omega` remove that piece (write its name).
2. Finish the proof of `write_fits` in `WriteFits.lean`. The statement and the two rewrites are locked. `write_fits_witness` is supplied: a write of 20 bytes at offset 10 in a region of 100 bytes.

Repo path: `chapters/23-bits/exercises/01-st-where-h-becomes-a-nat-fact/`

Done when: `./prove check 23-01-st` prints "goal met: pass".
