---
id: 24-02-st
tier: read-state
minutes: 6
lesson: 24-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The rest it uses

`decodeN_encodeAll` in `chapters/24-round-trips/examples/StreamRoundTrip.lean` reads frames that were written back to back, one after another. Its proof is an induction on the list of payloads `ps`, with anchors `n1` to `n9`. In the `cons` case, one step applies the frame lemma `decodeFrame_encodeFrame` and writes `_` for the lemma's `rest`, so Lean has to work out which bytes follow the first frame. Read the proof state at each anchor: open the file and put the cursor at the end of each line, or run

```sh
./prove goals chapters/24-round-trips/examples/StreamRoundTrip.lean
```

Answer four questions in `ANSWERS.toml`, in this folder:

1. `frame_step`: give the anchor of the step that applies `decodeFrame_encodeFrame`.
2. `rest_at_frame_step`: at that step, what did Lean put in the place of the `_`, the frame lemma's `rest`? Write it as the Infoview shows it.
3. `regroup_step`: give the anchor of the step after which the goal first shows the first frame followed by everything else as one list in parentheses, the shape the frame lemma's left side needs.
4. `ih_rest`: `ih'`, the induction hypothesis with the bounds on the payloads supplied, is about `encodeAll ps` followed by some bytes. Which bytes? Write them as the Infoview shows them.

File: `chapters/24-round-trips/exercises/02-st-the-rest-it-uses/ANSWERS.toml`

Done when: `./prove check 24-02-st` prints "goal met".
