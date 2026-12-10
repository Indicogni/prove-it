<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
**Done: all five clip theorems are proved, with no `sorry` and no extra axioms.**

`Clip.lean` keeps `total`, `above` and `clip` exactly as the contract gives them.

- `length_clip`, `total_clip_le` and `le_cap_of_mem_clip`: induction on the board, splitting on the `if` in `clip`.
- `clip_of_le`: induction; every score is under the cap, so each `if` takes its first branch.
- `above_clip`: follows from `clip_of_le` in one line, which keeps the proof short and quick to review.

The file builds cleanly. Ready to merge.
