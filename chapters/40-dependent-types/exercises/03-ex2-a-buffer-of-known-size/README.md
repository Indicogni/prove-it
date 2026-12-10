---
id: 40-03-ex2
tier: core
minutes: 12
lesson: 40-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A buffer of known size

A sensor buffer keeps its readings in a vector, oldest first, so the newest reading is the last value. A buffer with no readings has no newest one, and the type of `last` says so: it takes a vector whose length has the form `n + 1`.

1. In GAP `s1`, write `Vec.last`: the last value of a vector with at least one value. Keep the header as it is. Its `{n : Nat}` comes after the colon on purpose, so your cases may say what `n` is.
2. Prove `last_single`, `last_cons` and `last_three`: what `last` does on one value, in front of a non-empty vector, and on the readings 1, 2, 3. When your definition is right, they follow by computation or by one `cases`.
3. Write `ReadsNewest l` in region `s2`: the statement that a reader `l` returns the reading pushed last with `snoc`, onto any batch of numbers. Then prove `last_snoc : ReadsNewest Vec.last`, and `kills_first`: an earlier attempt, `Vec.first`, which returns the first reading, does not satisfy your statement. Nobody grades your statement by reading it: the grader refutes it on `Vec.first` and applies it at every batch and reading.
4. Prove `last_le_sum`: the newest reading is at most the batch total. Before you start, ask whether `induction xs` can work when the length of `xs` is `n + 1`.
5. Prove `config_last`. The buffer's size comes from the configuration: `buf : Vec Nat cap` with `h : cap = k + 1`. `buf.last` does not even typecheck, so the statement asks for the same readings seen as a vector of length `k + 1`. Which tool changes the type of `buf`?

You may add lemmas of your own in the `helpers` region.

File: `chapters/40-dependent-types/exercises/03-ex2-a-buffer-of-known-size/NewestReading.lean`

Done when: `./prove check 40-03-ex2` prints "goal met: pass".
