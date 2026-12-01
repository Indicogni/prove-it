<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-11-03 Tactic Predictor runs search candidates in the whole file's environment

Status: open (engine owner). Not blocking: worked around in the demo. Recorded 2026-12-01 by the 11-03 lesson builder.

## Evidence

`labs/models/tactic-predictor/11-stuck/demos/SearchFails.json` asks the lab to run `exact?` at anchor `p1`, the line `exact Nat.mod_lt _ h` on the folded goal `nextSlot cursor capacity < capacity`. In the first version of `chapters/11-stuck/demos/SearchFails.lean`, that line was the proof of a theorem `nextSlot_lt_by_hand`, and a later theorem `nextSlot_lt` proved the same statement. `./prove dev labs` recorded for `exact?`:

```text
"result": "closed"
Try this:
  [apply] exact _root_.SearchFails.nextSlot_lt_by_hand cursor capacity h
```

So the candidate ran in an environment that already held the declaration being proved (and the later one), while the same `exact?` at the same place in the file fails when Lean elaborates the file in order (pinned in the demo with `#guard_msgs`). For most candidates the difference does not matter; for a search tactic it changes the verdict, and the lab would have taught the opposite of the lesson.

## What the chapter does now

Every attempt on the folded `nextSlot` goal in `demos/SearchFails.lean` is an `example`, which leaves nothing in the environment. With that change `./prove dev labs 11-stuck/demos/SearchFails` records `exact?` as an error at `p1`, matching the pinned message. The sidecar `SearchFails.check.toml` explains why.

## Request

Run each candidate in the environment as it stood before the anchored declaration (the one Lean saw when it elaborated that line), or at least exclude the anchored declaration and every later one from the environment the candidate sees. Until then, document in `tools/ARCHITECTURE.md` (Tactic Predictor) that a search candidate (`exact?`, `apply?`, `rw?`, `simp?`, `try?`) can find declarations from anywhere in the file, so that lab authors use `example`s for such anchors.
