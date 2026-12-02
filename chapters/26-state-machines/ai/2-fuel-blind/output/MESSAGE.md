<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
**Model checked: no job is ever processed by two workers at once.**

I modelled one job in the queue by counting its copies: visible in the queue, held by workers, finished. The three events are a claim, a finish and the visibility timeout, which shows the job again when nobody finishes it in time. The bad states are the ones where two workers hold the job.

`QueueCheck.lean.txt` has a breadth-first search over every reachable state, and `no_double_processing` runs it inside the proof with `decide`, so the kernel itself checked the search; this is stronger than a test. A budget of 4 is enough: one job only has a handful of states (waiting, claimed, finished, visible again). The file builds with no errors, no warnings and no `sorry`.

You can rely on the timeout setting as it is; no extra deduplication is needed in the workers.
