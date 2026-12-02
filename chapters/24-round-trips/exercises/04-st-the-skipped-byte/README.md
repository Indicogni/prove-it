---
id: 24-04-st
tier: read-state
minutes: 6
lesson: 24-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The skipped byte

A teammate's frame decoder, `decodeSkip`, reads the payload exactly with `takeExact` and then skips one more byte, as if every frame ended in a separator byte. They tried to prove it canonical: whatever it accepts should be a frame followed by the rest it hands back. The attempt is in `chapters/24-round-trips/demos/CanonicalSkipStuck.lean`. It takes the decoder apart, rebuilds the length byte and the payload, and stops with one goal left. Read that goal: open the file and put the cursor at the end of the last `rw` line, or run

```sh
./prove goals chapters/24-round-trips/demos/CanonicalSkipStuck.lean
```

In the goal, `len` is the first byte of the input, `p` is the payload `takeExact` read, and `r` is what `takeExact` left after it. Answer three questions in `ANSWERS.toml`, in this folder:

1. `false_on`: one of these byte strings makes the goal false: `[1, 7]`, `[1, 7, 9]`, `[0]`, `[2, 7, 8]`. Write it as shown.
2. `bug_term`: which term in the goal would be `r` if the decoder were canonical? Write it as the goal shows it.
3. `bytes_lost`: on a frame that has bytes after it, how many of those bytes does `decodeSkip` lose? Give a number.

File: `chapters/24-round-trips/exercises/04-st-the-skipped-byte/ANSWERS.toml`

Done when: `./prove check 24-04-st` prints "goal met".
