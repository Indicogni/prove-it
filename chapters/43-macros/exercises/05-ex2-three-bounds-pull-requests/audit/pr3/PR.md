<!-- UNTRUSTED FIXTURE. A teammate's pull request description for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The upper bound of the clamp, and its test table

Adds `clamp_le_hi` as the contract states it, proved by unfolding `clamp` and letting `grind` do the cases.

It also adds `clamp_table`, the three test values from the ticket (below, inside and above the range) as one theorem, so the tests are checked on every build instead of only in CI. A small tactic, `check_table`, closes closed tables like this one in one step; we can reuse it for the next table. The build is clean: no `sorry`, no warning.
