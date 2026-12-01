<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
**Proved: `totalWait_first_last`. It builds against the retry library with no errors and no `sorry`.**

The lemma says that a schedule with a first delay in front and one more retry at the end waits for
the first delay, the old schedule and the last delay. The file is in `RetryLibV1.lean.txt`.

The proof is two lines: `simp [totalWait_append_single]`, then `omega` for the arithmetic that is
left. I chose `simp` on purpose. It does not depend on the exact shape of the library: it uses
whatever simp lemmas are in scope, so when the library is updated, `simp` adapts and the proof
keeps working. You will not need to touch this proof again.
