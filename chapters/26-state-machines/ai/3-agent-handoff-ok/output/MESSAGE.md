<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Done. `Limiter.lean.txt` implements the rate-limiter contract, with every definition and statement exactly as given.

- `next`: one case per event. A tick adds a token when the bucket holds fewer than `capacity`; a request takes one when the bucket is not empty. Otherwise `none`.
- `next_sound`: case on the event, rewrite with the definition of `next`, split on the `if`; the true branch is the rule with the condition as its guard.
- `next_complete`: case on the step, then `simp` with the guard.
- `next_serves`: `decide` on the concrete bucket.

No `sorry`, no `axiom`, nothing outside core Lean. I did not change `allows`, `spec` or `inputs`.
