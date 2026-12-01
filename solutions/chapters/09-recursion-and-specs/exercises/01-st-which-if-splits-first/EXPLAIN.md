<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-01-st · model answer

**ANSWERS.toml.** The first `split` (anchor `r2`) takes the `if` of `shipping`, whose test is `50 ≤ total`: after `unfold`, the goal is `(if 50 ≤ total then 0 else 5) + (if 100 ≤ total then 10 else 0) ≤ 10`, and that `if` comes first. The impossible case is the one closed at `r7`: its hypotheses are `¬50 ≤ total` and `100 ≤ total`, and no total is below `50` and at least `100`.

**NOTES.md.** `split` took apart the `if` that comes first in the goal, the one from `shipping`; the other `if`, with a different test, stays until the second `split`.

**The proof.** `unfold shipping`, then `split`. In the first case the goal is `0 = 0`, closed by `rfl`. In the second the hypothesis says `¬50 ≤ total`, which contradicts `h : 100 ≤ total`, so `omega` closes it.
