<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-02-ex1 · model answer

`or_of_right` proves `p ∨ q` from a proof of `q`, so the only side it can choose is the right one: `right`, then `exact hq`. Choosing `left` would leave the goal `p` with nothing that proves it, a dead end that no later line can fix. `of_or_self` shows that using an or always means handling both cases, even when the two sides are the same proposition: each case hands you a proof of `p`, and `exact hp` closes both. Neither proof says anything about which side of a disjunction is true in a given situation; it only shows what follows from the hypotheses.
