<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 1, transfer probes: answers

Not recorded anywhere. Each answer is a theorem in `TransferEvidence.lean` in this folder.

**1. C.** The `∃` first version holds with `t = 4`: every remainder on division by 4 is below 4
(`four_beats_all`). The swapped version holds too (`swapped_holds`), but it is the weaker claim:
it lets `t` depend on `k`. A is the belief that the order is a matter of style (M18): for other
bodies the two versions part ways, for example `k < t`, where `∀ k, ∃ t` holds and `∃ t, ∀ k`
fails (`order_matters`). B judges the claim by its shape, not its body: an `∃ … ∀ …` statement
holds whenever one value serves every case, and here 4 does (the chapter 06 tag
`exists-forall-always-false`). D confuses the remainder with `k` itself: `k % 4` is always 0, 1,
2 or 3. This probe is the 06-05 question about `∃ m, ∀ n, n * m = 0` on a new surface. If you
missed it, reread 06-05.

**2. A.** That is the contrapositive of the rule: if the timeout covered retry 1, the rule would
make it cover retry 0, so missing retry 0 means missing retry 1 (`contrapositive`). B is the
inverse, and it does not follow: with waits of 0 and 10 seconds and `t = 5`, the rule holds,
the timeout misses retry 1 and still covers retry 0 (`inverse_fails`). D is the vacuous-truth
trap turned round: a false side makes the rule true, and the rule still constrains the cases
where its first side holds. This probe is the 05-05 question about `p → q` on a new surface. If
you missed it, reread 05-05 and 05-06 (the chapter 05 tag `contrapositive-is-inverse` for B; M20 for D).
