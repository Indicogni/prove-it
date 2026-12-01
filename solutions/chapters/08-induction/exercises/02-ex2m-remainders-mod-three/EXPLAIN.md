<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-02-ex2m · model answer

I proved that every natural number is `3k`, `3k + 1` or `3k + 2` for some `k`, which is what "remainder 0, 1 or 2 on division by 3" means, written without `%`. The base case takes `k = 0`. In the step, `obtain` takes the witness `k` and the three alternatives out of the hypothesis for `m`; if `m = 3k` then `m + 1 = 3k + 1`, if `m = 3k + 1` then `m + 1 = 3k + 2`, and if `m = 3k + 2` then `m + 1 = 3(k + 1)`, so only the last case changes the witness. Dropping the alternative `3k + 2` from the statement breaks the step, because `m = 3k + 1` then has nowhere to go. The theorem says nothing about Lean's `%` until someone proves the two agree.
