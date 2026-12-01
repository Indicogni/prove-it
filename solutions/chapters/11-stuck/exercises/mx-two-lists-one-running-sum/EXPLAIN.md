<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-mx · Why the solution works

The locked statement starts the running sum at 0, and an induction on that statement is stuck at
the first step: after one charge the running sum is `0 + x`, and the induction hypothesis speaks
only about a sum started at 0. So the solution proves more first: `sumAcc_eq` says that the job,
started at any `acc`, returns `acc` plus the plain total, and its induction generalizes `acc`
(08-04), so the hypothesis covers `acc + x` in the step. The second helper, `total_append`, is
the missing fact about the report: the total of two batches back to back is the sum of their
totals, by induction on the first batch. With both lemmas the locked statement is two rewrites
and one `omega` for the leftover `0 + …`.
