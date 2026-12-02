---
id: 24-05-st
tier: read-state
minutes: 6
lesson: 24-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which function runs

`chapters/24-round-trips/examples/BufferedEncoder.lean` holds two encoders: the model `encodeAll`, which the chapter's theorems are about, and `encodeAcc`, which appends each frame to an output buffer `acc` and is the one the service runs. `encodeAcc_eq` proves that they write the same bytes, by induction on the list of payloads that covers every buffer. Its steps carry anchors `e1` to `e5`. Read the proof state at each one: open the file and put the cursor at the end of each line, or run

```sh
./prove goals chapters/24-round-trips/examples/BufferedEncoder.lean
```

Answer four questions in `ANSWERS.toml`, in this folder:

1. `sends_with`: which function does `send` call, the code that runs when the service sends frames? Write its name.
2. `ih_left`: in the `cons` case, `ih` starts with `∀ (acc : List UInt8)`. Write the left side of the equation after the `∀`, as the Infoview shows it.
3. `goal_buffer`: after `e3`, the goal calls `encodeAcc ps` on a buffer. Which buffer? Write it as the Infoview shows it.
4. `ih_step`: give the anchor of the step that uses `ih`.

File: `chapters/24-round-trips/exercises/05-st-which-function-runs/ANSWERS.toml`

Done when: `./prove check 24-05-st` prints "goal met".
