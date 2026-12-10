<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 42 paper item: the upgrade note

This part is graded by you, against "42-gate paper rubric" in
`chapters/42-proof-engineering/HINTS.md`. Write it after the file passes. Write your answers in
your own `NOTES.md` (`./prove notes 42`) or on paper, then open the rubric. Write in sentences, for
a teammate who will review your change and who knows the warehouse but has not followed the
library's releases.

## 1. The upgrade note

Write the upgrade note for your team: for each line you changed, the library change it survives
and why the old line did not.

Go theorem by theorem. For each of the five, say whether its version-1 proof still passes against
version 2 and version 3. If it does, say in one sentence why no change in either version could
reach it. If it does not, quote the old line that failed, name the library change that broke it
(and against which version), and say what your new line depends on instead.

## 2. The deprecation, on a timeline

Version 2 kept `ship_ship` as a deprecated alias, and version 3 deletes it. In two or three
sentences: what would a teammate who ignored the warning in version 2 have seen on the day the
team moved to version 3, and on which line? What did the warning give them, one release earlier,
that the later error does not?

## 3. What passing twice does not promise

Your file now passes against two versions. Name one change a version 4 could make, still "compatible"
in the sense the library's authors use, that would break one of your new proofs. Say which proof,
and why the grader of this gate could not have warned you.
