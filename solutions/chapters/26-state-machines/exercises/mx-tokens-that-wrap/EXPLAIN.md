<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 26-mx · Tokens that wrap: what the reference does and why

**The property.** `LeaderNotFenced s` is `s.fence ≤ s.issued`: a write under the newest token is
accepted when that token is at least the fence. It is the property of lesson 26-04, here over
8-bit fields. `≤` on `Fin 256` compares the two numbers below 256, so `holds_equal` is `Nat.le_refl`
on the underlying number, and `holds_behind` and `kills_ahead` are closed by `decide` once the
definitions are unfolded (`decide` cannot see through a `def … : Prop` until you unfold it).

**The wrap.** `(255 : Fin 256) + 1 = 0` is a closed fact about one addition, so `decide` settles it.

**Before the wrap.** `∀ n, n < 256 → LeaderNotFenced (after n)` quantifies over a bounded range,
so it is decidable; but evaluating `after n` for every `n` up to 255 nests 256 rounds deep, and
plain `decide` hits the recursion limit. `decide +kernel` (23-05) hands the same computation to the
kernel, which has no such limit.

**After the wrap.** In round 256 the new token is 0 and the fence is 255, so the write is refused
and the fence stays at 255. Every later token is below the fence until the counter climbs back
to 255: the storage refuses the newest leader's writes in all those rounds, accepts one write when
the token is 255 again, and the round after that wraps again. A fixed-width token is a fencing token only until it wraps; real systems use
64-bit tokens, or an epoch that resets the fence with the counter.

**Nat tokens.** `afterN` has no bound to compute up to, so the proof is induction on the number of
rounds. In each round, `roundN` either accepts the write, which sets the fence to the new token
(the goal becomes `k ≤ k`), or refuses it, which leaves the fence alone. The refused branch is
impossible here: its guard says the fence is above `issued + 1`, and the induction hypothesis says
it is at most `issued`. The `show` before `omega` restates the goal so that `omega` sees the numbers
instead of a projection of a structure literal (lesson 26-03).
