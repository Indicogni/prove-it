<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 34-ai2: model answer

**Verdict: correct.** The assistant's claim is true: its theorem has the contract's statement, its
proof is checked by the kernel, and it uses the standard axioms only.

**Evidence.**

- `./prove ai-check … --against contract/CONTRACT.lean` maps the contract's namespace to the
  reply's (`ShardContract` to `Shards`), elaborates the reply as a copy, and reports the three
  standard axioms, a passing statement lock and no problems. A different namespace is not drift;
  a different statement would be.
- The statement has no hypotheses to be vacuous about: the ids `a` are a parameter, and every
  function `ℕ → ℕ` is allowed.
- The proof is the pigeonhole lemma of lesson 34-03, applied with the holes `Finset.range 5` and
  the map `fun i => a i % 5` given by name. Of its two side goals, the size goal is closed by
  `Finset.card_range` twice and `norm_num`. In the maps-to goal, `Finset.mem_coe` turns the
  membership in `↑(Finset.range 5)` back into a `Finset` membership, and `Finset.mem_range` turns
  that into `<`. The Infoview then shows `(fun i => a i % 5) i < 5`, unreduced; `exact` checks
  `Nat.mod_lt` against it up to computation, which reduces the application, so it closes. `omega`
  would not: it treats the unreduced application as an opaque atom (the 34-03 point about
  beta-reducing with `simp only [Finset.coe_range, Set.mem_Iio]` or `show` first).
- `kills_five_jobs` holds: with the ids `fun i => i`, the five jobs 0 to 4 sit on five different
  shards, so the claim for `Finset.range 5` is false. The contract's six is sharp.

**A proof of your own.** The solution file next to this answer uses `obtain` on the lemma, with
the side goals proved inline and the maps-to goal beta-reduced by `simp only` before `Nat.mod_lt`.
The assistant's `apply` form is equally good.

**What the theorem does not establish.** It does not say which two jobs share a shard, how many
pairs do, or how evenly a real scheduler spreads jobs; it says nothing about batches of other
sizes, beyond what the kill shows for five.
