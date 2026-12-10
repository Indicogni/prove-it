<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
`capVolume` and its specification are in `VolumeCap.lean`.

- `capVolume v` is `v` when `v ≤ 10`, and 10 otherwise.
- `spec f` says, for every `v`: the result is never above 10, and a volume the speaker can play comes through unchanged.
- `capVolume_spec` proves `spec capVolume` for every volume, with a case split and `omega`. Two spot checks are proved by `decide`.
- `inputs` lists the volumes I tested on, around the cap and far above it.

The function is proved to meet its specification. Standard axioms, no `sorry`.
