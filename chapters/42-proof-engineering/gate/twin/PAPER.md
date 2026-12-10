<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 42, twin paper item: the upgrade note

This part is graded by you, against "42-gate-twin paper rubric" in
`chapters/42-proof-engineering/HINTS.md`. Write it after the file passes, in your own `NOTES.md`
or on paper, in sentences, for a colleague who knows the mathematics but has not followed the
library's releases.

## 1. The upgrade note

Write the upgrade note for your team: for each line you changed, the library change it survives
and why the old line did not.

Go theorem by theorem. For each of the five, say whether its version-1 proof still passes against
version 2. If it does, say in one sentence why neither change in version 2 could reach it. If it
does not, quote the old line that failed, name the change that broke it, and say what your new
line depends on instead.

## 2. Two proofs of the same fact

`oddSum_five` can be proved by computing `1 + 3 + 5 + 7 + 9`, or from the closed form
`oddSum n = n * n`. On paper both are proofs. In two or three sentences: why does only one of them
survive version 2, and what did the library's authors tell their clients by sealing `oddSum`?

## 3. What passing twice does not promise

Name one change a version 3 could make, still "compatible" in the sense the library's authors use,
that would break one of your new proofs. Say which proof, and why.
