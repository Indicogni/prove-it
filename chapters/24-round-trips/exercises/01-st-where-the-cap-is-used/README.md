---
id: 24-01-st
tier: read-state
minutes: 6
lesson: 24-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Where the cap is used

`decodeExact_encodeFrame` proves the weak round trip for the exact decoder, for every payload shorter than 256 bytes. The proof is in `chapters/24-round-trips/examples/WeakRoundTrip.lean`, and its steps carry anchors `w1` to `w4`. Read the proof state at each one: open the file and put the cursor at the end of each line, or run

```sh
./prove goals chapters/24-round-trips/examples/WeakRoundTrip.lean
```

Answer three questions in `ANSWERS.toml`, in this folder:

1. `if_appears`: give the anchor of the step after which the goal first holds an `if`.
2. `cap_step`: give the anchor of the step after which the length byte no longer appears in the goal: the comparison inside the `if` has `payload.length` on both sides.
3. `cap_hypothesis`: that step uses one hypothesis of the theorem. Give its name.

File: `chapters/24-round-trips/exercises/01-st-where-the-cap-is-used/ANSWERS.toml`

Done when: `./prove check 24-01-st` prints "goal met".
