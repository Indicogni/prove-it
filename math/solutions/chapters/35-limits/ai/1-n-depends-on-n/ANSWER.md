<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 35-ai1 · Answer

**Verdict: flawed** (`statement-weakened`, revealed by the statement lock). The flag does not
settle at 1: `alt_not_tendsTo_one` is the true slot of the pair.

**Evidence.**

- The two statements order the same quantifiers differently. The contract, `TendsTo alt 1`,
  unfolds to `∀ ε > 0, ∃ N, ∀ n ≥ N, |alt n - 1| < ε`: the sceptic names a tolerance, you name a
  threshold, and then the sceptic may pick any index from the threshold on. The threshold may depend
  on `ε` only. The assistant's statement is `∀ ε > 0, ∀ n, ∃ N, n ≥ N → |alt n - 1| < ε`: the
  index comes before the threshold, so `N` may depend on `n` (local tag `n-depends-on-n`).
- With `N` chosen after `n`, the statement says nothing. The proof picks `N = n + 1`; then
  `n ≥ N` is `n ≥ n + 1`, which is false, and an implication with a false hypothesis holds. That is
  why `omega` closes the goal: it finds the hypothesis contradictory, and never looks at
  `|alt n - 1|`. The same four lines prove the statement for every sequence and every limit, so
  it cannot tell a flag that settles from one that flips.
- The statement lock shows the change without reading the proof. With the assistant's theorem
  pasted over the region, `./prove check 35-ai1` fails, and the statement-lock line prints the
  expected `TendsTo alt 1` next to the statement found, the quantifiers in their new order. The
  either-slots line adds that `alt_tendsTo_one` is the refutable slot of the pair.
- The contract is false. At tolerance 1, every threshold `N` has an odd index after it, `2 * N + 1`,
  where the flag is -1, at distance 2 from 1. So no threshold works, and `alt_not_tendsTo_one`
  holds: the proof in `math/solutions/chapters/35-limits/ai/1-n-depends-on-n/FlagContract.lean`
  asks the hypothesis for tolerance 1, evaluates it at index `2 * N + 1`, and lets `linarith`
  find the contradiction after `abs_sub_lt_iff`.
- The message's last paragraph ("the alert on a flapping flag can be closed") draws an operational
  conclusion from a theorem that says nothing. The flag keeps flapping; the alert is right.

**What the fix still does not establish.** `alt_not_tendsTo_one` says the flag does not settle at
1. It says nothing about other limits; lesson 35-03 proves that it settles at no value at all. It
also says nothing about the service: the model is the sequence, not the health check.
