<!-- UNTRUSTED FIXTURE. A teammate's pull request description for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Minute buckets: any two buckets are equal or different

The scheduler groups log events by minute and needs to split on whether two events share a bucket. This adds `bucket_eq_or_ne`: for any two minute buckets `x` and `y`, either `x = y` or `x ≠ y`, so callers can do the case split once and reuse it.

The proof is three lines. `by_cases` on `x = y` gives both sides directly, without unfolding the quotient or picking timestamps out of the buckets, so it will keep working if we change how `sameMinute` is defined (seconds, milliseconds, anything). No new definitions, no helper lemmas, no `sorry`, no `axiom`.

Builds green with no warnings, and the statement is exactly the one in the ticket.

Ready to merge.
