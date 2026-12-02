<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 21-05-ex3 · model answer

`acquire_agrees` says the two versions of `acquire` make the same decision and hand back the same count: after unfolding both, `split` gives one case per outcome of the check, and `simp_all` finishes each. `release_agrees` holds by computation, since both sides are `p.inUse - 1`. `acquire_fits_of_pool` shows what the inside version buys: rewriting `h` backwards with `acquire_agrees` turns it into a statement about `p.acquire`, `simp` unpacks it into a pool `q` that came out and whose count is `next`, and `q.fits` is the bound, proved once inside `Pool.acquire` and reused here. The agreement is only about these two models; it says nothing about the pool library the service runs, which is chapter 25's question.
