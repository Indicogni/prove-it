---
id: 20-05-ex2
tier: core
minutes: 8
lesson: 20-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Bytes sent on client errors

A dashboard shows how many bytes a service sent back on client errors: responses whose status code is from 400 to 499, such as 404 (not found) or 429 (too many requests). `clientErrorBytes` adds them up with a `for` loop whose body is an `if`; `clientErrorBytesIn` is the specification, a recursive function written to be read. Only the final statement, `clientErrorBytes_eq`, is given. You state the lemmas on the way.

1. In the `helpers` region, state and prove that the loop is a left fold over the array's list. Write the fold's step yourself, from the loop body.
2. In the same region, state and prove the fold lemma: what the fold returns, compared with the specification `clientErrorBytesIn`. Decide where the fold starts. Compare the two sides before you start: the loop adds `r.bytes` after the running total, and the specification puts `r.bytes` first.
3. Prove `clientErrorBytes_eq` by chaining your two lemmas.

The file is `chapters/20-programs-that-do-things/exercises/05-ex2-count-client-errors/CountClientErrors.lean`. A math variant of the same skill is `20-05-ex2m`; do either.

Done when: `./prove check 20-05-ex2` prints "goal met: pass".
